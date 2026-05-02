import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CoordinatorEstDropdownButton extends StatefulWidget {
  final List<CoordinatorData> items;
  final List<CoordinatorData> selectedItems;
  final String? heading;
  final ValueChanged<String?> onChanged;
  final ValueChanged<String?> onDeleted;
  final Widget? subHeading;
  const CoordinatorEstDropdownButton({
    super.key,
    required this.items,
    required this.selectedItems,
    required this.onChanged,
    required this.onDeleted,
    this.heading,
    this.subHeading,
  });

  @override
  State<CoordinatorEstDropdownButton> createState() =>
      _CoordinatorEstDropdownButtonState();
}

class _CoordinatorEstDropdownButtonState
    extends State<CoordinatorEstDropdownButton> {
  bool isDropdownOpened = false;
  TextEditingController searchController = TextEditingController();
  String searchText = '';

  // Get filtered items based on search text
  List<CoordinatorData> get filteredItems {
    if (searchText.isEmpty) {
      return widget.items;
    }
    return widget.items.where((coordinator) {
      final nameMatch = (coordinator.fullName ?? '')
          .toLowerCase()
          .contains(searchText.toLowerCase());
      final emailMatch = (coordinator.email ?? '')
          .toLowerCase()
          .contains(searchText.toLowerCase());
      return nameMatch || emailMatch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((widget.heading ?? "").isNotEmpty)
          // Text(
          //   widget.heading ?? "",
          //   style: TextStyle(
          //     color: Colors.white,
          //     fontWeight: FontWeight.w300,
          //     fontSize: 12.sp,
          //   ),
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: widget.heading!,
                textSize: isTab() ? 4.sp : 8.sp,
                textColor: whiteColor,
              ),
              widget.subHeading != null ? widget.subHeading! : const SizedBox(),
            ],
          ),
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? .5.h : 0),
        InkWell(
          onTap: () {
            setState(() {
              isDropdownOpened = !isDropdownOpened;
              if (!isDropdownOpened) {
                searchText = '';
                searchController.clear();
              }
            });
          },
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.symmetric(
                horizontal: 8, vertical: widget.selectedItems.isEmpty ? 12 : 0),
            decoration: BoxDecoration(
              border: Border.all(color: pinkColor),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: widget.selectedItems.isEmpty
                      ? CustomText(
                          text: "Select Coordinator",
                          textColor: whiteColor,
                          textSize: isTab() ? 4.sp : 14,
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Wrap(
                            spacing: 8.0,
                            // runSpacing: 4.0,
                            children: List.generate(widget.selectedItems.length,
                                (index) {
                              final coordinator = widget.selectedItems[index];
                              return Chip(
                                padding: const EdgeInsets.all(0),
                                onDeleted: () {
                                  setState(() {
                                    widget.selectedItems.removeAt(index);
                                    widget.onDeleted(coordinator.sId);
                                  });
                                },
                                deleteIconColor: whiteColor,
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CustomText(
                                      text: coordinator.fullName ?? "",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    )
                                  ],
                                ),
                                backgroundColor: pinkColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              );
                            }),
                          ),
                        ),
                ),
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isDropdownOpened = !isDropdownOpened;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          isDropdownOpened
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: pinkColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Dropdown list with search
        if (isDropdownOpened)
          Container(
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: whiteColor),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                )
              ],
            ),
            constraints: BoxConstraints(
              maxHeight: 40.h, // Limit dropdown height
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Search field
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: isTab() ? 4.sp : 8.sp,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search here...',
                      hintStyle: TextStyle(
                        color: whiteColor.withOpacity(0.8),
                        fontSize: isTab() ? 4.sp : 10.sp,
                      ),
                      prefixIcon: const Icon(Icons.search, color: pinkColor),
                      filled: true,
                      fillColor: Colors.black45,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: pinkColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: pinkColor),
                      ),
                    ),
                  ),
                ),
                // Dropdown items
                Flexible(
                  child: filteredItems.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: CustomText(
                              text: "No coordinators found",
                              textColor: whiteColor,
                              textSize: isTab() ? 4.sp : 8.sp,
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: whiteColor)),
                              child: ListTile(
                                title: CustomText(
                                  text: item.fullName ?? "",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 4.sp : 8.sp,
                                ),
                                subtitle: item.email != null
                                    ? CustomText(
                                        text: item.email!,
                                        textColor: whiteColor.withOpacity(0.7),
                                        textSize: isTab() ? 3.sp : 6.sp,
                                      )
                                    : null,
                                onTap: () {
                                  if (!widget.selectedItems.contains(item)) {
                                    setState(() {
                                      widget.onChanged(item.sId);
                                      isDropdownOpened = false;
                                      searchText = '';
                                      searchController.clear();
                                    });
                                  }
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
