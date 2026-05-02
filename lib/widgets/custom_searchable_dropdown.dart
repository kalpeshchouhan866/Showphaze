import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class CustomSearchableDropdown<T> extends StatefulWidget {
  final String heading;
  final String hintText;
  final String searchHintText;
  final List<T> items;
  final T? selectedItem;
  final String Function(T) itemLabel;
  final void Function(T?) onChanged;
  final bool enabled;

  const CustomSearchableDropdown({
    super.key,
    required this.heading,
    required this.hintText,
    required this.searchHintText,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.selectedItem,
    this.enabled = true,
  });

  @override
  State<CustomSearchableDropdown<T>> createState() =>
      _CustomSearchableDropdownState<T>();
}

class _CustomSearchableDropdownState<T>
    extends State<CustomSearchableDropdown<T>> {
  final TextEditingController searchController = TextEditingController();
  List<T> filteredItems = [];
  bool isDropdownOpen = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    searchController.addListener(_filterItems);
  }

  @override
  void didUpdateWidget(CustomSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      filteredItems = widget.items;
      _filterItems();
    }
  }

  void _filterItems() {
    if (!mounted) return; // Prevent setState on disposed widget
    final query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredItems = widget.items;
      } else {
        filteredItems = widget.items
            .where(
                (item) => widget.itemLabel(item).toLowerCase().contains(query))
            .toList();
      }
    });
    _updateOverlay();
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
                  // Search field inside dropdown
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: searchController,
                      style: const TextStyle(color: whiteColor, fontSize: 12),
                      decoration: InputDecoration(
                        hintText: widget.searchHintText,
                        hintStyle: TextStyle(
                          color: whiteColor.withOpacity(0.5),
                          fontSize: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: pinkColor,
                          size: 20,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: whiteColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: whiteColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: pinkColor),
                        ),
                        filled: true,
                        fillColor: blackColor,
                      ),
                      textInputAction: TextInputAction.search,
                    ),
                  ),
                  const Divider(color: pinkColor, height: 1),
                  // Dropdown items list
                  Flexible(
                    child: filteredItems.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CustomText(
                              text: "No results found",
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final isSelected = widget.selectedItem == item;
                              return InkWell(
                                onTap: () {
                                  widget.onChanged(item);
                                  _closeDropdown();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? pinkColor.withOpacity(0.2)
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
                                      Expanded(
                                        child: CustomText(
                                          text: widget.itemLabel(item),
                                          textColor: whiteColor,
                                          textSize: 12,
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check,
                                          color: pinkColor,
                                          size: 18,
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
    // Remove listener before disposing
    searchController.removeListener(_filterItems);
    searchController.dispose();
    super.dispose();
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
                color: blackColor,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CustomText(
                      text: widget.selectedItem != null
                          ? widget.itemLabel(widget.selectedItem as T)
                          : widget.hintText,
                      textColor: widget.selectedItem != null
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
