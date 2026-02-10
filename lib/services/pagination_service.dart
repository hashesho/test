import 'package:flutter/foundation.dart';

class PaginationService<T> {
  final List<T> _allItems = [];
  final int _pageSize;
  int _currentPage = 0;
  bool _hasReachedEnd = false;
  bool _isLoading = false;

  PaginationService({int pageSize = 10}) : _pageSize = pageSize;

  List<T> get currentItems => List.unmodifiable(_allItems);
  bool get hasReachedEnd => _hasReachedEnd;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;

  void reset() {
    _allItems.clear();
    _currentPage = 0;
    _hasReachedEnd = false;
    _isLoading = false;
  }

  Future<List<T>> loadNextPage(Function(int page, int pageSize) fetchFunction) async {
    if (_isLoading || _hasReachedEnd) return [];

    _isLoading = true;
    
    try {
      final newItems = await fetchFunction(_currentPage, _pageSize);
      
      if (newItems.isEmpty) {
        _hasReachedEnd = true;
      } else {
        _allItems.addAll(newItems);
        _currentPage++;
        
        // If we received fewer items than page size, we've reached the end
        if (newItems.length < _pageSize) {
          _hasReachedEnd = true;
        }
      }
      
      return newItems;
    } catch (e) {
      if (kDebugMode) print('Error loading page: $e');
      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refresh(Function(int page, int pageSize) fetchFunction) async {
    reset();
    await loadNextPage(fetchFunction);
  }

  void addItems(List<T> items) {
    _allItems.addAll(items);
  }

  void removeItem(bool Function(T item) predicate) {
    _allItems.removeWhere(predicate);
  }

  void updateItem(bool Function(T item) predicate, T newItem) {
    final index = _allItems.indexWhere(predicate);
    if (index != -1) {
      _allItems[index] = newItem;
    }
  }
}

class PaginatedData<T> {
  final List<T> items;
  final bool hasReachedEnd;
  final bool isLoading;
  final int currentPage;
  final int totalCount;

  const PaginatedData({
    required this.items,
    required this.hasReachedEnd,
    required this.isLoading,
    required this.currentPage,
    required this.totalCount,
  });

  PaginatedData<T> copyWith({
    List<T>? items,
    bool? hasReachedEnd,
    bool? isLoading,
    int? currentPage,
    int? totalCount,
  }) {
    return PaginatedData<T>(
      items: items ?? this.items,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      isLoading: isLoading ?? this.isLoading,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class PaginationNotifier<T> extends ChangeNotifier {
  PaginationService<T> _service;
  final Future<List<T>> Function(int page, int pageSize) fetchFunction;

  PaginationNotifier({
    required this.fetchFunction,
    int pageSize = 10,
  }) : _service = PaginationService<T>(pageSize: pageSize);

  List<T> get items => _service.currentItems;
  bool get hasReachedEnd => _service.hasReachedEnd;
  bool get isLoading => _service.isLoading;
  int get currentPage => _service.currentPage;

  Future<void> loadNextPage() async {
    try {
      await _service.loadNextPage(fetchFunction);
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async {
    try {
      await _service.refresh(fetchFunction);
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  void reset() {
    _service.reset();
    notifyListeners();
  }

  void addItem(T item) {
    _service.addItems([item]);
    notifyListeners();
  }

  void addItems(List<T> items) {
    _service.addItems(items);
    notifyListeners();
  }

  void removeItem(bool Function(T item) predicate) {
    _service.removeItem(predicate);
    notifyListeners();
  }

  void updateItem(bool Function(T item) predicate, T newItem) {
    _service.updateItem(predicate, newItem);
    notifyListeners();
  }
}
