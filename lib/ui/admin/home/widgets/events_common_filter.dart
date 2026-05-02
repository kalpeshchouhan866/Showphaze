import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class AdminEventsFilterWidget extends StatelessWidget {
  final FilterPage page;

  const AdminEventsFilterWidget({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminEventsController>();

    return GestureDetector(
      onTapDown: (details) =>
          _showFilterOptions(context, details.globalPosition, controller),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 5.5.h,
            width: 5.5.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: whiteColor),
            ),
            child: Center(
              child: Icon(
                Icons.filter_alt,
                color: Colors.white,
                size: isTab() ? 3.4.h : 25,
              ),
            ),
          ),
          // Filter count badge
          Obx(() {
            final filterCount = controller.getSelectedFilters(page).length;
            return filterCount > 0
                ? Positioned(
                    right: -0.5.w,
                    top: -1.h,
                    child: Container(
                      width: 7.w,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF00FF),
                        shape: BoxShape.circle,
                        border: Border.all(color: whiteColor),
                      ),
                      child: Center(
                        child: Text(
                          '$filterCount',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
    showMenu(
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
              final filters = controller.getSelectedFilters(page);
              final sortMap = controller.getFilterSortMap(page);

              filters.clear();
              sortMap.updateAll(
                  (key, value) => key == 'archived' ? 'desc' : 'asc');

              controller.applyFilters(
                  page, RxList.of(filters), RxMap.of(sortMap));
            },
            child: const Text("Clear All"),
          ),
        ),
      ],
    );
  }

  String _getDefaultSort(String filter) {
    return (filter == 'archived' || filter == 'past') ? 'desc' : 'asc';
  }

  PopupMenuItem _buildFilterItem(
      String filter, AdminEventsController controller) {
    return PopupMenuItem(
      child: Obx(() {
        final filters = controller.getSelectedFilters(page);
        final sortMap = controller.getFilterSortMap(page);
        final isChecked = filters.contains(filter);

        // Get current sort or fallback to default
        final defaultSort = _getDefaultSort(filter);
        final sortOrder = sortMap[filter] ?? defaultSort;

        return ListTile(
          horizontalTitleGap: 0.0,
          title: Text(filter.capitalizeFirst ?? filter),
          leading: Checkbox(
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
                page,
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
                    style: const TextStyle(fontSize: 12),
                  ),
                  Icon(
                    sortOrder == 'asc'
                        ? Icons.arrow_downward // Show ↓ for ascending
                        : Icons.arrow_upward, // Show ↑ for descending
                    size: 16,
                  ),
                ],
              ),
            ),
            onPressed: () {
              sortMap[filter] = sortOrder == 'asc' ? 'desc' : 'asc';
              controller.applyFilters(
                page,
                RxList.of(filters),
                RxMap.of(sortMap),
              );
            },
          ),
        );
      }),
    );
  }
}
