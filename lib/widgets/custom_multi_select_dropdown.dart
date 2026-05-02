import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class CustomMultiSelectDropdown<T> extends StatefulWidget {
  final String heading;
  final String hintText;
  final List<T> items;
  final List<T> selectedItems;
  final String Function(T) itemLabel;
  final void Function(List<T>) onChanged;
  final bool enabled;

  const CustomMultiSelectDropdown({
    super.key,
    required this.heading,
    required this.hintText,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    required this.selectedItems,
    this.enabled = true,
  });

  @override
  State<CustomMultiSelectDropdown<T>> createState() =>
      _CustomMultiSelectDropdownState<T>();
}

class _CustomMultiSelectDropdownState<T>
    extends State<CustomMultiSelectDropdown<T>> {
  bool isDropdownOpen = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late List<T> _selectedItems;

  @override
  void initState() {
    super.initState();
    _selectedItems = List.from(widget.selectedItems);
  }

  @override
  void didUpdateWidget(CustomMultiSelectDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedItems != widget.selectedItems) {
      _selectedItems = List.from(widget.selectedItems);
    }
  }

  void _toggleDropdown() {
    if (isDropdownOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {
      isDropdownOpen = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() {
        isDropdownOpen = false;
      });
    }
  }

  void _toggleSelection(T item) {
    setState(() {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
      }
      widget.onChanged(List.from(_selectedItems));
    });
    _updateOverlay();
  }

  void _updateOverlay() {
    if (isDropdownOpen && _overlayEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _overlayEntry?.markNeedsBuild();
      });
    }
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0.0, size.height + 5.0),
          child: Material(
            elevation: 4.0,
            borderRadius: BorderRadius.circular(6),
            color: blackColor,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(6),
                color: blackColor,
              ),
              constraints: const BoxConstraints(maxHeight: 300),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with selected count
                  if (_selectedItems.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: pinkColor.withOpacity(0.1),
                        border: Border(
                          bottom: BorderSide(
                            color: pinkColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "${_selectedItems.length} selected",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedItems.clear();
                                widget.onChanged(List.from(_selectedItems));
                              });
                              _updateOverlay();
                            },
                            child: const CustomText(
                              text: "Clear All",
                              textColor: pinkColor,
                              textSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Dropdown items list
                  Flexible(
                    child: widget.items.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CustomText(
                              text: "No options available",
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: widget.items.length,
                            itemBuilder: (context, index) {
                              final item = widget.items[index];
                              final isSelected = _selectedItems.contains(item);
                              return InkWell(
                                onTap: () => _toggleSelection(item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? pinkColor.withOpacity(0.15)
                                        : Colors.transparent,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: whiteColor.withOpacity(0.1),
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: isSelected
                                                ? pinkColor
                                                : whiteColor,
                                            width: 1.5,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          color: isSelected
                                              ? pinkColor
                                              : Colors.transparent,
                                        ),
                                        child: isSelected
                                            ? const Icon(
                                                Icons.check,
                                                color: whiteColor,
                                                size: 14,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CustomText(
                                          text: widget.itemLabel(item),
                                          textColor: whiteColor,
                                          textSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Close dropdown first to remove overlay entry
    if (isDropdownOpen) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
    super.dispose();
  }

  String _getDisplayText() {
    if (_selectedItems.isEmpty) {
      return widget.hintText;
    } else if (_selectedItems.length == 1) {
      return widget.itemLabel(_selectedItems.first);
    } else {
      return "Multiple";
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.heading.isNotEmpty)
            CustomText(
              text: widget.heading,
              textColor: whiteColor,
              textSize: 12,
              fontWeight: FontWeight.w300,
            ),
          if (widget.heading.isNotEmpty) const SizedBox(height: 8),
          InkWell(
            onTap: widget.enabled ? _toggleDropdown : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDropdownOpen ? pinkColor : whiteColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(6),
                // color: blackColor,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: _getDisplayText(),
                      textColor: _selectedItems.isNotEmpty
                          ? whiteColor
                          : whiteColor.withOpacity(0.5),
                      textSize: 12,
                    ),
                  ),
                  Icon(
                    isDropdownOpen
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                    color: pinkColor,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
