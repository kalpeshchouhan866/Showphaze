import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../storage/get_storage.dart';
import '../../onboarding_contractor/controller/onboarding_controller.dart';
import '../contractors/contractors_controlller.dart';
import '../home/approved_events/helpers/contact_info_popup_helper.dart';
import '../home/approved_events/helpers/sms_consent_helper.dart';
import '../widget/edit_contractor_dialog.dart';

class AdminSearchSowAndPo extends StatefulWidget {
  const AdminSearchSowAndPo({super.key});

  @override
  State<AdminSearchSowAndPo> createState() => _AdminSearchSowAndPoState();
}

class _AdminSearchSowAndPoState extends State<AdminSearchSowAndPo>
    with TickerProviderStateMixin {
  late TabController tabController;
  List<String> tabList = [
    "Find Sow",
    "Find PO/TimeSheet",
  ];

  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  String? selectedSowContractor;
  String? selectedSowContractorId;
  String? selectedSowEventName;
  String? selectedSowEventId;

  String? selectedPoContractor;
  String? selectedPoContractorId;
  String? selectedPoEventName;
  String? selectedPoEventId;

  @override
  void initState() {
    tabController = TabController(length: tabList.length, vsync: this);
    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    clearDropdownValues();
    super.dispose();
  }

  void clearDropdownValues() {
    selectedSowContractor = null;
    selectedSowContractorId = null;
    selectedSowEventName = null;
    selectedSowEventId = null;
    selectedPoContractor = null;
    selectedPoContractorId = null;
    selectedPoEventName = null;
    selectedPoEventId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(height: 2.h),
              Container(
                height: 5.5.h,
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(
                    fontSize: isTab() ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Kanit",
                  ),
                  isScrollable: false,
                  indicator: const BoxDecoration(
                    color: pinkColor,
                  ),
                  labelColor: whiteColor,
                  unselectedLabelColor: whiteColor,
                  controller: tabController,
                  tabs: tabList.map((tab) => Tab(text: tab)).toList(),
                ),
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: tabController,
                  children: [
                    // "Find Sow" Tab
                    buildSowTab(),
                    // "Find PO" Tab
                    buildPoTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSowTab() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 10),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomSowAndPoDropdown(
              isContractor: true,
              selectedValue: selectedSowContractor ?? "Search Contractor",
              heading: "Contractor:",
              onChanged: (selectedMap) {
                setState(() {
                  selectedSowContractor = selectedMap['name'];
                  selectedSowContractorId = selectedMap['id'];
                });
              },
            ),
            SizedBox(height: 3.h),
            CustomSowAndPoDropdown(
              isContractor: false,
              contractorId: selectedSowContractorId,
              keyName: "SOW",
              selectedValue: selectedSowContractor != null
                  ? selectedSowEventName ?? "Select event"
                  : "Select contractor first",
              heading: "Events:",
              onChanged: (selectedMap) {
                setState(() {
                  selectedSowEventName = selectedMap['name'];
                  selectedSowEventId = selectedMap['id'];
                });
              },
            ),
            SizedBox(height: 4.h),
            CustomButton(
              onTap: (selectedSowContractorId != null &&
                      selectedSowEventId != null)
                  ? () {
                      adminSowAndPoController.eventId.value =
                          selectedSowEventId ?? "";
                      hitSowDetailApi();
                    }
                  : () {},
              color: (selectedSowContractorId != null &&
                      selectedSowEventId != null)
                  ? pinkColor
                  : greenColor,
              title: "Generate Sow",
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPoTab() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 10),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomSowAndPoDropdown(
              isContractor: true,
              selectedValue: selectedPoContractor ?? "Search Contractor",
              heading: "Contractor:",
              onChanged: (selectedMap) {
                setState(() {
                  selectedPoContractor = selectedMap['name'];
                  selectedPoContractorId = selectedMap['id'];
                });
              },
            ),
            SizedBox(height: 3.h),
            CustomSowAndPoDropdown(
              isContractor: false,
              contractorId: selectedPoContractorId,
              keyName: "PO",
              selectedValue: selectedPoContractor != null
                  ? selectedPoEventName ?? "Select event"
                  : "Select contractor first",
              heading: "Events:",
              onChanged: (selectedMap) {
                setState(() {
                  selectedPoEventName = selectedMap['name'];
                  selectedPoEventId = selectedMap['id'];
                });
              },
            ),
            SizedBox(height: 4.h),
            CustomButton(
              onTap:
                  (selectedPoContractorId != null && selectedPoEventId != null)
                      ? () {
                          adminSowAndPoController.eventId.value =
                              selectedPoEventId.toString();
                          hitPoDetailApi();
                        }
                      : () {},
              color:
                  (selectedPoContractorId != null && selectedPoEventId != null)
                      ? pinkColor
                      : greenColor,
              title: "Generate PO",
            ),
          ],
        ),
      ),
    );
  }

  hitPoDetailApi() async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForPoV6}?eventId=${selectedPoEventId!}&contractorId=$selectedPoContractorId")
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        adminSowAndPoController.sowDetailModel.value =
            response.data ?? SowDetailModel();
        adminSowAndPoController.positionData.clear();
        for (PositionDataModel positionDatas
            in (adminSowAndPoController.sowDetailModel.value.positionData ??
                [])) {
          adminSowAndPoController.positionData.add(positionDatas);
        }
        await Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
          "isFromFrom": false,
          "assignedContractor": selectedPoContractorId
        });
        clearDropdownValues();
        if (mounted) {
          setState(() {});
        }
      }
    });
  }

  hitSowDetailApi() async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForSowV6}?eventId=${selectedSowEventId!}&contractorId=$selectedSowContractorId")
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        adminSowAndPoController.sowDetailModel.value =
            response.data ?? SowDetailModel();
        adminSowAndPoController.positionDataList.clear();
        for (PositionDataModel positionData
            in (adminSowAndPoController.sowDetailModel.value.positionData ??
                [])) {
          adminSowAndPoController.positionDataList.add(positionData);
        }
        await Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
          "isFromFrom": true,
          "assignedContractor": selectedSowContractorId
        });
        clearDropdownValues();
        if (mounted) {
          setState(() {});
        }
      }
    });
  }
}

class CustomSowAndPoDropdown extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final ValueChanged<Map<String, String?>> onChanged;
  final bool isContractor;
  final String? contractorId;
  final String? keyName;

  const CustomSowAndPoDropdown({
    super.key,
    required this.selectedValue,
    required this.onChanged,
    required this.heading,
    required this.isContractor,
    this.contractorId,
    this.keyName,
  });

  @override
  _CustomSowAndPoDropdownState createState() => _CustomSowAndPoDropdownState();
}

class _CustomSowAndPoDropdownState extends State<CustomSowAndPoDropdown> {
  List<String> contractorNames = [];
  List<String> eventsNames = [];
  String searchQuery = "";
  Timer? _debounce;

  var contractorsSearchList = <Contractor>[].obs;
  var filteredContractorsList =
      <Contractor>[].obs; // New list for filtered contractors
  var resourcesList = <ResourcesModel>[].obs;
  var filteredResourcesList =
      <ResourcesModel>[].obs; // New list for filtered resources

  bool isDropdownOpen = false;
  bool isLoading = false;
  bool hasFetchedContractors = false;
  bool hasFetchedEvents = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _fetchContractors() async {
    if (hasFetchedContractors) {
      setState(() {
        filteredContractorsList.value = List.from(contractorsSearchList);
      });
      return;
    }
    setState(() {
      isLoading = true;
    });
    await hitSearchContractor();
    if (!mounted) return;
    setState(() {
      contractorNames = contractorsSearchList
          .map((c) => '${c.firstName} ${c.lastName}')
          .toList();
      filteredContractorsList.value =
          List.from(contractorsSearchList); // Set filtered list initially
      isLoading = false;
      hasFetchedContractors = true;
    });
  }

  Future<void> _fetchEvents() async {
    if (resourcesList.isNotEmpty) {
      filteredResourcesList.value = List.from(resourcesList);
    }
    setState(() {
      isLoading = true;
    });
    await hitGetResourcesApi(widget.contractorId, widget.keyName);
    if (!mounted) return;
    setState(() {
      eventsNames = resourcesList.map((c) => '${c.eventName}').toList();
      filteredResourcesList.value =
          List.from(resourcesList); // Set filtered list initially
      isLoading = false;
    });
  }

  void _filterSearchResults(String query) {
    setState(() {
      searchQuery = query;
      if (widget.isContractor) {
        if (_debounce?.isActive ?? false) _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 500), () {
          hitSearchContractor(search: query);
        });
      } else {
        filteredResourcesList.value = resourcesList.where((resource) {
          return resource.eventName
                  ?.toLowerCase()
                  .contains(query.toLowerCase()) ??
              false;
        }).toList();
      }
    });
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
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? 5 : 0),
        GestureDetector(
          onTap: () {
            setState(() {
              isDropdownOpen = !isDropdownOpen;
              if (isDropdownOpen) {
                _filterSearchResults("");
                if (widget.isContractor) {
                  _fetchContractors();
                } else {
                  _fetchEvents();
                }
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
                            hintText: widget.selectedValue ??
                                "Search contractor or event...",
                            hintStyle: TextStyle(
                              color: whiteColor,
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      )
                    : Expanded(
                        child: Text(
                          widget.selectedValue ??
                              (widget.isContractor
                                  ? "Select Contractor"
                                  : "Select contractor first"),
                          style: TextStyle(
                              fontSize: isTab() ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: ((widget.selectedValue ?? '') == '')
                                  ? lightWhiteColor
                                  : whiteColor),
                        ),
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
            child: isLoading
                ? const Center(
                    child: CupertinoActivityIndicator(color: whiteColor))
                : ListView.builder(
                    itemCount: widget.isContractor
                        ? (filteredContractorsList.isEmpty
                            ? 1
                            : filteredContractorsList.length)
                        : (filteredResourcesList.isEmpty
                            ? 1
                            : filteredResourcesList.length),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      if (widget.isContractor) {
                        if (filteredContractorsList.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: CustomText(
                                text: "No contractors found",
                                textColor: whiteColor,
                              ),
                            ),
                          );
                        }
                        final contractor = filteredContractorsList[index];
                        return InkWell(
                          onTap: () {
                            widget.onChanged({
                              'id': contractor.id,
                              'name':
                                  '${contractor.firstName} ${contractor.lastName}',
                            });
                            setState(() {
                              isDropdownOpen = false;
                              searchQuery = "";
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: whiteColor)),
                            child: Row(
                              children: [
                                InkWell(
                                  // onTapDown: (TapDownDetails details) {
                                  //   final RenderBox overlay = Overlay.of(context)
                                  //       .context
                                  //       .findRenderObject() as RenderBox;

                                  //   showMenu(
                                  //       color: blackColor,
                                  //       position: RelativeRect.fromRect(
                                  //         details.globalPosition & const Size(20, 20),
                                  //         Offset.zero & overlay.size,
                                  //       ),
                                  //       context: context,
                                  //       items: [
                                  //         PopupMenuItem(
                                  //           // height:
                                  //           //     200, // Increased height to accommodate new layout
                                  //           child: Container(
                                  //             width: 250,
                                  //             padding: const EdgeInsets.all(12),
                                  //             decoration: BoxDecoration(
                                  //               color: blackColor,
                                  //               borderRadius:
                                  //                   BorderRadius.circular(8),
                                  //               border: Border.all(
                                  //                   color: pinkColor, width: 1),
                                  //             ),
                                  //             child: Column(
                                  //               crossAxisAlignment:
                                  //                   CrossAxisAlignment.start,
                                  //               mainAxisSize: MainAxisSize.min,
                                  //               children: [
                                  //                 const CustomText(
                                  //                   text: "Contact Information",
                                  //                   textColor: whiteColor,
                                  //                   textSize: 14,
                                  //                   fontWeight: FontWeight.bold,
                                  //                 ),
                                  //                 Container(
                                  //                   height: 1,
                                  //                   color: whiteColor,
                                  //                   margin:
                                  //                       const EdgeInsets.symmetric(
                                  //                           vertical: 8),
                                  //                 ),
                                  //                 const SizedBox(height: 8),
                                  //                 RichText(
                                  //                   text: TextSpan(
                                  //                     children: [
                                  //                       const TextSpan(
                                  //                         text: "HR Approved : ",
                                  //                         style: TextStyle(
                                  //                           color: pinkColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w500,
                                  //                         ),
                                  //                       ),
                                  //                       TextSpan(
                                  //                         text: contractor
                                  //                                     .isGustoApproved ==
                                  //                                 true
                                  //                             ? "Approved"
                                  //                             : "N/A",
                                  //                         style: TextStyle(
                                  //                           color: whiteColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w300,
                                  //                         ),
                                  //                       ),
                                  //                     ],
                                  //                   ),
                                  //                 ),
                                  //                 const SizedBox(height: 8),
                                  //                 RichText(
                                  //                   text: TextSpan(
                                  //                     children: [
                                  //                       const TextSpan(
                                  //                         text: "Contractor Type : ",
                                  //                         style: TextStyle(
                                  //                           color: pinkColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w500,
                                  //                         ),
                                  //                       ),
                                  //                       TextSpan(
                                  //                         text: contractor
                                  //                                 .contractorType ??
                                  //                             "N/A",
                                  //                         style: const TextStyle(
                                  //                           color: whiteColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w300,
                                  //                         ),
                                  //                       ),
                                  //                     ],
                                  //                   ),
                                  //                 ),
                                  //                 const SizedBox(height: 8),
                                  //                 RichText(
                                  //                   text: TextSpan(
                                  //                     children: [
                                  //                       const TextSpan(
                                  //                         text: "Email : ",
                                  //                         style: TextStyle(
                                  //                           color: pinkColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w500,
                                  //                         ),
                                  //                       ),
                                  //                       TextSpan(
                                  //                         text: CustomWidgets
                                  //                                     .getDisplayEmail(
                                  //                                         contractor
                                  //                                             .email)
                                  //                                 .isEmpty
                                  //                             ? "⚠ Missing Information"
                                  //                             : contractor.email!,
                                  //                         style: TextStyle(
                                  //                           color: CustomWidgets
                                  //                                       .getDisplayEmail(
                                  //                                           contractor
                                  //                                               .email)
                                  //                                   .isEmpty
                                  //                               ? orangeColor
                                  //                               : whiteColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w300,
                                  //                         ),
                                  //                       ),
                                  //                       // TextSpan(
                                  //                       //   text: contractor.email ??
                                  //                       //       "N/A",
                                  //                       //   style: const TextStyle(
                                  //                       //     color: whiteColor,
                                  //                       //     fontSize: 15,
                                  //                       //     fontWeight:
                                  //                       //         FontWeight.w300,
                                  //                       //   ),
                                  //                       // ),
                                  //                     ],
                                  //                   ),
                                  //                 ),
                                  //                 const SizedBox(height: 8),
                                  //                 RichText(
                                  //                   text: TextSpan(
                                  //                     children: [
                                  //                       const TextSpan(
                                  //                         text: "Mobile : ",
                                  //                         style: TextStyle(
                                  //                           color: pinkColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w500,
                                  //                         ),
                                  //                       ),
                                  //                       TextSpan(
                                  //                         text: contractor.mobile ==
                                  //                                     null ||
                                  //                                 contractor
                                  //                                     .mobile!.isEmpty
                                  //                             ? "⚠ Missing Information"
                                  //                             : CustomWidgets
                                  //                                 .formatMobileNumber(
                                  //                                     contractor
                                  //                                         .mobile!),
                                  //                         style: TextStyle(
                                  //                           color:
                                  //                               contractor.mobile ==
                                  //                                           null ||
                                  //                                       contractor
                                  //                                           .mobile!
                                  //                                           .isEmpty
                                  //                                   ? orangeColor
                                  //                                   : whiteColor,
                                  //                           fontSize: 15,
                                  //                           fontWeight:
                                  //                               FontWeight.w300,
                                  //                         ),
                                  //                       ),
                                  //                       // TextSpan(
                                  //                       //   text: contractor.mobile !=
                                  //                       //           null
                                  //                       //       ? CustomWidgets
                                  //                       //           .formatMobileNumber(
                                  //                       //               contractor
                                  //                       //                   .mobile!)
                                  //                       //       : "N/A",
                                  //                       //   style: const TextStyle(
                                  //                       //     color: whiteColor,
                                  //                       //     fontSize: 15,
                                  //                       //     fontWeight:
                                  //                       //         FontWeight.w300,
                                  //                       //   ),
                                  //                       // ),
                                  //                     ],
                                  //                   ),
                                  //                 ),
                                  //                 if (contractor
                                  //                         .isContractorRestricted ==
                                  //                     true)
                                  //                   const SizedBox(height: 8),
                                  //                 if (contractor
                                  //                         .isContractorRestricted ==
                                  //                     true)
                                  //                   RichText(
                                  //                     text: TextSpan(
                                  //                       children: [
                                  //                         const TextSpan(
                                  //                           text:
                                  //                               "Restricted Remark : ",
                                  //                           style: TextStyle(
                                  //                             color: pinkColor,
                                  //                             fontSize: 15,
                                  //                             fontWeight:
                                  //                                 FontWeight.w500,
                                  //                           ),
                                  //                         ),
                                  //                         TextSpan(
                                  //                           text: contractor
                                  //                                   .restrictedRemark ??
                                  //                               "N/A",
                                  //                           style: const TextStyle(
                                  //                             color: whiteColor,
                                  //                             fontSize: 15,
                                  //                             fontWeight:
                                  //                                 FontWeight.w300,
                                  //                           ),
                                  //                         ),
                                  //                       ],
                                  //                     ),
                                  //                   ),
                                  //                 if (contractor
                                  //                         .isContractorFlagged ==
                                  //                     true)
                                  //                   const SizedBox(height: 8),
                                  //                 if (contractor
                                  //                         .isContractorFlagged ==
                                  //                     true)
                                  //                   RichText(
                                  //                     text: TextSpan(
                                  //                       children: [
                                  //                         const TextSpan(
                                  //                           text: "Flagged Remark : ",
                                  //                           style: TextStyle(
                                  //                             color: pinkColor,
                                  //                             fontSize: 15,
                                  //                             fontWeight:
                                  //                                 FontWeight.w500,
                                  //                           ),
                                  //                         ),
                                  //                         TextSpan(
                                  //                           text: contractor
                                  //                                   .flaggedRemark ??
                                  //                               "N/A",
                                  //                           style: const TextStyle(
                                  //                             color: whiteColor,
                                  //                             fontSize: 15,
                                  //                             fontWeight:
                                  //                                 FontWeight.w300,
                                  //                           ),
                                  //                         ),
                                  //                       ],
                                  //                     ),
                                  //                   ),
                                  //               ],
                                  //             ),
                                  //           ),
                                  //         ),
                                  //       ]);
                                  // },
                                  onTapDown: (TapDownDetails details) {
                                    Color? messageIconColor =
                                        Get.find<Storage>()
                                                    .restoreUserData()
                                                    .userRole !=
                                                "FreelanceEC"
                                            ? SmsConsentHelper
                                                .getMessageIconColor(contractor)
                                            : null;
                                    ContactInfoPopup.show(
                                      context: context,
                                      details: details,
                                      firstName: contractor.firstName,
                                      lastName: contractor.lastName,
                                      preferredName: contractor.preferredname ??
                                          contractor.preferredName,
                                      email: contractor.email,
                                      mobile: contractor.mobile,
                                      contractorType: contractor.contractorType,
                                      isApproved: contractor.isApproved,
                                      isADPCompleted: contractor.isADPCompleted,
                                      isActive: contractor.isActive,
                                      isGustoApproved:
                                          contractor.isGustoApproved,
                                      isContractorFlagged:
                                          contractor.isContractorFlagged,
                                      isContractorRestricted:
                                          contractor.isContractorRestricted,
                                      flaggedRemark: contractor.flaggedRemark,
                                      restrictedRemark:
                                          contractor.restrictedRemark,
                                      contractorId: contractor.id,
                                      contractorShowId: contractor.profileId,
                                      workBookId: contractor.workBookId,
                                      showContractorShowId: true,
                                      headerActions: [
                                        if (Get.find<Storage>()
                                                .restoreUserData()
                                                .userRole !=
                                            "FreelanceEC")
                                          InkWell(
                                            onTap: () async {
                                              Navigator.of(context).pop();
                                              final submittedContractorsController =
                                                  Get.put(SubmitContractors());
                                              final onboardingController =
                                                  Get.put(
                                                      OnboardingController());
                                              await submittedContractorsController
                                                  .hitGetContractorsById(
                                                      Id: contractor.id);
                                              EditContractorDialog.show(
                                                context: context,
                                                userModel:
                                                    submittedContractorsController
                                                        .getAllContractorsModel
                                                        .value,
                                                submittedContractorsController:
                                                    submittedContractorsController,
                                                onboardingController:
                                                    onboardingController,
                                                onUpdateSuccess: () async {
                                                  submittedContractorsController
                                                      .hitGetAllContractorsApi();
                                                  _fetchContractors();
                                                },
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              child: const Icon(Icons.edit,
                                                  color: pinkColor, size: 20),
                                            ),
                                          ),
                                        if (messageIconColor != null)
                                          InkWell(
                                            onTap: () {
                                              Navigator.of(context).pop();
                                              if (CustomWidgets.getDisplayEmail(
                                                      contractor.email)
                                                  .isEmpty) {
                                                SmsConsentHelper
                                                    .showEmailNotDialog(
                                                        context);
                                              } else {
                                                SmsConsentHelper
                                                    .handleMessageIconTap(
                                                  context,
                                                  contractor,
                                                  messageIconColor,
                                                );
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              child: Icon(Icons.message,
                                                  color: messageIconColor,
                                                  size: 20),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                  child: CustomText(
                                    text:
                                        "${(contractor.preferredName?.isEmpty ?? true) ? '${contractor.firstName ?? ""} ${contractor.lastName ?? ""}' : contractor.preferredName}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w300,
                                    underline: true,
                                  ),
                                ),
                              ],
                            ),
                            // child: ListTile(
                            //   minTileHeight: 0,
                            //   title: InkWell(
                            //     onTapDown: (TapDownDetails details) {
                            //       final RenderBox overlay = Overlay.of(context)
                            //           .context
                            //           .findRenderObject() as RenderBox;

                            //       showMenu(
                            //           color: blackColor,
                            //           position: RelativeRect.fromRect(
                            //             details.globalPosition & const Size(20, 20),
                            //             Offset.zero & overlay.size,
                            //           ),
                            //           context: context,
                            //           items: [
                            //             PopupMenuItem(
                            //               // height:
                            //               //     200, // Increased height to accommodate new layout
                            //               child: Container(
                            //                 width: 250,
                            //                 padding: const EdgeInsets.all(12),
                            //                 decoration: BoxDecoration(
                            //                   color: blackColor,
                            //                   borderRadius: BorderRadius.circular(8),
                            //                   border: Border.all(
                            //                       color: pinkColor, width: 1),
                            //                 ),
                            //                 child: Column(
                            //                   crossAxisAlignment:
                            //                       CrossAxisAlignment.start,
                            //                   mainAxisSize: MainAxisSize.min,
                            //                   children: [
                            //                     const CustomText(
                            //                       text: "Contact Information",
                            //                       textColor: whiteColor,
                            //                       textSize: 14,
                            //                       fontWeight: FontWeight.bold,
                            //                     ),
                            //                     Container(
                            //                       height: 1,
                            //                       color: whiteColor,
                            //                       margin: const EdgeInsets.symmetric(
                            //                           vertical: 8),
                            //                     ),
                            //                     const SizedBox(height: 8),
                            //                     RichText(
                            //                       text: TextSpan(
                            //                         children: [
                            //                           const TextSpan(
                            //                             text: "Email : ",
                            //                             style: TextStyle(
                            //                               color: pinkColor,
                            //                               fontSize: 15,
                            //                               fontWeight: FontWeight.w500,
                            //                             ),
                            //                           ),
                            //                           TextSpan(
                            //                             text: contractor.email ?? "N/A",
                            //                             style: const TextStyle(
                            //                               color: whiteColor,
                            //                               fontSize: 15,
                            //                               fontWeight: FontWeight.w300,
                            //                             ),
                            //                           ),
                            //                         ],
                            //                       ),
                            //                     ),
                            //                     const SizedBox(height: 8),
                            //                     RichText(
                            //                       text: TextSpan(
                            //                         children: [
                            //                           const TextSpan(
                            //                             text: "Mobile : ",
                            //                             style: TextStyle(
                            //                               color: pinkColor,
                            //                               fontSize: 15,
                            //                               fontWeight: FontWeight.w500,
                            //                             ),
                            //                           ),
                            //                           TextSpan(
                            //                             text: contractor.mobile != null
                            //                                 ? CustomWidgets
                            //                                     .formatMobileNumber(
                            //                                         contractor.mobile!)
                            //                                 : "N/A",
                            //                             style: const TextStyle(
                            //                               color: whiteColor,
                            //                               fontSize: 15,
                            //                               fontWeight: FontWeight.w300,
                            //                             ),
                            //                           ),
                            //                         ],
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //             ),
                            //           ]);
                            //     },

                            //     child: CustomText(
                            //       text:
                            //           "${(contractor.preferredName?.isEmpty ?? true) ? '${contractor.firstName ?? ""} ${contractor.lastName ?? ""}' : contractor.preferredName}",
                            //       textColor: whiteColor,
                            //       textSize: 12,
                            //       fontWeight: FontWeight.w300,
                            //       underline: true,
                            //     ),
                            //   ),
                            //   onTap: () {
                            //     widget.onChanged({
                            //       'id': contractor.id,
                            //       'name':
                            //           '${contractor.firstName} ${contractor.lastName}',
                            //     });
                            //     setState(() {
                            //       isDropdownOpen = false;
                            //       searchQuery = "";
                            //     });
                            //   },
                            // ),
                          ),
                        );
                      } else {
                        if (filteredResourcesList.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: CustomText(
                                text: "No events found",
                                textColor: whiteColor,
                              ),
                            ),
                          );
                        }
                        final event = filteredResourcesList[index];
                        return Container(
                          margin: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: whiteColor)),
                          child: ListTile(
                            minTileHeight: 0,
                            title: CustomText(
                              text:
                                  "${event.eventName} (${CustomWidgets.formattedStringDate(event.eventStart)} - ${CustomWidgets.formattedStringDate(event.eventEnd)})",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w300,
                            ),
                            onTap: () {
                              widget.onChanged({
                                'id': event.eventId,
                                'name': event.eventName,
                              });
                              setState(() {
                                isDropdownOpen = false;
                                searchQuery = "";
                              });
                            },
                          ),
                        );
                      }
                    },
                  ),
          ),
        ],
      ],
    );
  }

  Future<void> hitSearchContractor({String search = ""}) async {
    // if (search.isEmpty) {
    //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //     CustomWidgets.showLoader();
    //   });
    // } else {
    setState(() {
      isLoading = true;
    });
    // }
    String url = ApiUrls.getAllContractors;
    final userRole = Get.find<Storage>().restoreUserData();
    if (userRole.userRole == "coordinator") {
      url = ApiUrls.getAllContractorsOfAssignedCoordinator;
    }

    url += "?page=1&limit=10";
    if (search.isNotEmpty) {
      url += "&search=$search";
    }

    await DioClient().get(url).then((value) async {
      // if (search.isEmpty) {
      //   CustomWidgets.hideLoader();
      // } else {
      setState(() {
        isLoading = false;
      });
      // }
      if (value != null) {
        if (value.data is List) {
          contractorsSearchList.value =
              (value.data as List).map((e) => Contractor.fromJson(e)).toList();
          filteredContractorsList.value = List.from(contractorsSearchList);
        } else if (value.data is Map<String, dynamic>) {
          var response = ListResponse<Contractor>.fromJson(
            value.data,
            (json) => Contractor.fromJson(json),
          );
          if (response.success ?? false) {
            contractorsSearchList.value = response.data ?? [];
            filteredContractorsList.value = List.from(contractorsSearchList);
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      }
    });
  }

  hitGetResourcesApi(String? id, String? keyName) async {
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //   CustomWidgets.showLoader();
    // });

    String url = "${ApiUrls.getContractorEventV3}/$id";
    if (keyName != null && keyName.isNotEmpty) {
      url = "${ApiUrls.getContractorEventV3}?keyName=$keyName&contractorId=$id";
    }

    print("url $url");

    await DioClient().get(url).then((value) {
      // CustomWidgets.hideLoader();

      if (value != null) {
        if (value.data is List) {
          resourcesList.value = (value.data as List)
              .map((e) => ResourcesModel.fromJson(e))
              .toList();
        } else if (value.data is Map<String, dynamic>) {
          var response = ListResponse<ResourcesModel>.fromJson(
              value.data, (json) => ResourcesModel.fromJson(json));
          resourcesList.value = response.data ?? [];
        }
      }
    });
  }
}
