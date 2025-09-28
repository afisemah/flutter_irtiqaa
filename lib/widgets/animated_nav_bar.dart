// widgets/animated_nav_bar.dart (Version corrigée pour RTL)
import 'package:flutter/material.dart';

class AnimatedNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<NavBarItem> items;
  final Color backgroundColor;
  final Color selectedColor;
  final Color unselectedColor;
  final double height;
  final Duration animationDuration;

  const AnimatedNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor = Colors.white,
    this.selectedColor = const Color(0xFF2B4C6F),
    this.unselectedColor = const Color(0xFF8E8E93),
    this.height = 80,
    this.animationDuration = const Duration(milliseconds: 300),
  }) : super(key: key);

  @override
  _AnimatedNavBarState createState() => _AnimatedNavBarState();
}

class _AnimatedNavBarState extends State<AnimatedNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void didUpdateWidget(AnimatedNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            // Indicateur animé
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return AnimatedPositioned(
                  duration: widget.animationDuration,
                  curve: Curves.fastOutSlowIn,
                  left: _getIndicatorPosition(context),
                  top: 8,
                  child: Transform.scale(
                    scale: _animation.value,
                    child: Container(
                      width: _getItemWidth(context),
                      height: widget.height - 16,
                      decoration: BoxDecoration(
                        color: widget.selectedColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: widget.selectedColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Items de navigation
            Row(
              children: widget.items.asMap().entries.map((entry) {
                int index = entry.key;
                NavBarItem item = entry.value;
                bool isSelected = index == widget.currentIndex;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: widget.animationDuration,
                      curve: Curves.fastOutSlowIn,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            duration: widget.animationDuration,
                            scale: isSelected ? 1.2 : 1.0,
                            child: AnimatedContainer(
                              duration: widget.animationDuration,
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                isSelected ? item.activeIcon : item.icon,
                                color: isSelected
                                    ? widget.selectedColor
                                    : widget.unselectedColor,
                                size: 24,
                              ),
                            ),
                          ),
                          SizedBox(height: 4),
                          AnimatedDefaultTextStyle(
                            duration: widget.animationDuration,
                            style: TextStyle(
                              color: isSelected
                                  ? widget.selectedColor
                                  : widget.unselectedColor,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  double _getItemWidth(BuildContext context) {
    return (MediaQuery.of(context).size.width - 32) / widget.items.length;
  }

  // CORRECTION : Prise en compte de la direction RTL
  double _getIndicatorPosition(BuildContext context) {
    double itemWidth = _getItemWidth(context);

    // Vérifier la direction du texte
    bool isRTL = Directionality.of(context) == TextDirection.rtl;

    if (isRTL) {
      // En RTL, inverser la position : le dernier élément (index le plus élevé) est à gauche
      int invertedIndex = widget.items.length - 1 - widget.currentIndex;
      return itemWidth * invertedIndex + (itemWidth * 0.1);
    } else {
      // En LTR, calcul normal
      return itemWidth * widget.currentIndex + (itemWidth * 0.1);
    }
  }
}

class NavBarItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final int? badgeCount;

  const NavBarItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.badgeCount,
  });
}