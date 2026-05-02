import 'dart:async';

import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CustomSearchDropdown<T> extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final List<T> items;
  final Future<List<T>?> Function(String)? onSearchNotFound;
  final String Function(T) displayText;
  final String Function(T)? selectedText;
  final ValueChanged<String?> onChanged;
  final ValueChanged<T>? onDeleted;
  final List<T>? selectedItems;
  final ScrollController? scrollController;
  final bool? isMenuOption;
  final GestureTapDownCallback? onMenuClick;
  final Color dropdownColor;
  final Widget Function(T)? badgeBuilder;

  const CustomSearchDropdown({
    super.key,
    required this.items,
    required this.displayText,
    this.onSearchNotFound,
    required this.onChanged,
    this.selectedValue,
    this.heading,
    this.isMenuOption,
    this.onMenuClick,
    this.dropdownColor = Colors.black,
    this.selectedItems,
    this.onDeleted,
    this.selectedText,
    this.scrollController,
    this.badgeBuilder,
  });

  @override
  _CustomSearchDropdownState<T> createState() =>
      _CustomSearchDropdownState<T>();
}

class _CustomSearchDropdownState<T> extends State<CustomSearchDropdown<T>> {
  bool isDropdownOpen = false;
  String searchQuery = "";
  TextEditingController searchController = TextEditingController();
  bool apiSearched = false;
  bool apiNoResults = false;
  bool apiLoading = false;
  DateTime? lastApiCallTime;
  final Duration apiDebounceDuration = const Duration(milliseconds: 600);
  Timer? _debounce;
  String? lastApiQuery;

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      final newQuery = searchController.text.toLowerCase();
      setState(() {
        searchQuery = newQuery;
        if (searchQuery.isEmpty) {
          // Clear search results in controller
          if (widget.onSearchNotFound != null) {
            widget.onSearchNotFound!(""); // This should clear the search list
          }
        }
        // Only reset apiSearched if the query changed
        if (lastApiQuery != newQuery) {
          apiSearched = false;
          apiNoResults = false;
        }
      });

      // Debounce logic
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      if (isDropdownOpen && searchQuery.isNotEmpty) {
        _debounce = Timer(const Duration(milliseconds: 600), () {
          final filteredItems = widget.items.where((item) {
            return widget
                .displayText(item)
                .toLowerCase()
                .contains(searchQuery.toLowerCase());
          }).toList();
          if (filteredItems.isEmpty && !apiSearched && !apiLoading) {
            _triggerApiSearch();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();

    searchController.dispose();
    super.dispose();
  }

  Future<void> _triggerApiSearch() async {
    if (widget.onSearchNotFound != null &&
        !apiSearched &&
        searchQuery.isNotEmpty) {
      if (lastApiCallTime != null &&
          DateTime.now().difference(lastApiCallTime!) < apiDebounceDuration) {
        return;
      }
      setState(() {
        apiLoading = true;
      });
      lastApiCallTime = DateTime.now();
      lastApiQuery = searchQuery; // Track the last searched query
      final apiResult = await widget.onSearchNotFound!(searchQuery);
      setState(() {
        apiSearched = true;
        apiNoResults = apiResult == null || apiResult.isEmpty;
        apiLoading = false;
      });
      await Future.delayed(apiDebounceDuration);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = widget.items.where((item) {
      return widget
          .displayText(item)
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((widget.heading ?? "").isNotEmpty)
          CustomText(
            text: widget.heading!,
            textSize: 15,
            textColor: whiteColor,
          ),
        const SizedBox(height: 5),
        Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    // height: 60,
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor, width: 0.8),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: whiteColor,
                            ),
                            decoration: InputDecoration(
                              hintText: isDropdownOpen
                                  ? "Search"
                                  : widget.selectedItems!.isEmpty
                                      ? "Select "
                                      : "",
                              hintStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                            ),
                            onTap: () {
                              setState(() {
                                isDropdownOpen = true;
                              });
                            },
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              isDropdownOpen = !isDropdownOpen;
                            });
                          },
                          child: Icon(
                              isDropdownOpen
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: whiteColor),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.isMenuOption == true) const SizedBox(width: 10),
                if (widget.isMenuOption == true)
                  InkWell(
                    onTapDown: widget.onMenuClick,
                    child: const Icon(
                      Icons.more_vert_rounded,
                      color: whiteColor,
                      size: 26,
                    ),
                  ),
              ],
            ),
            if (!isDropdownOpen)
              Positioned(
                top: 5,
                right: 35,
                left: 2.w,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: widget.selectedItems
                              ?.where((role) =>
                                  widget.selectedText != null &&
                                  widget.selectedText!(role).isNotEmpty)
                              .map(
                                (role) => Chip(
                                  backgroundColor: pinkColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  deleteIconColor: whiteColor,
                                  padding: const EdgeInsets.all(0),
                                  onDeleted: () {
                                    widget.selectedItems?.remove(role);
                                    if (widget.onDeleted != null) {
                                      widget.onDeleted!(role);
                                    }
                                  },
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        widget.selectedText != null
                                            ? widget.selectedText!(role)
                                            : "",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (widget.badgeBuilder != null) ...[
                                        const SizedBox(width: 6),
                                        widget.badgeBuilder!(role),
                                      ],
                                    ],
                                  ),
                                ),
                              )
                              .toList() ??
                          [],
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (isDropdownOpen) ...[
          filteredItems.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text(
                        apiSearched && apiNoResults
                            ? "No data found "
                            : "No data found",
                        style: const TextStyle(color: whiteColor, fontSize: 14),
                      ),
                    ],
                  ),
                )
              : Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.dropdownColor,
                    border: Border.all(color: pinkColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  constraints: const BoxConstraints(
                    minHeight: 80,
                    minWidth: double.infinity,
                    maxHeight: 250,
                  ),
                  child: ListView.separated(
                    controller: widget.scrollController,
                    itemCount: filteredItems.length,
                    shrinkWrap: true,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: pinkColor),
                        ),
                        child: ListTile(
                          title: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                text: widget.displayText(item),
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                              if (widget.badgeBuilder != null) ...[
                                const SizedBox(width: 6),
                                widget.badgeBuilder!(item),
                              ],
                            ],
                          ),
                          onTap: () {
                            setState(() {
                              isDropdownOpen = false;
                              searchController.clear();
                              searchQuery = "";
                            });
                            // widget.onChanged(widget.displayText(item));
                            widget.onChanged((item as dynamic).sId);
                          },
                        ),
                      );
                    },
                  ),
                ),
        ],
      ],
    );
  }
}
