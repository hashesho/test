import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../utils/category_icons.dart';

class CategoryTab extends StatefulWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;
  final double? width;
  final bool showItemCount;

  const CategoryTab({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
    this.width,
    this.showItemCount = true,
  });

  @override
  State<CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<CategoryTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize color animation here where context is available
    _colorAnimation = ColorTween(
      begin: Colors.grey[300],
      end: CategoryIcons.getCategoryColor(widget.category.name, context),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = widget.isSelected 
        ? CategoryIcons.getCategoryColor(widget.category.name, context)
        : Colors.grey[300] ?? Colors.grey;
    
    final textColor = widget.isSelected ? Colors.white : Colors.black87;

    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: widget.width,
              height: 50,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: categoryColor,
                borderRadius: BorderRadius.circular(25),
                boxShadow: widget.isSelected ? [
                  BoxShadow(
                    color: categoryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ] : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.category.icon != null) ...[
                    Icon(
                      CategoryIcons.getIcon(widget.category.name),
                      size: 18,
                      color: textColor,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      widget.category.name,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.w600,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.showItemCount && widget.category.itemCount > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${widget.category.itemCount}',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  if (widget.category.isPopular) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.trending_up,
                      size: 14,
                      color: textColor,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AnimatedCategoryList extends StatefulWidget {
  final List<CategoryModel> categories;
  final String selectedCategory;
  final Function(String) onCategorySelected;
  final bool showItemCount;
  final ScrollController? scrollController;

  const AnimatedCategoryList({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.showItemCount = true,
    this.scrollController,
  });

  @override
  State<AnimatedCategoryList> createState() => _AnimatedCategoryListState();
}

class _AnimatedCategoryListState extends State<AnimatedCategoryList>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        controller: widget.scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: widget.categories.length,
        itemBuilder: (context, index) {
          final category = widget.categories[index];
          final isSelected = category.name == widget.selectedCategory;
          
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + (index * 50)),
            curve: Curves.easeOutBack,
            child: CategoryTab(
              category: category,
              isSelected: isSelected,
              onTap: () => widget.onCategorySelected(category.name),
              showItemCount: widget.showItemCount,
            ),
          );
        },
      ),
    );
  }
}
