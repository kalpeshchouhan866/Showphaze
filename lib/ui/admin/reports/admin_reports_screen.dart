import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/reports/controller/admin_reports_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  final adminReportController = Get.put(AdminReportsController());
  final selected1099EndDateController = TextEditingController();
  final selected1099StartDateController = TextEditingController();
  final selectedW2EndDateController = TextEditingController();
  final selectedW2StartDateController = TextEditingController();

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    adminReportController.hitGet1099ContractorApi();
    adminReportController.hitGetW2ContractorApi();
    super.initState();
  }

  @override
  void dispose() {
    adminReportController.get1099ContractorList.clear();
    adminReportController.getW2ContractorList.clear();
    adminReportController.get1099ContractorVenueStateList.clear();
    adminReportController.get1099ContractorEventDetailList.clear();
    adminReportController.w2ContractorVenueStateList.clear();
    adminReportController.w2ContractorEventDetailList.clear();
    adminReportController.selected1099ContractorId.clear();
    adminReportController.selected1099eventId.clear();
    adminReportController.selected1099StateList.clear();
    adminReportController.selectedW2ContractorId.clear();
    adminReportController.selectedW2StateList.clear();
    adminReportController.selectedW2eventId.clear();
    adminReportController.selected1099Contractor.value = "Search Contractor";
    adminReportController.selected1099State.value = "Select State";
    adminReportController.selected1099Event.value = "Select Event";
    adminReportController.selectedW2Contractor.value = "Search Contractor";
    adminReportController.selectedW2State.value = "Select State";
    adminReportController.selectedW2Event.value = "Select Event";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(child: Obx(() {
        return Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 2.h,
            ),
            const CustomText(
              text: "Contractor Work Report",
              textColor: whiteColor,
              textSize: 16,
            ),
            SizedBox(
              height: 1.h,
            ),
            Container(
              height: 5.5.h,
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(5)),
              child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(
                      fontSize: isTab() ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      fontFamily: "Kanit"),
                  dividerColor: Colors.transparent,
                  indicator: const BoxDecoration(
                    color: pinkColor,
                  ),
                  labelColor: whiteColor,
                  unselectedLabelColor: whiteColor,
                  controller: tabController,
                  tabs: const [
                    Tab(
                      text: '1099 Contractors',
                    ),
                    Tab(
                      text: 'W2 Contractors',
                    ),
                  ]),
            ),
            SizedBox(
              height: 2.h,
            ),
            Expanded(
              child: TabBarView(
                  controller: tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    reportCardWidget(
                        "1099 Contractor",
                        adminReportController.get1099ContractorList
                            .map((e) => {
                                  'id': e.id,
                                  'name': e.preferredName?.isNotEmpty == true
                                      ? e.preferredName
                                      : "${e.firstName} ${e.lastName}",
                                  'preferredName': e.preferredName,
                                  'email': e.email,
                                  'companyName': e.companyName
                                })
                            .toList(),
                        false),
                    reportCardWidget(
                        "W2 Contractor",
                        adminReportController.getW2ContractorList
                            .map((e) => {
                                  'id': e.id,
                                  'name': "${e.firstName} ${e.lastName}"
                                })
                            .toList(),
                        true),
                  ]),
            )
          ],
        );
      })),
    );
  }

  Widget reportCardWidget(String title,
      List<Map<String, dynamic>> contractorList, bool isW2Contractor) {
    return SingleChildScrollView(
      child: Obx(
        () => Wrap(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 1),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                children: [
                  CustomReportDropdown(
                      selectedValue: isW2Contractor
                          ? adminReportController.selectedW2Contractor.value
                          : adminReportController.selected1099Contractor.value,
                      onChanged: (e) async {
                        isW2Contractor
                            ? adminReportController.selectedW2Contractor.value =
                                e["name"]!
                            : adminReportController
                                .selected1099Contractor.value = e["name"]!;
                        if (e["id"] == 'all') {
                          isW2Contractor
                              ? adminReportController.selectedW2ContractorId =
                                  contractorList
                                      .map((e) => e["id"].toString())
                                      .toList()
                              : adminReportController.selected1099ContractorId =
                                  contractorList
                                      .map((e) => e["id"].toString())
                                      .toList();
                        } else {
                          isW2Contractor
                              ? adminReportController.selectedW2ContractorId = [
                                  e["id"]!
                                ]
                              : adminReportController.selected1099ContractorId =
                                  [e["id"]!];
                        }
                        isW2Contractor
                            ? adminReportController.selectedW2State.value =
                                "All"
                            : adminReportController.selected1099State.value =
                                "All";
                        isW2Contractor
                            ? adminReportController.selectedW2Event.value =
                                "All"
                            : adminReportController.selected1099Event.value =
                                "All";

                        await adminReportController.hitGetAllStateApi(
                            isW2Contractor
                                ? adminReportController.selectedW2ContractorId
                                : adminReportController
                                    .selected1099ContractorId,
                            isW2Contractor);
                        isW2Contractor
                            ? adminReportController.selectedW2StateList =
                                adminReportController.w2ContractorVenueStateList
                                    .map((e) => e.venueState.toString())
                                    .toList()
                            : adminReportController.selected1099StateList =
                                adminReportController
                                    .get1099ContractorVenueStateList
                                    .map((e) => e.venueState.toString())
                                    .toList();
                        await adminReportController.hitGetEventsForReportsApi(
                            isW2Contractor
                                ? adminReportController.selectedW2ContractorId
                                : adminReportController
                                    .selected1099ContractorId,
                            isW2Contractor
                                ? adminReportController.selectedW2StateList
                                : adminReportController.selected1099StateList,
                            isW2Contractor);
                        isW2Contractor
                            ? adminReportController.selectedW2eventId =
                                adminReportController
                                    .w2ContractorEventDetailList
                                    .map((e) => e.id.toString())
                                    .toList()
                            : adminReportController.selected1099eventId =
                                adminReportController
                                    .get1099ContractorEventDetailList
                                    .map((e) => e.id.toString())
                                    .toList();
                      },
                      heading: title,
                      namesList: contractorList,
                      isContractor: true),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomReportDropdown(
                      selectedValue: isW2Contractor
                          ? adminReportController.selectedW2State.value
                          : adminReportController.selected1099State.value,
                      onChanged: (e) {
                        if (e["id"] == 'all') {
                          isW2Contractor
                              ? adminReportController.selectedW2StateList =
                                  adminReportController
                                      .w2ContractorVenueStateList
                                      .map((e) => e.venueState.toString())
                                      .toList()
                              : adminReportController.selected1099StateList =
                                  adminReportController
                                      .get1099ContractorVenueStateList
                                      .map((e) => e.venueState.toString())
                                      .toList();
                        } else {
                          isW2Contractor
                              ? adminReportController.selectedW2StateList = [
                                  e["name"]!
                                ]
                              : adminReportController.selected1099StateList = [
                                  e["name"]!
                                ];
                        }
                        isW2Contractor
                            ? adminReportController.selectedW2State.value =
                                e["name"]!
                            : adminReportController.selected1099State.value =
                                e["name"]!;
                        isW2Contractor
                            ? adminReportController.selectedW2Event.value =
                                'All'
                            : adminReportController.selected1099Event.value =
                                "All";
                        adminReportController.hitGetEventsForReportsApi(
                            isW2Contractor
                                ? adminReportController.selectedW2ContractorId
                                : adminReportController
                                    .selected1099ContractorId,
                            isW2Contractor
                                ? adminReportController.selectedW2StateList
                                : adminReportController.selected1099StateList,
                            isW2Contractor);
                        isW2Contractor
                            ? adminReportController.selectedW2eventId =
                                adminReportController
                                    .w2ContractorEventDetailList
                                    .map((e) => e.id.toString())
                                    .toList()
                            : adminReportController.selected1099eventId =
                                adminReportController
                                    .get1099ContractorEventDetailList
                                    .map((e) => e.id.toString())
                                    .toList();
                      },
                      namesList: isW2Contractor
                          ? adminReportController.w2ContractorVenueStateList
                              .map((e) => {'id': e.id, 'name': e.venueState})
                              .toList()
                          : adminReportController
                              .get1099ContractorVenueStateList
                              .map((e) => {'id': e.id, 'name': e.venueState})
                              .toList(),
                      heading: "State",
                      isContractor: true),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomReportDropdown(
                      selectedValue: isW2Contractor
                          ? adminReportController.selectedW2Event.value
                          : adminReportController.selected1099Event.value,
                      onChanged: (e) {
                        if (e["id"] == 'all') {
                          isW2Contractor
                              ? adminReportController.selectedW2eventId =
                                  adminReportController
                                      .w2ContractorEventDetailList
                                      .map((e) => e.id.toString())
                                      .toList()
                              : adminReportController.selected1099eventId =
                                  adminReportController
                                      .get1099ContractorEventDetailList
                                      .map((e) => e.id.toString())
                                      .toList();
                        } else {
                          isW2Contractor
                              ? adminReportController.selectedW2eventId = [
                                  e["id"]!
                                ]
                              : adminReportController.selected1099eventId = [
                                  e["id"]!
                                ];
                        }

                        isW2Contractor
                            ? adminReportController.selectedW2Event.value =
                                e["name"]!
                            : adminReportController.selected1099Event.value =
                                e["name"]!;
                      },
                      namesList: isW2Contractor
                          ? adminReportController.w2ContractorEventDetailList
                              .map((e) => {'id': e.id, 'name': e.eventName})
                              .toList()
                          : adminReportController
                              .get1099ContractorEventDetailList
                              .map((e) => {'id': e.id, 'name': e.eventName})
                              .toList(),
                      heading: "Events",
                      isContractor: true),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(context, true, DateTime.now(),
                                DateTime.now(), isW2Contractor);
                          },
                          child: CustomTextField(
                            heading: "Start Date",
                            controller: isW2Contractor
                                ? selectedW2StartDateController
                                : selected1099StartDateController,
                            hintText: "MM/DD/YYYY",
                            suffixIcon: 'assets/images/ic_calender.png',
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: false,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 1.5.h,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(
                                context,
                                false,
                                DateTime(DateTime.now().year,
                                    DateTime.now().month, 1),
                                DateTime.now(),
                                isW2Contractor);
                          },
                          child: CustomTextField(
                            heading: "End Date",
                            controller: isW2Contractor
                                ? selectedW2EndDateController
                                : selected1099EndDateController,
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
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomButton(
                      onTap: () {
                        if (isW2Contractor) {
                          if (adminReportController
                                  .selectedW2ContractorId.isNotEmpty &&
                              selectedW2StartDateController.text.isNotEmpty &&
                              selectedW2EndDateController.text.isNotEmpty) {
                            String startDate = DateFormat('yyyy-MM-dd').format(
                                DateFormat('E MM/dd/yyyy').parse(
                                    selectedW2StartDateController.text.trim()));
                            String endDate = DateFormat('yyyy-MM-dd').format(
                                DateFormat('E MM/dd/yyyy').parse(
                                    selectedW2EndDateController.text.trim()));
                            adminReportController.hitExportExcelSheetReportsApi(
                                isW2Contractor: true,
                                contractorIds: adminReportController
                                    .selectedW2ContractorId,
                                eventIds:
                                    adminReportController.selectedW2eventId,
                                contractorType: "w2",
                                startDate: startDate,
                                endDate: endDate);
                          } else {
                            return CustomWidgets.errorSnackBar(
                                content: "Please select all the field.");
                          }
                        } else {
                          if (adminReportController
                                  .selected1099ContractorId.isNotEmpty &&
                              selected1099StartDateController.text.isNotEmpty &&
                              selected1099EndDateController.text.isNotEmpty) {
                            String startDate = DateFormat('yyyy-MM-dd').format(
                                DateFormat('E MM/dd/yyyy').parse(
                                    selected1099StartDateController.text
                                        .trim()));
                            String endDate = DateFormat('yyyy-MM-dd').format(
                                DateFormat('E MM/dd/yyyy').parse(
                                    selected1099EndDateController.text.trim()));
                            adminReportController.hitExportExcelSheetReportsApi(
                                isW2Contractor: false,
                                contractorIds: adminReportController
                                    .selected1099ContractorId,
                                eventIds:
                                    adminReportController.selected1099eventId,
                                contractorType: "1099",
                                startDate: startDate,
                                endDate: endDate);
                          } else {
                            return CustomWidgets.errorSnackBar(
                                content: "Please select all the field.");
                          }
                        }
                      },
                      color: pinkColor,
                      title: "Get Report")
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();

  Future<void> _selectDateSession(
    BuildContext context,
    bool fromDate,
    DateTime startDate,
    DateTime endDates,
    bool isW2Contractor,
  ) async {
    final DateTime now = DateTime.now();

    final DateTime firstSelectableDate = DateTime(1900);

    final DateTime initialDate = fromDate ? startDate : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstSelectableDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          if (isW2Contractor) {
            selectedW2StartDateController.text =
                CustomWidgets.formattedStringDateYy(
                    selectedDateSession.toIso8601String());
          } else {
            selected1099StartDateController.text =
                CustomWidgets.formattedStringDateYy(
                    selectedDateSession.toIso8601String());
          }
        } else {
          selectedDateSessionEnd = picked;
          if (isW2Contractor) {
            selectedW2EndDateController.text =
                CustomWidgets.formattedStringDateYy(
                    selectedDateSessionEnd.toIso8601String());
          } else {
            selected1099EndDateController.text =
                CustomWidgets.formattedStringDateYy(
                    selectedDateSessionEnd.toIso8601String());
          }
        }
      });
    }
  }

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
  }
}

class CustomReportDropdown extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final ValueChanged<Map<String, String?>> onChanged;
  final bool isContractor;
  final String? contractorId;
  final List<Map<String, dynamic>>? namesList;

  const CustomReportDropdown({
    super.key,
    required this.selectedValue,
    required this.onChanged,
    required this.heading,
    required this.isContractor,
    this.contractorId,
    this.namesList, // Receive names list
  });

  @override
  _CustomReportDropdownState createState() => _CustomReportDropdownState();
}

class _CustomReportDropdownState extends State<CustomReportDropdown> {
  String searchQuery = "";

  List<Map<String, dynamic>> filteredNamesList = [];

  bool isDropdownOpen = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    filteredNamesList = widget.namesList ?? [];
  }

  void _filterSearchResults(String query) {
    setState(() {
      searchQuery = query;
      filteredNamesList = widget.namesList?.where((name) {
            final lowerQuery = query.toLowerCase();

            // Check preferredName first if it exists
            String searchableName = name["preferredName"]?.isNotEmpty == true
                ? name["preferredName"]?.toLowerCase() ?? ""
                : name["name"]?.toLowerCase() ?? "";

            return searchableName.contains(lowerQuery) ||
                (name["email"]?.toLowerCase().contains(lowerQuery) ?? false) ||
                (name["companyName"]?.toLowerCase().contains(lowerQuery) ??
                    false);
          }).toList() ??
          [];
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> displayedList = [
          {"name": "All", "id": "all"}
        ] +
        filteredNamesList.map((name) {
          // Use preferredName if available, otherwise use name
          String displayName = name["preferredName"]?.isNotEmpty == true
              ? name["preferredName"] as String
              : name["name"] as String;

          return {"name": displayName, "id": name["id"] as String};
        }).toList();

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
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? 5 : 0),
        GestureDetector(
          onTap: () {
            setState(() {
              isDropdownOpen = !isDropdownOpen;
              if (isDropdownOpen) {
                filteredNamesList = widget.namesList ?? [];
              }
            });
          },
          child: Container(
            height: 6.h,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 0.8),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isDropdownOpen
                    ? Expanded(
                        child: TextFormField(
                          style: TextStyle(
                            color: whiteColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.sp,
                          ),
                          onChanged: _filterSearchResults,
                          decoration: InputDecoration(
                            counterText: "",
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            hintText: widget.selectedValue ?? "Search name...",
                            hintStyle: TextStyle(
                              color: whiteColor,
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      )
                    : Text(
                        widget.selectedValue ??
                            "Select ${widget.isContractor ? "Contractor" : "Event"}",
                        style: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: ((widget.selectedValue ?? '') == '')
                                ? lightWhiteColor
                                : whiteColor),
                      ),
                const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              ],
            ),
          ),
        ),
        if (isDropdownOpen) ...[
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
                color: blackColor.withAlpha(90),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: whiteColor)),
            constraints: const BoxConstraints(
                minHeight: 80, minWidth: double.infinity, maxHeight: 250),
            child: ListView.builder(
              itemCount: displayedList.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final name = displayedList[index];
                return Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: whiteColor)),
                  child: ListTile(
                    minTileHeight: 0,
                    title: CustomText(
                      text: name["name"] ?? "",
                      textColor: whiteColor,
                      textSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                    onTap: () {
                      if (name["id"] == "all") {
                        widget.onChanged({
                          'id': "all",
                          'name': "All",
                        });
                      } else {
                        widget.onChanged({
                          'id': name["id"],
                          'name': name["name"],
                        });
                      }
                      setState(() {
                        isDropdownOpen = false;
                        searchQuery = "";
                      });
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
