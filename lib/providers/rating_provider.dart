import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Rating {
  final String restaurantId;
  final double rating;
  final String comment;
  final DateTime timestamp;

  Rating({
    required this.restaurantId,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'restaurantId': restaurantId,
      'rating': rating,
      'comment': comment,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      restaurantId: json['restaurantId'],
      rating: json['rating'].toDouble(),
      comment: json['comment'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
    );
  }
}

class RatingProvider extends ChangeNotifier {
  static const String _ratingsKey = 'user_ratings';
  Map<String, List<Rating>> _restaurantRatings = {};
  Map<String, double> _userRatings = {}; // Store user's individual ratings

  Map<String, List<Rating>> get restaurantRatings => _restaurantRatings;
  Map<String, double> get userRatings => _userRatings;

  double getRestaurantRating(String restaurantId) {
    final ratings = _restaurantRatings[restaurantId] ?? [];
    if (ratings.isEmpty) return 0.0;
    
    final totalRating = ratings.fold(0.0, (sum, rating) => sum + rating.rating);
    return totalRating / ratings.length;
  }

  int getRatingCount(String restaurantId) {
    return _restaurantRatings[restaurantId]?.length ?? 0;
  }

  double? getUserRating(String restaurantId) {
    return _userRatings[restaurantId];
  }

  Future<void> addRating(String restaurantId, double rating, String comment) async {
    final newRating = Rating(
      restaurantId: restaurantId,
      rating: rating,
      comment: comment,
      timestamp: DateTime.now(),
    );

    _restaurantRatings[restaurantId] ??= [];
    _restaurantRatings[restaurantId]!.add(newRating);
    _userRatings[restaurantId] = rating;

    await _saveRatings();
    notifyListeners();
  }

  Future<void> updateRating(String restaurantId, double rating, String comment) async {
    // Remove user's previous rating
    _restaurantRatings[restaurantId]?.removeWhere(
      (r) => r.restaurantId == restaurantId,
    );

    // Add new rating
    await addRating(restaurantId, rating, comment);
  }

  Future<void> _saveRatings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ratingsJson = _restaurantRatings.map(
        (key, value) => MapEntry(
          key,
          value.map((r) => r.toJson()).toList(),
        ),
      );
      
      await prefs.setString(_ratingsKey, _encodeRatings(ratingsJson));
      
      // Also save user ratings separately
      final userRatingsJson = _userRatings.map((key, value) => MapEntry(key, value));
      await prefs.setString('user_individual_ratings', _encodeUserRatings(userRatingsJson));
    } catch (e) {
      if (kDebugMode) print('Error saving ratings: $e');
    }
  }

  Future<void> loadRatings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ratingsString = prefs.getString(_ratingsKey);
      final userRatingsString = prefs.getString('user_individual_ratings');

      if (ratingsString != null) {
        final ratingsJson = _decodeRatings(ratingsString);
        _restaurantRatings = ratingsJson.map(
          (key, value) => MapEntry(
            key,
            value.map((r) => Rating.fromJson(r)).toList(),
          ),
        );
      }

      if (userRatingsString != null) {
        final userRatingsJson = _decodeUserRatings(userRatingsString);
        _userRatings = userRatingsJson.map((key, value) => MapEntry(key, value.toDouble()));
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading ratings: $e');
    }
  }

  String _encodeRatings(Map<String, List<Map<String, dynamic>>> ratings) {
    return ratings.entries.map((entry) {
      final key = entry.key;
      final value = entry.value.map((r) => '${r['restaurantId']},${r['rating']},${r['comment']},${r['timestamp']}').join('|');
      return '$key:$value';
    }).join(';');
  }

  Map<String, List<Map<String, dynamic>>> _decodeRatings(String encoded) {
    final Map<String, List<Map<String, dynamic>>> result = {};
    
    if (encoded.isEmpty) return result;
    
    final restaurantEntries = encoded.split(';');
    for (final entry in restaurantEntries) {
      final parts = entry.split(':');
      if (parts.length != 2) continue;
      
      final restaurantId = parts[0];
      final ratingsData = parts[1];
      
      final ratings = ratingsData.split('|');
      final List<Map<String, dynamic>> ratingList = [];
      
      for (final ratingData in ratings) {
        final ratingParts = ratingData.split(',');
        if (ratingParts.length >= 4) {
          ratingList.add({
            'restaurantId': ratingParts[0],
            'rating': double.tryParse(ratingParts[1]) ?? 0.0,
            'comment': ratingParts[2],
            'timestamp': int.tryParse(ratingParts[3]) ?? 0,
          });
        }
      }
      
      result[restaurantId] = ratingList;
    }
    
    return result;
  }

  String _encodeUserRatings(Map<String, double> ratings) {
    return ratings.entries.map((entry) => '${entry.key}:${entry.value}').join(';');
  }

  Map<String, double> _decodeUserRatings(String encoded) {
    final Map<String, double> result = {};
    
    if (encoded.isEmpty) return result;
    
    final entries = encoded.split(';');
    for (final entry in entries) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        result[parts[0]] = double.tryParse(parts[1]) ?? 0.0;
      }
    }
    
    return result;
  }
}
