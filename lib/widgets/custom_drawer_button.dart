import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CustomDrawerBtn extends StatefulWidget {
  final VoidCallback onTap;
  final String title;
  final bool isSelected;
  final String icon;
  final bool? isExpanded;
  final List<ExpandableDrawerItemModel>? children;

  const CustomDrawerBtn({
    required this.onTap,
    required this.title,
    this.isSelected = false,
    required this.icon,
    super.key,
    this.isExpanded,
    this.children,
  });

  @override
  State<CustomDrawerBtn> createState() => _CustomDrawerBtnState();
}

class _CustomDrawerBtnState extends State<CustomDrawerBtn> {
  @override
  Widget build(BuildContext context) {
    return widget.isExpanded == true
        ? CustomExpanableDrawerBtn(
            title: widget.title,
            icon: widget.icon,
            isSelected: widget.isSelected,
            onTap: widget.onTap,
            children: widget.children,
          )
        : GestureDetector(
            onTap: widget.onTap,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
              decoration: BoxDecoration(
                color: widget.isSelected ? pinkColor : Colors.transparent,
                border: Border.all(
                    color: widget.isSelected ? pinkColor : Colors.white,
                    width: 0.2.w),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image(
                    image: AssetImage(widget.icon),
                    color: Colors.white,
                    height: 3.h,
                  ),
                  SizedBox(width: 8.0.w),
                  Expanded(
                    child: CustomText(
                      text: widget.title,
                      textColor: whiteColor,
                      textSize: 12.0,
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}

class CustomExpanableDrawerBtn extends StatefulWidget {
  final VoidCallback onTap;
  final String title;
  final bool isSelected;
  final String icon;
  final List<ExpandableDrawerItemModel>? children;
  const CustomExpanableDrawerBtn(
      {super.key,
      required this.onTap,
      required this.title,
      required this.isSelected,
      required this.icon,
      this.children});

  @override
  State<CustomExpanableDrawerBtn> createState() =>
      _CustomExpanableDrawerBtnState();
}

class _CustomExpanableDrawerBtnState extends State<CustomExpanableDrawerBtn>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      isExpanded = !isExpanded;
      if (isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleExpansion,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        decoration: BoxDecoration(
          border: Border.all(
              color: widget.isSelected ? pinkColor : Colors.white,
              width: 0.2.w),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image(
                  image: AssetImage(widget.icon),
                  color: Colors.white,
                  height: 3.h,
                ),
                SizedBox(width: 8.0.w),
                Expanded(
                  child: CustomText(
                    text: widget.title,
                    textColor: whiteColor,
                    textSize: 12.0,
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                    size: 24,
                  ),
                )
              ],
            ),
            SizeTransition(
              sizeFactor: _expandAnimation,
              axisAlignment: -1.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2.h),
                  // Divider for visual separation
                  Container(
                    height: 1,
                    margin: EdgeInsets.only(bottom: 1.5.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          pinkColor.withOpacity(0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  ...List.generate(
                    widget.children?.length ?? 0,
                    (index) {
                      final item = widget.children![index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 1.h),
                        child: MouseRegion(
                          onEnter: (_) => setState(() => _hoveredIndex = index),
                          onExit: (_) => setState(() => _hoveredIndex = null),
                          child: GestureDetector(
                            onTap: () {
                              Get.toNamed(item.route);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4.w,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: whiteColor,
                                ),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                children: [
                                  // Leading indicator
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: item.isSelected ? 3 : 2,
                                    height: item.isSelected ? 2.h : 1.5.h,
                                    decoration: BoxDecoration(
                                      color: item.isSelected
                                          ? pinkColor
                                          : _hoveredIndex == index
                                              ? Colors.white.withOpacity(0.5)
                                              : Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: CustomText(
                                      text: item.title,
                                      textColor: item.isSelected
                                          ? whiteColor
                                          : whiteColor.withOpacity(0.9),
                                      textSize: 12.0,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  // Arrow indicator for selected/hovered
                                  if (item.isSelected || _hoveredIndex == index)
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: item.isSelected
                                          ? pinkColor
                                          : Colors.white.withOpacity(0.5),
                                      size: 12,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpandableDrawerItemModel {
  final String title;
  final String route;
  final bool isSelected;

  ExpandableDrawerItemModel({
    required this.title,
    required this.route,
    required this.isSelected,
  });
}
