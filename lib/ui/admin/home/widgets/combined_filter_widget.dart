import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_calendar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

class CombinedFilterWidget extends StatefulWidget {
  final FilterPage page;
  final VoidCallback onCalendarFilterApplied;
  final VoidCallback onCalendarFilterCleared;

  const CombinedFilterWidget({
    super.key,
    required this.page,
    required this.onCalendarFilterApplied,
    required this.onCalendarFilterCleared,
  });

  @override
  State<CombinedFilterWidget> createState() => _CombinedFilterWidgetState();
}

class _CombinedFilterWidgetState extends State<CombinedFilterWidget> {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminEventsController>();

    return GestureDetector(
      onTapDown: (details) =>
          _showFilterOptions(context, details.globalPosition, controller),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Center(
              child: Icon(
                Icons.filter_list,
                color: Colors.white,
                size: isTab() ? 3.4.h : 34,
              ),
            ),
          ),
          // Combined filter count badge
          Obx(() {
            final filterCount =
                controller.getSelectedFilters(widget.page).length;
            final hasDateFilter =
                controller.startDateController.text.isNotEmpty ||
                    controller.endDateController.text.isNotEmpty;
            final totalCount = filterCount + (hasDateFilter ? 1 : 0);

            return totalCount > 0
                ? Positioned(
                    right: 0,
                    top: -10,
                    child: Container(
                      width: 6.w,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF00FF),
                        shape: BoxShape.circle,
                        border: Border.all(color: whiteColor),
                      ),
                      child: Center(
                        child: CustomText(
                          text: '$totalCount',
                          textSize: 9,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        // child: Text(
                        //   '$totalCount',
                        //   textAlign: TextAlign.center,
                        //   style: TextStyle(
                        //     color: whiteColor,
                        //     fontSize: 9.sp,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  void _showFilterOptions(
      BuildContext context, Offset offset, AdminEventsController controller) {
    final usermodel = Get.find<Storage>().restoreUserData();
    showMenu(
      color: blackColor,
      context: context,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.calendar_month_rounded, color: pinkColor),
            title: const Text('Calendar Filter',
                style: TextStyle(color: whiteColor)),
            onTap: () {
              Navigator.pop(context);
              _showCalendarFilterOption(context, controller);
            },
          ),
        ),
        if (usermodel.userRole != "coordinator")
          PopupMenuItem(
            child: ListTile(
              leading: const Icon(Icons.filter_alt, color: pinkColor),
              title: const Text('Event Filter',
                  style: TextStyle(color: whiteColor)),
              onTap: () {
                Navigator.pop(context);
                _showEventFilterOptions(context, offset, controller);
              },
            ),
          ),
        PopupMenuItem(
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              final filters = controller.getSelectedFilters(widget.page);
              final sortMap = controller.getFilterSortMap(widget.page);

              filters.clear();
              sortMap.updateAll(
                  (key, value) => key == 'archived' ? 'desc' : 'asc');

              controller.applyFilters(
                  widget.page, RxList.of(filters), RxMap.of(sortMap));
              controller.startDateController.clear();
              controller.endDateController.clear();
              setState(() {
                widget.onCalendarFilterCleared();
              });
            },
            child: const Text("Clear All", style: TextStyle(color: whiteColor)),
          ),
        ),
      ],
    );
  }

  void _showEventFilterOptions(
      BuildContext context, Offset offset, AdminEventsController controller) {
    showMenu(
      color: blackColor,
      context: context,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        _buildFilterItem('ongoing', controller),
        _buildFilterItem('upcoming', controller),
        _buildFilterItem('past', controller),
        _buildFilterItem('cancelled', controller),
        _buildFilterItem('archived', controller),
        PopupMenuItem(
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              final filters = controller.getSelectedFilters(widget.page);
              final sortMap = controller.getFilterSortMap(widget.page);

              filters.clear();
              sortMap.updateAll(
                  (key, value) => key == 'archived' ? 'desc' : 'asc');

              controller.applyFilters(
                  widget.page, RxList.of(filters), RxMap.of(sortMap));
            },
            child: const Text("Clear All", style: TextStyle(color: whiteColor)),
          ),
        ),
      ],
    );
  }

  void _showCalendarFilterOption(
      BuildContext context, AdminEventsController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: blackColor,
        title: const Text("Date Filter", style: TextStyle(color: whiteColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => _showCustomDatePicker(
                context,
                true,
                controller.startDateController,
                controller,
              ),
              child: CustomTextField(
                heading: "Start Date",
                controller: controller.startDateController,
                hintText: "MM/DD/YYYY",
                suffixIcon: 'assets/images/ic_calender.png',
                enabled: false,
              ),
            ),
            SizedBox(height: 2.h),
            InkWell(
              onTap: () => _showCustomDatePicker(
                context,
                false,
                controller.endDateController,
                controller,
              ),
              child: CustomTextField(
                heading: "End Date",
                controller: controller.endDateController,
                hintText: "MM/DD/YYYY",
                suffixIcon: 'assets/images/ic_calender.png',
                enabled: false,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.startDateController.clear();
              controller.endDateController.clear();
              setState(() {
                widget.onCalendarFilterCleared();
              });
            },
            child: const CustomText(
              text: "Clear",
              textColor: pinkColor,
              textSize: 12,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                widget.onCalendarFilterApplied();
              });
            },
            child: const CustomText(
              text: "Apply",
              textColor: pinkColor,
              textSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomDatePicker(
      BuildContext context,
      bool isStartDate,
      TextEditingController controller,
      AdminEventsController eventsController) {
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: whiteColor,
          title: Text(
            isStartDate ? "Select Start Date" : "Select End Date",
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: blackColor),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: CustomCalendar(
              selectedDate: selectedDate,
              controller: controller,
              onDatePicked: (pickedDate) {
                if (pickedDate != null) {
                  controller.text = DateFormat('MM/dd/yyyy').format(
                      DateFormat('yyyy-MM-dd').parse(pickedDate.toString()));
                }
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  PopupMenuItem _buildFilterItem(
      String filter, AdminEventsController controller) {
    return PopupMenuItem(
      child: Obx(() {
        final filters = controller.getSelectedFilters(widget.page);
        final sortMap = controller.getFilterSortMap(widget.page);
        final isChecked = filters.contains(filter);

        // Get current sort or fallback to default
        final defaultSort = _getDefaultSort(filter);
        final sortOrder = sortMap[filter] ?? defaultSort;

        return ListTile(
          horizontalTitleGap: 0.0,
          title: Text(filter.capitalizeFirst ?? filter,
              style: const TextStyle(color: whiteColor)),
          leading: Checkbox(
            side: const BorderSide(color: whiteColor, width: 1),
            value: isChecked,
            onChanged: (value) {
              if (value == true && !filters.contains(filter)) {
                filters.add(filter);
                // Reset to default when added
                sortMap[filter] = _getDefaultSort(filter);
              } else if (value == false && filters.contains(filter)) {
                filters.remove(filter);
                // Also reset the sort to default
                sortMap[filter] = _getDefaultSort(filter);
              }

              controller.applyFilters(
                widget.page,
                RxList.of(filters),
                RxMap.of(sortMap),
              );
            },
          ),
          trailing: IconButton(
            icon: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sortOrder == 'asc' ? 'A-Z' : 'Z-A',
                    style: const TextStyle(fontSize: 12, color: whiteColor),
                  ),
                  Icon(
                    sortOrder == 'asc'
                        ? Icons.arrow_downward // Show ↓ for ascending
                        : Icons.arrow_upward, // Show ↑ for descending
                    size: 16,
                    color: whiteColor,
                  ),
                ],
              ),
            ),
            onPressed: () {
              sortMap[filter] = sortOrder == 'asc' ? 'desc' : 'asc';
              controller.applyFilters(
                widget.page,
                RxList.of(filters),
                RxMap.of(sortMap),
              );
            },
          ),
        );
      }),
    );
  }

  String _getDefaultSort(String filter) {
    return (filter == 'archived' || filter == 'past') ? 'desc' : 'asc';
  }

  bool isTab() {
    return SizerUtil.deviceType == DeviceType.tablet;
  }
}
