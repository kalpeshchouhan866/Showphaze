import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/ui/admin/reports/controller/admin_reports_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AssignedByUsersReportScreen extends StatefulWidget {
  const AssignedByUsersReportScreen({super.key});

  @override
  State<AssignedByUsersReportScreen> createState() =>
      _AssignedByUsersReportScreenState();
}

class _AssignedByUsersReportScreenState
    extends State<AssignedByUsersReportScreen> {
  // Controllers for date fields
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final adminReportController = Get.put(AdminReportsController());

  // Selected values for dropdowns
  String selectedAssignedBy = "All";
  String selectedState = "All";
  String selectedEvent = "All";
  String selectedHRApproved = "Exclude HR UnApproved Contractors";

  // Checkbox state
  bool totalShiftsOnly = false;

  // Dropdown options
  final List<String> assignedByOptions = ["All"]; // Add actual options from API
  final List<String> hrApprovedOptions = [
    "Exclude HR UnApproved Contractors",
    "Include HR UnApproved Contractors"
  ];

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      adminReportController.hitGetAssignedUserApi();
      adminReportController.hitGetAllStateApiWithAssignedBy([]);
      adminReportController.hitGetEventsForReportsApiWithAssignedBy([], []);
    });
    super.initState();
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 2.h,
            ),
            const CustomText(
              text: "Assigned By Users Report",
              textColor: whiteColor,
              textSize: 16,
            ),
            SizedBox(
              height: 2.h,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: pinkColor, width: 1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Assigned By Dropdown with API Search
                      const CustomText(
                        text: "Assigned By",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                      SizedBox(height: 0.5.h),
                      DropdownSearch<UserModel>(
                        dropdownButtonProps: DropdownButtonProps(
                          isVisible: true,
                          icon: Icon(Icons.keyboard_arrow_down),
                        ),
                        asyncItems: (String filter) async {
                          var list =
                              await adminReportController.hitGetAssignedUserApi(
                            search: filter,
                            showLoader: false,
                          );
                          return [UserModel(name: "All", id: "All"), ...list];
                        },
                        itemAsString: (UserModel u) => u.name ?? "",
                        selectedItem: selectedAssignedBy == "All"
                            ? UserModel(name: "All")
                            : adminReportController.assignedUserList.value
                                .firstWhereOrNull(
                                    (u) => u.name == selectedAssignedBy),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 15),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide: const BorderSide(
                                  color: Colors.white, width: 0.8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide: const BorderSide(
                                  color: Colors.white, width: 0.8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide:
                                  const BorderSide(color: pinkColor, width: 1),
                            ),
                            hintText: "All",
                            hintStyle: TextStyle(
                              fontSize: isTab() ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: whiteColor,
                            ),
                          ),
                          baseStyle: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: whiteColor,
                          ),
                        ),
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          isFilterOnline: true,
                          searchFieldProps: TextFieldProps(
                            style: const TextStyle(color: whiteColor),
                            decoration: InputDecoration(
                              hintText: "Search...",
                              hintStyle: const TextStyle(color: Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: pinkColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: pinkColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: pinkColor),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                            ),
                          ),
                          menuProps: MenuProps(
                            backgroundColor: blackColor,
                            borderRadius: BorderRadius.circular(10),
                            // shape: Border.all(color: whiteColor)
                          ),
                          itemBuilder: (context, item, isSelected) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 10),
                              child: Text(
                                item.name ?? "",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: isTab() ? 8.sp : 11.sp,
                                ),
                              ),
                            );
                          },
                        ),
                        onChanged: (UserModel? value) {
                          setState(() {
                            selectedAssignedBy = value?.name ?? "All";
                          });

                          // When a user is selected, call state and event APIs
                          if (value != null && value.name != "All") {
                            if (value.id != null) {
                              // Call state and event APIs with assignedBy payload
                              adminReportController
                                  .hitGetAllStateApiWithAssignedBy([value.id!]);
                              adminReportController
                                  .hitGetEventsForReportsApiWithAssignedBy(
                                      [value.id!], []);
                            }
                          } else {
                            // If "All" is selected, fetch all states and events
                            // adminReportController
                            //     .hitGetAllStateApiWithAssignedBy([]);
                            // adminReportController
                            //     .hitGetEventsForReportsApiWithAssignedBy(
                            //         [], []);
                          }
                        },
                      ),
                      SizedBox(height: 2.h),

                      // State Dropdown - Using Generic Dropdown
                      Obx(
                        () => GenericReportDropdown(
                          heading: "State",
                          items: adminReportController
                              .w2ContractorVenueStateList.value,
                          selectedValue: selectedState,
                          onChanged: (value) {
                            setState(() {
                              selectedState = value ?? "All";
                            });
                          },
                          itemId: (item) => item.id ?? "",
                          itemDisplayText: (item) => item.venueState ?? "",
                          // enableSearch: true,
                          // onSearch: (query) {
                          //   setState(() {
                          //     adminReportController
                          //             .w2ContractorVenueStateList.value =
                          //         adminReportController
                          //             .w2ContractorVenueStateList.value
                          //             .where((item) => item.venueState!
                          //                 .toLowerCase()
                          //                 .contains(query.toLowerCase()))
                          //             .toList();
                          //   });
                          // },
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // Events Dropdown - Using Generic Dropdown
                      Obx(
                        () => GenericReportDropdown(
                          heading: "Events",
                          items: adminReportController
                              .w2ContractorEventDetailList.value,
                          selectedValue: selectedEvent,
                          onChanged: (value) {
                            setState(() {
                              selectedEvent = value ?? "All";
                            });
                          },
                          itemId: (item) => item.id ?? "",
                          itemDisplayText: (item) => item.eventName ?? "",
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // HR Approved Dropdown
                      CustomDropdownButton(
                        heading: "HR Approved",
                        items: hrApprovedOptions,
                        selectedValue: selectedHRApproved,
                        onChanged: (value) {
                          setState(() {
                            selectedHRApproved =
                                value ?? "Exclude HR UnApproved Contractors";
                          });
                        },
                      ),
                      SizedBox(height: 2.h),

                      // Date Fields Row
                      Row(
                        children: [
                          // Start Date
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                CustomWidgets.showCustomDatePicker(
                                  context: Get.context!,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime(2100),
                                  onDateSelected: (date) {
                                    startDateController.text =
                                        date.toIso8601String().split('T')[0];
                                  },
                                );
                                // _selectDate(context, true);
                              },
                              child: CustomTextField(
                                heading: "Start Date",
                                controller: startDateController,
                                hintText: "MM/DD/YYYY",
                                suffixIcon: 'assets/images/ic_calender.png',
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                maxLines: 1,
                                enabled: false,
                              ),
                            ),
                          ),
                          SizedBox(width: 2.w),

                          // End Date
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                CustomWidgets.showCustomDatePicker(
                                  context: Get.context!,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                  onDateSelected: (date) {
                                    endDateController.text =
                                        date.toIso8601String().split('T')[0];
                                  },
                                );
                                // _selectDate(context, false);
                              },
                              child: CustomTextField(
                                heading: "End Date",
                                controller: endDateController,
                                maxLines: 1,
                                hintText: "MM/DD/YYYY",
                                suffixIcon: 'assets/images/ic_calender.png',
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                enabled: false,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      // Options Section with Checkbox
                      const CustomText(
                        text: "Options",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                      SizedBox(height: 0.5.h),
                      Row(
                        children: [
                          Checkbox(
                            value: totalShiftsOnly,
                            onChanged: (value) {
                              setState(() {
                                totalShiftsOnly = value ?? false;
                              });
                            },
                            activeColor: pinkColor,
                            checkColor: whiteColor,
                            side: const BorderSide(color: whiteColor),
                          ),
                          const CustomText(
                            text: "Total Shifts Only",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      // Action Buttons Row
                      Row(
                        children: [
                          // Clear Filters Button
                          Expanded(
                            child: CustomStrokeBtn(
                              onTap: _clearFilters,
                              title: "Clear Filters",
                            ),
                          ),
                          SizedBox(width: 2.h),

                          // Get Report Button
                          Expanded(
                            child: CustomButton(
                              onTap: _getReport,
                              color: pinkColor,
                              title: "Get Report",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Clear all filters
  void _clearFilters() {
    setState(() {
      selectedAssignedBy = "All";
      selectedState = "All";
      selectedEvent = "All";
      selectedHRApproved = "Exclude HR UnApproved Contractors";
      startDateController.clear();
      endDateController.clear();
      totalShiftsOnly = false;
    });
    CustomWidgets.successSnackBar(content: "Filters cleared");
  }

  // Get report function
  void _getReport() {
    // Validate required fields
    // if (startDateController.text.isEmpty || endDateController.text.isEmpty) {
    //   CustomWidgets.errorSnackBar(
    //     content: "Please select start and end dates",
    //   );
    //   return;
    // }

    // Map HR Approved dropdown value to API parameter
    dynamic gustoApprovedValue;
    if (selectedHRApproved == "Exclude HR UnApproved Contractors") {
      gustoApprovedValue = true;
    } else if (selectedHRApproved == "Include HR UnApproved Contractors") {
      gustoApprovedValue = "both";
    } else {
      gustoApprovedValue = "both"; // Default
    }

    // Get the actual IDs for assignedBy, state, and event
    String assignedById = selectedAssignedBy;
    String stateValue = selectedState;
    String eventIdValue = selectedEvent;

    // If a specific user is selected, get their ID
    if (selectedAssignedBy != "All") {
      var selectedUser = adminReportController.assignedUserList.value
          .firstWhereOrNull((user) => user.name == selectedAssignedBy);
      if (selectedUser != null) {
        assignedById = selectedUser.id ?? selectedAssignedBy;
      }
    }

    // If a specific state is selected, get its ID
    if (selectedState != "All") {
      var selectedStateModel = adminReportController
          .w2ContractorVenueStateList.value
          .firstWhereOrNull((state) => state.venueState == selectedState);
      if (selectedStateModel != null) {
        stateValue = selectedStateModel.id ?? selectedState;
      }
    }

    // If a specific event is selected, get its ID
    if (selectedEvent != "All") {
      var selectedEventModel = adminReportController
          .w2ContractorEventDetailList.value
          .firstWhereOrNull((event) => event.eventName == selectedEvent);
      if (selectedEventModel != null) {
        eventIdValue = selectedEventModel.id ?? selectedEvent;
      }
    }

    // Call the export API
    adminReportController.hitExportAssignedByUsersReportApi(
      assignedBy: assignedById,
      state: stateValue,
      eventId: eventIdValue,
      gustoApproved: gustoApprovedValue,
      totalShiftsOnly: totalShiftsOnly,
      startDate: startDateController.text,
      endDate: endDateController.text,
    );
  }
}

// Generic Dropdown Widget for Report Filters with Inline Search
class GenericReportDropdown<T> extends StatefulWidget {
  final String? heading;
  final List<T> items;
  final String selectedValue;
  final ValueChanged<String?> onChanged;
  final String Function(T) itemId;
  final String Function(T) itemDisplayText;
  final bool enableSearch;
  final ValueChanged<String>?
      onSearch; // Optional: if provided, calls API; otherwise filters locally

  const GenericReportDropdown({
    super.key,
    this.heading,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    required this.itemId,
    required this.itemDisplayText,
    this.enableSearch = true,
    this.onSearch, // API search callback
  });

  @override
  State<GenericReportDropdown<T>> createState() =>
      _GenericReportDropdownState<T>();
}

class _GenericReportDropdownState<T> extends State<GenericReportDropdown<T>> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  bool isDropdownOpen = false;
  Timer? _debounce; // For API search debouncing

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(GenericReportDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      if (!isDropdownOpen) {
        searchController.clear();
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _filterItems(String query) {
    if (widget.onSearch != null) {
      // API search mode with debouncing
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        widget.onSearch!(query);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (widget.heading ?? "").isNotEmpty,
          child: Text(
            widget.heading ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              height: 6.h,
              width: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.width
                  : MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 0.8),
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<String>(
                  iconStyleData: const IconStyleData(
                    icon: Icon(Icons.keyboard_arrow_down),
                    iconEnabledColor: Colors.transparent,
                  ),
                  isExpanded: true,
                  isDense: true,
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 60.h,
                    decoration: BoxDecoration(
                      color: blackColor,
                      border: Border.all(color: whiteColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  hint: Text(
                    widget.selectedValue,
                    style: TextStyle(
                      fontSize: isTab() ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      color: widget.selectedValue.isEmpty
                          ? lightWhiteColor
                          : whiteColor,
                    ),
                  ),
                  items: [
                    // Add "All" option
                    DropdownMenuItem<String>(
                      value: "All",
                      child: Text(
                        "All",
                        style: TextStyle(
                          color: whiteColor,
                          fontSize: isTab() ? 8.sp : 11.sp,
                        ),
                      ),
                    ),
                    // Add items from the filtered list
                    ...widget.items.map((T item) {
                      return DropdownMenuItem<String>(
                        value: widget.itemDisplayText(item),
                        child: Text(
                          widget.itemDisplayText(item),
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: isTab() ? 8.sp : 11.sp,
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                  onChanged: widget.onChanged,
                  onMenuStateChange: (isOpen) {
                    setState(() {
                      isDropdownOpen = isOpen;
                      if (isOpen && widget.enableSearch) {
                        searchController.clear();
                        _filterItems('');
                        // Focus on search field when dropdown opens
                        Future.delayed(const Duration(milliseconds: 100), () {
                          searchFocusNode.requestFocus();
                        });
                      }
                    });
                  },
                  dropdownSearchData: widget.enableSearch
                      ? DropdownSearchData(
                          searchController: searchController,
                          searchInnerWidgetHeight: 50,
                          searchInnerWidget: Container(
                            height: 50,
                            padding: const EdgeInsets.only(
                              top: 8,
                              bottom: 4,
                              right: 8,
                              left: 8,
                            ),
                            child: TextFormField(
                              controller: searchController,
                              focusNode: searchFocusNode,
                              style: const TextStyle(color: whiteColor),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                hintText: 'Search...',
                                hintStyle: const TextStyle(
                                    fontSize: 12, color: lightWhiteColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: whiteColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: whiteColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: pinkColor),
                                ),
                              ),
                              onChanged: _filterItems,
                            ),
                          ),
                          searchMatchFn: (item, searchValue) {
                            // If API search is enabled, allow all items (as the list is already filtered by API)
                            if (widget.onSearch != null) {
                              return true;
                            }
                            // Local filtering: Check if item text contains search value
                            return item.value
                                .toString()
                                .toLowerCase()
                                .contains(searchValue.toLowerCase());
                          },
                        )
                      : null,
                ),
              ),
            ),
            const Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.keyboard_arrow_down_sharp,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
