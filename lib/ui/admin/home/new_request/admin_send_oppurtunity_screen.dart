import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/admin_text_templates_model.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/scheduled_Conflict_Contractors.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_dialog.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_configuration_controller.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/ui/admin/widget/add_new_user_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../storage/get_storage.dart';
import '../../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../widget/edit_contractor_dialog.dart';
import '../approved_events/controller/admin_approved_event_and_positions_controller.dart';
import '../approved_events/helpers/contact_info_popup_helper.dart';
import '../approved_events/helpers/sms_consent_helper.dart';

class AdminSendOppurtunityScreen extends StatefulWidget {
  const AdminSendOppurtunityScreen({super.key});

  @override
  State<AdminSendOppurtunityScreen> createState() =>
      _AdminSendOppurtunityScreenState();
}

class _AdminSendOppurtunityScreenState
    extends State<AdminSendOppurtunityScreen> {
  // final submittedEventsController = Get.put(SubmittedEventsController());
  final messageTemplateController = Get.put(AdminConfigurationController());
  final submitContractorsController = Get.put(SubmitContractors());
  final sendOpportunityController = Get.put(SendOpportunityController());
  TextEditingController searchController = TextEditingController();
  final airportFilterController = Get.put(AirportFilterController());

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();

  var isLoading = false.obs;
  List<String> selectedFilters = [];
  String? searchQuery;
  Timer? searchTimer;

  // Mapping between the display names and filter values
  Map<String, String> filterMapping = {
    'Name': 'name',
    'Roles': 'rolesWorked',
    'Location': 'city',
    'Certifications': 'certifications',
  };
  Map<String, dynamic> arguments = Get.arguments;
  String? id;
  String? sessionId;
  String? eventId;
  bool? isMultipleOpportunity = false;
  String? eventName;
  String? sessionName;
  String? eventTimeZone;

  final FocusNode adminMessageFocusNode = FocusNode();
  List<AdminTextTemplatesModel> filteredTemplates = [];
  final buildYourEventController = Get.put(BuildYourEventController());

  @override
  void initState() {
    super.initState();
    sendOpportunityController.adminMessageController.value
        .addListener(_filterTemplates);

    selectedFilters = ['name', 'rolesWorked', 'city', 'certifications'];

    if (arguments['isMultipleOpportunity'] != null) {
      isMultipleOpportunity = arguments['isMultipleOpportunity'] as bool?;
    }
    if (arguments['eventName'] != null) {
      eventName = arguments['eventName'];
      eventTimeZone = arguments['eventTimeZone'];
      sessionName = arguments['sessionName'];
    }
    // sendOpportunityController.positionIdList.value = buildYourEventController.positionsSelection;
    // arguments['positionIdList'] as List<PositionsDetails>? ??[PositionsDetails()];
    if (isMultipleOpportunity != true) {
      id = arguments['positionId'] as String?;
    }
    sessionId = arguments['sessionId'] as String?;
    eventId = arguments['eventId'] as String?;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      submitContractorsController.hitGetAllContractorsApi();
      messageTemplateController.hitGetAllMessageTemplateApi(
          isFromSendOpp: true);
      if (isMultipleOpportunity != true) {
        sendOpportunityController.hitGetSessionPositions(
          sessionId ?? '',
        );
      }
      fetchAllContractors();
      airportFilterController.hitGetAllAirportsApi();
      sendOpportunityController.selectedContractorsList.clear();
      airportFilterController.airportRadius.value = 50;
      airportFilterController.preferredSelectedAirport.clear();
      airportFilterController.otherSelectedAirport.clear();
      airportFilterController.isSameAirport.value = false;
    });

    // Fetch all contractors once.
    searchController.addListener(_onSearchChanged);
    adminMessageFocusNode.addListener(() {
      setState(() {}); // Rebuild widget to show/hide the message container
    });
  }

  void _filterTemplates() {
    if (!mounted) return;
    final query = sendOpportunityController.adminMessageController.value.text
        .toLowerCase();
    setState(() {
      filteredTemplates = messageTemplateController
          .getAllMessageTemplatesListForOpp
          .where((template) =>
              (template.message ?? "").toLowerCase().contains(query))
          .toList();
    });
  }

  // Function to fetch all contractor data.
  Future<void> fetchAllContractors() async {
    try {
      // Replace with your API call.
      await hitSearchContractor();
    } catch (e) {
      // Handle error appropriately.
      // log("Error fetching contractors: $e");
    }
  }

  void _onSearchChanged() {
    String query = searchController.text.trim().toLowerCase();

    searchTimer?.cancel();

    searchTimer = Timer(const Duration(milliseconds: 1000), () async {
      if (query.isEmpty) {
        sendOpportunityController.contractorsSearchList.clear();
        setState(() {});
        return;
      }

      String filters = selectedFilters.join(',');

      // Call your API method
      await hitSearchContractor(search: query, filter: filters);

      // Local filtering logic (if needed, but could be replaced by the server response directly)
      // List<Contractor> filteredList =
      //     sendOpportunityController.allcontractors.where((contractor) {
      //   final fullName =
      //       '${contractor.firstName ?? ''} ${contractor.lastName ?? ''}'
      //           .toLowerCase();
      //   final roles = contractor.rolesWorked?.toLowerCase() ?? '';
      //   final city = contractor.city?.toLowerCase() ?? '';

      //   bool matches = false;
      //   if (selectedFilters.isEmpty) {
      //     matches = fullName.contains(query) ||
      //         roles.contains(query) ||
      //         city.contains(query);
      //   } else {
      //     matches = selectedFilters.any((filter) {
      //       switch (filter) {
      //         case 'name':
      //           return fullName.contains(query);
      //         case 'rolesWorked':
      //           return roles.contains(query);
      //         case 'city':
      //           return city.contains(query);

      //         default:
      //           return false;
      //       }
      //     });
      //   }
      //   return matches;
      // }).toList();

      sendOpportunityController.contractorsSearchList
          .assignAll(sendOpportunityController.allcontractors);
      setState(() {});
    });
  }

  // void _onSearchChanged() {
  //   String query = searchController.text.trim(); // Trim spaces from input
  //   searchTimer?.cancel();

  //   if (query.isNotEmpty) {
  //     // Start a new debounce timer if input is valid
  //     searchTimer = Timer(const Duration(milliseconds: 1000), () {
  //       String filters = selectedFilters.join(',');
  //       hitSearchContractor(search: query, filter: filters);
  //     });
  //   } else {
  //     // Clear search results if the input is empty or invalid
  //     sendOpportunityController.contractorsSearchList.clear();
  //   }
  // }
  @override
  void dispose() {
    searchController.dispose();
    searchTimer?.cancel();
    adminMessageFocusNode.dispose();
    sendOpportunityController.contractorsSearchList.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: CustomBackgroundContainer(
          child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Obx(() {
                    PositionsDetails? positon = sendOpportunityController
                        .newRequestPositionDetailsList
                        .where((element) => element.sId == id)
                        .firstOrNull;

                    return Column(
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: CustomText(
                                text: 'Send Opportunity',
                                textColor: whiteColor,
                                textSize: 20,
                              ),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(5)),
                              child: Column(
                                children: [
                                  // Event Name (Session Name)

                                  CustomText(
                                    text: "$eventName",
                                    textColor: whiteColor,
                                  ),
                                  CustomText(
                                    text: "($sessionName)",
                                    fontWeight: FontWeight.w300,
                                    textColor: greenColor,
                                  ),

                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  // Position Name
                                  CustomText(
                                      textAlign: TextAlign.center,
                                      text: isMultipleOpportunity!
                                          ? "Position's"
                                          : positon?.positionName ?? "",
                                      textSize: 16,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.bold),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  if (!isMultipleOpportunity!)
                                    positon?.timeIn == 'TBD' ||
                                            positon?.timeOut == 'TBD'
                                        ? CustomText(
                                            text:
                                                "${CustomWidgets.formattedStringDates(positon?.startDate ?? "")} TBD (${positon?.numberOfHours ?? ""} Hours)",
                                            textColor: whiteColor,
                                            textSize: 12,
                                          )
                                        : CustomText(
                                            text:
                                                "${CustomWidgets.formattedStringDates(positon?.startDate ?? "")} ${CustomWidgets.utcToTimezone(positon?.timeIn ?? "", eventTimeZone ?? "")} - ${CustomWidgets.utcToTimezone(positon?.timeOut ?? "", eventTimeZone ?? "")}",
                                            textColor: whiteColor,
                                            textSize: 12,
                                          )
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: searchController,
                                    hintText: "Search and Add Contractors",
                                    maxLines: 1,
                                    borderColor: pinkColor,
                                    prefixIcon: "assets/images/ic_search.png",
                                    surfixIconColor: pinkColor,
                                    // onSumbit: (value) {
                                    //   String searchQuery =
                                    //       searchController.text.trim();
                                    //   if (searchQuery.isEmpty) {
                                    //     sendOpportunityController.contractorsSearchList.clear();
                                    //     setState(() {});
                                    //   } else {
                                    //     String filters =
                                    //         selectedFilters.join(',');
                                    //     hitSearchContractor(
                                    //             search: searchQuery,
                                    //             filter: filters)
                                    //         .then((value) {
                                    //       setState(() {});
                                    //     });
                                    //   }
                                    //   return null;
                                    // },
                                    suffixIcon: "assets/images/ic_minus.png",
                                    onTapSurfix: () {
                                      sendOpportunityController
                                          .contractorsSearchList
                                          .clear();
                                      searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTapDown: (tapDownDetails) {
                                    _showFilterOptions(
                                        tapDownDetails.globalPosition);
                                  },
                                  child: Container(
                                    height:
                                        48, // Fixed height in logical pixels
                                    width: 48,
                                    // margin: const EdgeInsets.only(bottom: 5),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF),
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.filter_list,
                                        color: whiteColor,
                                        size: isTab() ? 3.4.h : 25,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTap: () {
                                    showNewUserAddDialog(
                                        title: "Invite Contractor User",
                                        btnName: 'Invite User',
                                        isShowThirdPartyCont: false,
                                        onTap: (payload) async {
                                          debugPrint(
                                              "position list ${sendOpportunityController.positionIdList}");
                                          return await sendOpportunityController
                                              .hitInviteContractorAPi(payload,
                                                  eventId: eventId,
                                                  positionId: id,
                                                  isMultipleOpportunity:
                                                      isMultipleOpportunity,
                                                  sessionId: sessionId);
                                        });
                                  },
                                  child: Container(
                                    height:
                                        48, // Fixed height in logical pixels
                                    width: 48,
                                    // margin: const EdgeInsets.only(bottom: 5),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFF00FF),
                                            Color(0xFF8F00FF),
                                          ],
                                          begin: FractionalOffset(0.0, 0.0),
                                          end: FractionalOffset(1.0, 0.0),
                                          stops: [0.0, 1.0],
                                          tileMode: TileMode.clamp),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.contact_mail,
                                        color: whiteColor,
                                        size: isTab() ? 3.4.h : 25,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            // Display the selected filters using the filterMapping
                            if (selectedFilters.isNotEmpty)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: CustomText(
                                        text:
                                            "Selected Filters: ${selectedFilters.map((filter) => filterMapping.keys.firstWhere((key) => filterMapping[key] == filter)).join(', ')}",
                                        textSize: 10,
                                        textColor: whiteColor,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: whiteColor,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          selectedFilters.clear();
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () => showAirportFilterDialog(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: pinkColor,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.airplanemode_active,
                                            color: whiteColor, size: 3.h),
                                        SizedBox(
                                            height: 3.h,
                                            child: const VerticalDivider()),
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              color: whiteColor,
                                            ),
                                            child: CustomText(
                                              text:
                                                  "${airportFilterController.airportRadius.value} km",
                                              textSize: 10,
                                              textColor: pinkColor,
                                            ))
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: <dynamic>{
                                      ...airportFilterController
                                          .preferredSelectedAirport,
                                      ...airportFilterController
                                          .otherSelectedAirport
                                    }
                                        .map(
                                          (e) => Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                                color: pinkColor,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                    color: whiteColor)),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                CustomText(
                                                    text: e.airportCode ?? "",
                                                    textColor: whiteColor,
                                                    textSize: 9),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                                if (airportFilterController
                                        .preferredSelectedAirport.isNotEmpty ||
                                    airportFilterController
                                        .otherSelectedAirport.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: whiteColor,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        airportFilterController
                                            .preferredSelectedAirport
                                            .clear();
                                        airportFilterController
                                            .otherSelectedAirport
                                            .clear();
                                        airportFilterController
                                            .airportRadius.value = 50;
                                        airportFilterController
                                            .isSameAirport.value = false;
                                      },
                                    ),
                                  ),
                              ],
                            ),

                            SizedBox(
                              height: 2.h,
                            ),
                          ],
                        ),
                        sendOpportunityController.contractorsSearchList.isEmpty
                            ? Obx(() => ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: sendOpportunityController
                                      .selectedContractorsList.length,
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return customSendOpportunityCard(
                                        sendOpportunityController
                                            .selectedContractorsList[index]);
                                  },
                                ))
                            : Obx(() => Container(
                                  height: 40.h,
                                  margin: const EdgeInsets.only(bottom: 14),
                                  child: ListView.builder(
                                    // physics: const NeverScrollableScrollPhysics(),
                                    itemCount: sendOpportunityController
                                        .contractorsSearchList.length,
                                    shrinkWrap: true,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return customSendOpportunitySearchCard(
                                          sendOpportunityController
                                              .contractorsSearchList[index],
                                          positon,
                                          eventTimeZone!);
                                    },
                                  ),
                                )),
                        // Send Opportunity Button
                        Column(
                          children: [
                            CustomTextField(
                              controller: sendOpportunityController
                                  .adminMessageController.value,
                              hintText: "Message for admin (option)",
                              maxLines: 3,
                              focusNode: adminMessageFocusNode,
                            ),
                            if (adminMessageFocusNode.hasFocus &&
                                filteredTemplates.isNotEmpty)
                              Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(maxHeight: 25.h),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: pinkColor)),
                                  padding: const EdgeInsets.all(8),
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: filteredTemplates.length,
                                      itemBuilder: (context, index) {
                                        final data = filteredTemplates[index];
                                        return InkWell(
                                          onTap: () {
                                            sendOpportunityController
                                                .adminMessageController
                                                .value
                                                .text = data.message ?? "";
                                            adminMessageFocusNode.unfocus();
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.only(
                                                bottom: 10),
                                            decoration: BoxDecoration(
                                                color: index.isEven
                                                    ? whiteColor.withAlpha(30)
                                                    : Colors.transparent,
                                                border: Border.all(
                                                    color: whiteColor
                                                        .withAlpha(30),
                                                    width: 1.5),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: ListTile(
                                              minTileHeight: 0,
                                              title: CustomText(
                                                text: data.message ?? "",
                                                textColor: whiteColor,
                                                textSize: 11,
                                              ),
                                            ),
                                          ),
                                        );
                                      }))
                          ],
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        SafeArea(
                          child: CustomButton(
                            title: "Send Opportunities",
                            onTap: () {
                              debugPrint(
                                  "position list ${sendOpportunityController.positionIdList}");
                              if (sendOpportunityController
                                  .selectedContractorsList.isNotEmpty) {
                                if (isMultipleOpportunity!) {
                                  List<Map<String, dynamic>> opportunities =
                                      sendOpportunityController
                                          .selectedContractorsList
                                          .map((contractor) {
                                    return {
                                      "contractorId": contractor.id,
                                      "response": {
                                        "pending": true,
                                        "applied": false,
                                        "declined": false
                                      }
                                    };
                                  }).toList();

                                  // Create the payload for multiple positions
                                  List<Map<String, dynamic>> positions =
                                      sendOpportunityController.positionIdList
                                          .map((positionId) {
                                    return {
                                      "positionId": positionId.sId,
                                      "opportunities": opportunities,
                                      "sessionId": sessionId,
                                      if (sendOpportunityController
                                          .adminMessageController
                                          .value
                                          .text
                                          .isNotEmpty)
                                        "adminMessage":
                                            sendOpportunityController
                                                .adminMessageController
                                                .value
                                                .text,
                                    };
                                  }).toList();
                                  // log(positions);
                                  // Send the payload to the API
                                  sendOpportunityController
                                      .hitSendOpportunityToMulPosition(
                                          eventId: eventId ?? "",
                                          sessionId: sessionId ?? "",
                                          opportunityData:
                                              positions // Send the list of positions and opportunities
                                          )
                                      .then((value) {
                                    buildYourEventController.positionsSelection
                                        .clear();
                                    sendOpportunityController.positionIdList
                                        .clear();
                                    buildYourEventController
                                        .isAllPositionEnable(false);
                                  });
                                  sendOpportunityController
                                      .adminMessageController.value
                                      .clear();
                                } else {
                                  List<Map<String, dynamic>> opportunities =
                                      sendOpportunityController
                                          .selectedContractorsList
                                          .map((contractor) {
                                    return {
                                      "contractorId": contractor.id,
                                      "response": {
                                        "pending": true,
                                        "applied": false,
                                        "declined": false
                                      }
                                    };
                                  }).toList();

                                  Map<String, dynamic> payload = {
                                    "sessionId": sessionId,
                                    "positionId": id,
                                    "opportunities": opportunities,
                                    if (sendOpportunityController
                                        .adminMessageController
                                        .value
                                        .text
                                        .isNotEmpty)
                                      "adminMessage": sendOpportunityController
                                          .adminMessageController.value.text,
                                  };
                                  sendOpportunityController
                                      .hitSendOpportunityToMulPosition(
                                          eventId: eventId ?? "",
                                          sessionId: sessionId ?? "",
                                          opportunityData: [
                                        payload
                                      ]).then((value) {
                                    buildYourEventController.positionsSelection
                                        .clear();
                                    sendOpportunityController.positionIdList
                                        .clear();
                                    buildYourEventController
                                        .isAllPositionEnable(false);
                                  });
                                }
                              }
                            },
                            color: nameColor,
                            textColor: whiteColor,
                            textSize: 12,
                            width: double.infinity,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              )),
        ),
      ),
    );
  }

  void _showFilterOptions(dynamic offset) {
    showMenu(
      context: context,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          child: ListTile(
            horizontalTitleGap: 0,
            minTileHeight: 0,
            title: const CustomText(
              text: "Search by: Name",
              textSize: 10,
            ),
            leading: Checkbox(
              value: selectedFilters.contains('name'),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedFilters.add('name');
                  } else {
                    selectedFilters.remove('name');
                  }
                });
                Navigator.pop(context);
                _showFilterOptions(offset);
              },
            ),
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            horizontalTitleGap: 0,
            minTileHeight: 0,
            title: const CustomText(
              text: "Search by: Roles",
              textSize: 10,
            ),
            leading: Checkbox(
              value: selectedFilters.contains('rolesWorked'),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedFilters.add('rolesWorked');
                  } else {
                    selectedFilters.remove('rolesWorked');
                  }
                });
                Navigator.pop(context);
                _showFilterOptions(offset);
              },
            ),
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            horizontalTitleGap: 0,
            minTileHeight: 0,
            title: const CustomText(
              text: "Search by: Location",
              textSize: 10,
            ),
            leading: Checkbox(
              value: selectedFilters.contains('city'),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedFilters.add('city');
                  } else {
                    selectedFilters.remove('city');
                  }
                });
                Navigator.pop(context);
                _showFilterOptions(offset);
              },
            ),
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            horizontalTitleGap: 0,
            minTileHeight: 0,
            title: const CustomText(
              text: "Search by: Certifications",
              textSize: 10,
            ),
            leading: Checkbox(
              value: selectedFilters.contains('certifications'),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedFilters.add('certifications');
                  } else {
                    selectedFilters.remove('certifications');
                  }
                });
                Navigator.pop(context);
                _showFilterOptions(offset);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget customSendOpportunityCard(Contractor contractor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          border: Border.all(color: whiteColor, width: 0.5),
          borderRadius: BorderRadius.circular(5)),
      child: ListTile(
        title: Row(
          children: [
            InkWell(
              // onTapDown: (TapDownDetails details) {
              //   final RenderBox overlay =
              //       Overlay.of(context).context.findRenderObject() as RenderBox;
              //   String? companyName;

              //   companyName = contractor.companyName;

              //   showMenu(
              //       color: blackColor,
              //       position: RelativeRect.fromRect(
              //         details.globalPosition &
              //             const Size(40, 40), // position of the tap
              //         Offset.zero & overlay.size, // area of the screen
              //       ),
              //       context: context,
              //       items: [
              //         PopupMenuItem(
              //           child: Container(
              //             width: 250,
              //             padding: const EdgeInsets.all(12),
              //             decoration: BoxDecoration(
              //               color: blackColor,
              //               borderRadius: BorderRadius.circular(8),
              //               border: Border.all(color: pinkColor, width: 1),
              //             ),
              //             child: Column(
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               mainAxisSize: MainAxisSize.min,
              //               children: [
              //                 const CustomText(
              //                   text: "Contact Info",
              //                   textColor: whiteColor,
              //                   textSize: 14,
              //                   fontWeight: FontWeight.bold,
              //                 ),
              //                 Container(
              //                   height: 1,
              //                   color: whiteColor,
              //                   margin: const EdgeInsets.symmetric(vertical: 8),
              //                 ),
              //                 const SizedBox(height: 8),
              //                 RichText(
              //                   text: TextSpan(
              //                     children: [
              //                       const TextSpan(
              //                         text: "Name : ",
              //                         style: TextStyle(
              //                           color: pinkColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       TextSpan(
              //                         text: (contractor.firstName != null &&
              //                                 contractor.lastName != null)
              //                             ? "${contractor.firstName}${contractor.middleName != null ? ' ${contractor.middleName}' : ''} ${contractor.lastName}"
              //                             : "N/A",
              //                         style: const TextStyle(
              //                           color: whiteColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w300,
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
              //                         text: "HR Approved : ",
              //                         style: TextStyle(
              //                           color: pinkColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       TextSpan(
              //                         text: contractor.isGustoApproved == true
              //                             ? "Approved"
              //                             : "N/A",
              //                         style: TextStyle(
              //                           color: whiteColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w300,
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
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       TextSpan(
              //                         text: contractor.contractorType ?? "N/A",
              //                         style: const TextStyle(
              //                           color: whiteColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w300,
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
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       TextSpan(
              //                         text: CustomWidgets.getDisplayEmail(
              //                                     contractor.email)
              //                                 .isEmpty
              //                             ? "⚠ Missing Information"
              //                             : contractor.email!,
              //                         style: TextStyle(
              //                           color: CustomWidgets.getDisplayEmail(
              //                                       contractor.email)
              //                                   .isEmpty
              //                               ? orangeColor
              //                               : whiteColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w300,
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
              //                         text: "Mobile : ",
              //                         style: TextStyle(
              //                           color: pinkColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w500,
              //                         ),
              //                       ),
              //                       TextSpan(
              //                         text: contractor.mobile == null ||
              //                                 contractor.mobile!.isEmpty
              //                             ? "⚠ Missing Information"
              //                             : CustomWidgets.formatMobileNumber(
              //                                 contractor.mobile!),
              //                         style: TextStyle(
              //                           color: (contractor.mobile == null ||
              //                                   contractor.mobile!.isEmpty)
              //                               ? orangeColor
              //                               : whiteColor,
              //                           fontSize: 15,
              //                           fontWeight: FontWeight.w300,
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                 ),
              //                 if (contractor.flaggedRemark?.isNotEmpty ?? false)
              //                   const SizedBox(height: 8),
              //                 if (contractor.flaggedRemark?.isNotEmpty ?? false)
              //                   RichText(
              //                     text: TextSpan(
              //                       children: [
              //                         const TextSpan(
              //                           text: "Flagged Remark : ",
              //                           style: TextStyle(
              //                             color: pinkColor,
              //                             fontSize: 15,
              //                             fontWeight: FontWeight.w500,
              //                           ),
              //                         ),
              //                         TextSpan(
              //                           text: contractor.flaggedRemark,
              //                           style: const TextStyle(
              //                             color: whiteColor,
              //                             fontSize: 15,
              //                             fontWeight: FontWeight.w300,
              //                           ),
              //                         ),
              //                       ],
              //                     ),
              //                   ),
              //                 if (contractor.restrictedRemark?.isNotEmpty ??
              //                     false)
              //                   const SizedBox(height: 8),
              //                 if (contractor.restrictedRemark?.isNotEmpty ??
              //                     false)
              //                   RichText(
              //                     text: TextSpan(
              //                       children: [
              //                         const TextSpan(
              //                           text: "Restricted Remark : ",
              //                           style: TextStyle(
              //                             color: pinkColor,
              //                             fontSize: 15,
              //                             fontWeight: FontWeight.w500,
              //                           ),
              //                         ),
              //                         TextSpan(
              //                           text: contractor.restrictedRemark,
              //                           style: const TextStyle(
              //                             color: whiteColor,
              //                             fontSize: 15,
              //                             fontWeight: FontWeight.w300,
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
                    Get.find<Storage>().restoreUserData().userRole !=
                            "FreelanceEC"
                        ? SmsConsentHelper.getMessageIconColor(contractor)
                        : null;
                ContactInfoPopup.show(
                  context: context,
                  details: details,
                  firstName: contractor.firstName,
                  lastName: contractor.lastName,
                  middleName: contractor.middleName,
                  preferredName:
                      contractor.preferredname ?? contractor.preferredName,
                  email: contractor.email,
                  mobile: contractor.mobile,
                  contractorType: contractor.contractorType,
                  isApproved: contractor.isApproved,
                  isADPCompleted: contractor.isADPCompleted,
                  isActive: contractor.isActive,
                  isGustoApproved: contractor.isGustoApproved,
                  isContractorFlagged: contractor.isContractorFlagged,
                  isContractorRestricted: contractor.isContractorRestricted,
                  flaggedRemark: contractor.flaggedRemark,
                  restrictedRemark: contractor.restrictedRemark,
                  contractorId: contractor.id,
                  contractorShowId: contractor.profileId,
                  workBookId: contractor.workBookId,
                  showContractorShowId: true,
                  headerActions: [
                    if (Get.find<Storage>().restoreUserData().userRole !=
                        "FreelanceEC")
                      InkWell(
                        onTap: () async {
                          Navigator.of(context).pop();
                          final submittedContractorsController =
                              Get.put(SubmitContractors());
                          final onboardingController =
                              Get.put(OnboardingController());
                          await submittedContractorsController
                              .hitGetContractorsById(Id: contractor.id);
                          EditContractorDialog.show(
                            context: context,
                            userModel: submittedContractorsController
                                .getAllContractorsModel.value,
                            submittedContractorsController:
                                submittedContractorsController,
                            onboardingController: onboardingController,
                            onUpdateSuccess: () async {
                              submittedContractorsController
                                  .hitGetAllContractorsApi();
                              // await Get.find<
                              //         AdminApprovedEventAndPositionsController>()
                              //     .fetchSessionPositions(
                              //         eventIds: widget.eventId ?? '');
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
                          if (CustomWidgets.getDisplayEmail(contractor.email)
                              .isEmpty) {
                            SmsConsentHelper.showEmailNotDialog(context);
                          } else {
                            SmsConsentHelper.handleMessageIconTap(
                              context,
                              contractor,
                              messageIconColor,
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          child: Icon(Icons.message,
                              color: messageIconColor, size: 20),
                        ),
                      ),
                  ],
                );
              },
              child: CustomText(
                text:
                    "${(contractor.preferredName?.isEmpty ?? true) ? '${contractor.firstName ?? ""} ${contractor.lastName ?? ""}' : contractor.preferredName}",
                textSize: 12,
                textColor: (contractor.isContractorRestricted ?? false)
                    ? restrictedColor
                    : (contractor.isContractorFlagged ?? false)
                        ? flaggedColor
                        : whiteColor,
                underline: true,
              ),
            ),
            const SizedBox(
              width: 3,
            ),
            if (contractor.isContractorRestricted ?? false)
              Padding(
                padding: const EdgeInsets.only(right: 3.0),
                child: Icon(
                  Icons.block,
                  color: restrictedColor,
                  size: isTab() ? 16 : 14,
                ),
              ),
            if ((contractor.isContractorRestricted == false ||
                    contractor.isContractorRestricted == null) &&
                (contractor.isContractorFlagged ?? false))
              Padding(
                padding: const EdgeInsets.only(right: 3.0),
                child: Icon(
                  Icons.flag,
                  color: flaggedColor,
                  size: isTab() ? 16 : 14,
                ),
              ),
            const SizedBox(
              width: 6,
            ),
            Image(
              image: const AssetImage("assets/images/ic_star.png"),
              height: 2.h,
            ),
            const SizedBox(
              width: 6,
            ),
            Expanded(
              child: CustomText(
                maxlines: 1,
                text: contractor.companyName ?? '',
                textSize: 12,
                fontWeight: FontWeight.w300,
                overflow: TextOverflow.ellipsis,
                textColor: pinkColor,
              ),
            ),
          ],
        ),
        subtitle: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Phone: ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: (contractor.isContractorRestricted ?? false)
                      ? restrictedColor
                      : (contractor.isContractorFlagged ?? false)
                          ? flaggedColor
                          : whiteColor,
                ),
              ),
              TextSpan(
                text: '${contractor.mobile} ',
                style: TextStyle(
                  fontSize: isTab() ? 16 : 12,
                  fontWeight: FontWeight.w600,
                  color: (contractor.isContractorRestricted ?? false)
                      ? restrictedColor
                      : (contractor.isContractorFlagged ?? false)
                          ? flaggedColor
                          : whiteColor,
                ),
              ),
              TextSpan(
                text: '\nEmail: ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: (contractor.isContractorRestricted ?? false)
                      ? restrictedColor
                      : (contractor.isContractorFlagged ?? false)
                          ? flaggedColor
                          : whiteColor,
                ),
              ),
              TextSpan(
                text: '${contractor.email}',
                style: TextStyle(
                  fontSize: isTab() ? 16 : 12,
                  fontWeight: FontWeight.w600,
                  color: (contractor.isContractorRestricted ?? false)
                      ? restrictedColor
                      : (contractor.isContractorFlagged ?? false)
                          ? Colors.red
                          : whiteColor,
                ),
              ),
            ],
          ),
        ),
        trailing: InkWell(
          onTap: () {
            sendOpportunityController.selectedContractorsList
                .remove(contractor);
          },
          child: Image(
            image: const AssetImage("assets/images/ic_delete_admin.png"),
            height: 4.2.h,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        dense: true,
        isThreeLine: false,
      ),
    );
  }

  void _showContractorAlert(Contractor contractor, bool isRestricted) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: CustomText(
                  text: "Error",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(height: 2.h),
              CustomText(
                text:
                    "This contractor is ${isRestricted ? 'restricted' : 'flagged'}. The requested action cannot be completed.",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(height: 2.5.h),
              CustomButton(
                onTap: () {
                  Get.back();
                },
                color: pinkColor,
                title: "Close",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customSendOpportunitySearchCard(
      Contractor contractor, PositionsDetails? position, String timezone) {
    bool isSelected =
        sendOpportunityController.selectedContractorsList.contains(contractor);
    // final isApproved = contractor.isAllContractor.value
    //     ? (contractor as Contractor).isApproved ?? ""
    //     : (contractor as AssignContractorsOfOpportunity)
    //             .contractorDetails
    //             ?.isApproved ??
    //         "";

    // final isGustoApproved = approvedEventController.isAllContractor.value
    //     ? (contractor as Contractor).isGustoApproved ?? ""
    //     : (contractor as AssignContractorsOfOpportunity)
    //             .contractorDetails
    //             ?.isGustoApproved ??
    //         "";
    String trailingStatus;
    Color continerColor;
    Color textColor;
    if (contractor.isApproved == true && contractor.isGustoApproved == true) {
      trailingStatus = "HR\nApproved";
      continerColor = darkGreen;
      textColor = greenColor;
    } else if (contractor.isApproved == false) {
      trailingStatus = "Profile\nUnverified";
      continerColor = redColor.withOpacity(0.4);
      textColor = redColor;
    } else if (contractor.isGustoApproved == false) {
      trailingStatus = "HR\nUnapproved";
      continerColor = redColor.withOpacity(0.4);
      textColor = redColor;
    } else {
      trailingStatus = "";
      continerColor = redColor.withOpacity(0.4);
      textColor = redColor;
    }
    return GestureDetector(
      onTap: () {
        // Check if contractor is flagged first
        if (contractor.isContractorFlagged ?? false) {
          _showContractorAlert(contractor, false);
          return;
        }
        if (contractor.isContractorRestricted ?? false) {
          _showContractorAlert(contractor, true);
          return;
        }

        setState(() {
          if (isSelected) {
            sendOpportunityController.selectedContractorsList
                .remove(contractor);
          } else {
            if (isMultipleOpportunity!) {
              sendOpportunityController.selectedContractorsList.add(contractor);
            } else {
              if (contractor.contractorType == "w2") {
                final timeDiff = CustomWidgets.calculateTimeDifference(
                    position!.timeIn!, position.timeOut!, timezone);

                // if (timeDiff > 16) {
                //   showDialog(
                //     context: Get.context!,
                //     builder: (_) => AlertDialog(
                //       contentPadding: EdgeInsets.zero,
                //       insetPadding: EdgeInsets.zero,
                //       backgroundColor: Colors.black,
                //       content: Container(
                //         width: double.infinity,
                //         height: 28.h,
                //         margin: const EdgeInsets.all(15),
                //         decoration: BoxDecoration(
                //           color: blackColor,
                //           borderRadius: BorderRadius.circular(6),
                //           border: Border.all(color: pinkColor, width: 1),
                //         ),
                //         padding: const EdgeInsets.all(15),
                //         child: Column(
                //           children: [
                //             const CustomText(
                //               text: "Alert",
                //               textColor: whiteColor,
                //             ),
                //             SizedBox(
                //               height: 2.h,
                //             ),
                //             CustomText(
                //               text:
                //                   "The following W2 contractors could not be assigned to any position:  ${(contractor.preferredName?.isEmpty ?? true) ? contractor.firstName : contractor.preferredName} ${contractor.lastName} because work hours are more than 16 hours.",
                //               textColor: whiteColor,
                //               textAlign: TextAlign.center,
                //               textSize: 12,
                //             ),
                //             SizedBox(
                //               height: 2.5.h,
                //             ),
                //             Row(
                //               mainAxisAlignment: MainAxisAlignment.center,
                //               children: [
                //                 Expanded(
                //                   child: Padding(
                //                     padding: EdgeInsets.symmetric(
                //                         horizontal: isTab() ? 10.w : 15.w),
                //                     child: CustomStrokeBtn(
                //                       onTap: () {
                //                         Get.back();
                //                       },
                //                       title: "Close",
                //                     ),
                //                   ),
                //                 )
                //               ],
                //             )
                //           ],
                //         ),
                //       ),
                //     ),
                //   );
                // } else {
                sendOpportunityController.selectedContractorsList
                    .add(contractor);
                // }
              } else {
                sendOpportunityController.selectedContractorsList
                    .add(contractor);
              }
            }
          }
        });
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 8),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
            color:
                isSelected ? Colors.green.withOpacity(0.2) : Colors.transparent,
            border: Border.all(color: whiteColor, width: 0.5),
            borderRadius: BorderRadius.circular(5)),
        child: ListTile(
          title: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                children: [
                  Flexible(
                    child: Row(
                      children: [
                        Flexible(
                          child: InkWell(
                            // onTapDown: (TapDownDetails details) {
                            //   final RenderBox overlay = Overlay.of(context)
                            //       .context
                            //       .findRenderObject() as RenderBox;

                            //   showMenu(
                            //     color: blackColor,
                            //     position: RelativeRect.fromRect(
                            //       details.globalPosition & const Size(20, 20),
                            //       Offset.zero & overlay.size,
                            //     ),
                            //     context: context,
                            //     items: [
                            //       PopupMenuItem(
                            //         child: Container(
                            //           width: 250,
                            //           padding: const EdgeInsets.all(12),
                            //           decoration: BoxDecoration(
                            //             color: blackColor,
                            //             borderRadius: BorderRadius.circular(8),
                            //             border: Border.all(
                            //                 color: pinkColor, width: 1),
                            //           ),
                            //           child: Column(
                            //             crossAxisAlignment:
                            //                 CrossAxisAlignment.start,
                            //             mainAxisSize: MainAxisSize.min,
                            //             children: [
                            //               const CustomText(
                            //                 text: "Contact Info",
                            //                 textColor: whiteColor,
                            //                 textSize: 14,
                            //                 fontWeight: FontWeight.bold,
                            //               ),
                            //               Container(
                            //                 height: 1,
                            //                 color: whiteColor,
                            //                 margin: const EdgeInsets.symmetric(
                            //                     vertical: 8),
                            //               ),
                            //               const SizedBox(height: 8),
                            //               RichText(
                            //                 text: TextSpan(
                            //                   children: [
                            //                     const TextSpan(
                            //                       text: "Name : ",
                            //                       style: TextStyle(
                            //                         color: pinkColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w500,
                            //                       ),
                            //                     ),
                            //                     TextSpan(
                            //                       text: (contractor.firstName !=
                            //                                   null &&
                            //                               contractor.lastName !=
                            //                                   null)
                            //                           ? "${contractor.firstName}${contractor.middleName != null ? ' ${contractor.middleName}' : ''} ${contractor.lastName}"
                            //                           : "N/A",
                            //                       style: const TextStyle(
                            //                         color: whiteColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w300,
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //               const SizedBox(height: 8),
                            //               RichText(
                            //                 text: TextSpan(
                            //                   children: [
                            //                     const TextSpan(
                            //                       text: "HR Approved : ",
                            //                       style: TextStyle(
                            //                         color: pinkColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w500,
                            //                       ),
                            //                     ),
                            //                     TextSpan(
                            //                       text: contractor
                            //                                   .isGustoApproved ==
                            //                               true
                            //                           ? "Approved"
                            //                           : "N/A",
                            //                       style: TextStyle(
                            //                         color: whiteColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w300,
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //               const SizedBox(height: 8),
                            //               RichText(
                            //                 text: TextSpan(
                            //                   children: [
                            //                     const TextSpan(
                            //                       text: "Contractor Type : ",
                            //                       style: TextStyle(
                            //                         color: pinkColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w500,
                            //                       ),
                            //                     ),
                            //                     TextSpan(
                            //                       text: contractor
                            //                               .contractorType ??
                            //                           "N/A",
                            //                       style: const TextStyle(
                            //                         color: whiteColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w300,
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //               const SizedBox(height: 8),
                            //               RichText(
                            //                 text: TextSpan(
                            //                   children: [
                            //                     const TextSpan(
                            //                       text: "Email : ",
                            //                       style: TextStyle(
                            //                         color: pinkColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w500,
                            //                       ),
                            //                     ),
                            //                     TextSpan(
                            //                       text: CustomWidgets
                            //                                   .getDisplayEmail(
                            //                                       contractor
                            //                                           .email)
                            //                               .isEmpty
                            //                           ? "⚠ Missing Information"
                            //                           : contractor.email!,
                            //                       style: TextStyle(
                            //                         color: CustomWidgets
                            //                                     .getDisplayEmail(
                            //                                         contractor
                            //                                             .email)
                            //                                 .isEmpty
                            //                             ? orangeColor
                            //                             : whiteColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w300,
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //               const SizedBox(height: 8),
                            //               RichText(
                            //                 text: TextSpan(
                            //                   children: [
                            //                     const TextSpan(
                            //                       text: "Mobile : ",
                            //                       style: TextStyle(
                            //                         color: pinkColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w500,
                            //                       ),
                            //                     ),
                            //                     TextSpan(
                            //                       text: contractor.mobile ==
                            //                                   null ||
                            //                               contractor
                            //                                   .mobile!.isEmpty
                            //                           ? "⚠ Missing Information"
                            //                           : CustomWidgets
                            //                               .formatMobileNumber(
                            //                                   contractor
                            //                                       .mobile!),
                            //                       style: TextStyle(
                            //                         color: (contractor.mobile ==
                            //                                     null ||
                            //                                 contractor.mobile!
                            //                                     .isEmpty)
                            //                             ? orangeColor
                            //                             : whiteColor,
                            //                         fontSize: 15,
                            //                         fontWeight: FontWeight.w300,
                            //                       ),
                            //                     ),
                            //                   ],
                            //                 ),
                            //               ),
                            //               if (contractor
                            //                       .flaggedRemark?.isNotEmpty ??
                            //                   false)
                            //                 const SizedBox(height: 8),
                            //               if (contractor
                            //                       .flaggedRemark?.isNotEmpty ??
                            //                   false)
                            //                 RichText(
                            //                   text: TextSpan(
                            //                     children: [
                            //                       const TextSpan(
                            //                         text: "Flagged Remark : ",
                            //                         style: TextStyle(
                            //                           color: pinkColor,
                            //                           fontSize: 15,
                            //                           fontWeight:
                            //                               FontWeight.w500,
                            //                         ),
                            //                       ),
                            //                       TextSpan(
                            //                         text: contractor
                            //                             .flaggedRemark,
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
                            //               if (contractor.restrictedRemark
                            //                       ?.isNotEmpty ??
                            //                   false)
                            //                 const SizedBox(height: 8),
                            //               if (contractor.restrictedRemark
                            //                       ?.isNotEmpty ??
                            //                   false)
                            //                 RichText(
                            //                   text: TextSpan(
                            //                     children: [
                            //                       const TextSpan(
                            //                         text:
                            //                             "Restricted Remark : ",
                            //                         style: TextStyle(
                            //                           color: pinkColor,
                            //                           fontSize: 15,
                            //                           fontWeight:
                            //                               FontWeight.w500,
                            //                         ),
                            //                       ),
                            //                       TextSpan(
                            //                         text: contractor
                            //                             .restrictedRemark,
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
                            //             ],
                            //           ),
                            //         ),
                            //       ),
                            //     ],
                            //   );
                            // },
                            onTapDown: (TapDownDetails details) {
                              Color? messageIconColor = Get.find<Storage>()
                                          .restoreUserData()
                                          .userRole !=
                                      "FreelanceEC"
                                  ? SmsConsentHelper.getMessageIconColor(
                                      contractor)
                                  : null;
                              ContactInfoPopup.show(
                                context: context,
                                details: details,
                                firstName: contractor.firstName,
                                lastName: contractor.lastName,
                                middleName: contractor.middleName,
                                preferredName: contractor.preferredname ??
                                    contractor.preferredName,
                                email: contractor.email,
                                mobile: contractor.mobile,
                                contractorType: contractor.contractorType,
                                isApproved: contractor.isApproved,
                                isADPCompleted: contractor.isADPCompleted,
                                isActive: contractor.isActive,
                                isGustoApproved: contractor.isGustoApproved,
                                isContractorFlagged:
                                    contractor.isContractorFlagged,
                                isContractorRestricted:
                                    contractor.isContractorRestricted,
                                flaggedRemark: contractor.flaggedRemark,
                                restrictedRemark: contractor.restrictedRemark,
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
                                            Get.put(OnboardingController());
                                        await submittedContractorsController
                                            .hitGetContractorsById(
                                                Id: contractor.id);
                                        EditContractorDialog.show(
                                          context: context,
                                          userModel:
                                              submittedContractorsController
                                                  .getAllContractorsModel.value,
                                          submittedContractorsController:
                                              submittedContractorsController,
                                          onboardingController:
                                              onboardingController,
                                          onUpdateSuccess: () async {
                                            submittedContractorsController
                                                .hitGetAllContractorsApi();
                                            // await Get.find<
                                            //         AdminApprovedEventAndPositionsController>()
                                            //     .fetchSessionPositions(
                                            //         eventIds: widget.eventId ?? '');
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
                                          SmsConsentHelper.showEmailNotDialog(
                                              context);
                                        } else {
                                          SmsConsentHelper.handleMessageIconTap(
                                            context,
                                            contractor,
                                            messageIconColor,
                                          );
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        child: Icon(Icons.message,
                                            color: messageIconColor, size: 20),
                                      ),
                                    ),
                                ],
                              );
                            },
                            child: CustomText(
                              text:
                                  "${(contractor.preferredName?.isEmpty ?? true) ? '${contractor.firstName ?? ""} ${contractor.lastName ?? ""}' : contractor.preferredName}",
                              textSize: 12,
                              overflow: TextOverflow.ellipsis,
                              textColor: (contractor.isContractorRestricted ??
                                      false)
                                  ? restrictedColor
                                  : (contractor.isContractorFlagged ?? false)
                                      ? flaggedColor
                                      : (contractor.mobile == null ||
                                              contractor.mobile!.isEmpty)
                                          ? blueColor
                                          : (CustomWidgets.getDisplayEmail(
                                                      contractor.email)
                                                  .isEmpty)
                                              ? greenColor
                                              : whiteColor,
                              underline: true,
                            ),
                          ),
                        ),
                        if (contractor.isContractorRestricted ?? false)
                          const Padding(
                            padding: EdgeInsets.only(left: 3.0),
                            child: Icon(
                              Icons.block,
                              color: restrictedColor,
                              size: 18,
                            ),
                          ),
                        if (contractor.isContractorRestricted == false &&
                            contractor.isContractorFlagged == true)
                          const Padding(
                            padding: EdgeInsets.only(left: 3.0),
                            child: Icon(
                              Icons.flag,
                              color: flaggedColor,
                              size: 18,
                            ),
                          ),
                        if (contractor.matchReason != null &&
                            contractor.matchReason!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Tooltip(
                              decoration: BoxDecoration(
                                color: blackColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              triggerMode: TooltipTriggerMode.tap,
                              richMessage: TextSpan(
                                children: contractor.matchReason!.map((reason) {
                                  final parts = reason.split(':');
                                  final key = parts[0];
                                  final value = parts.length > 1
                                      ? parts.sublist(1).join(':')
                                      : '';
                                  return TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "$key: ",
                                        style: const TextStyle(
                                            color: nameColor, fontSize: 16),
                                      ),
                                      TextSpan(
                                        text: "$value\n",
                                        style: const TextStyle(
                                            color: whiteColor, fontSize: 16),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                    color: dimGray, shape: BoxShape.circle),
                                child: const CustomText(
                                  text: "❔",
                                  textColor: whiteColor,
                                  textSize: 7,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (contractor.companyName != null &&
                      contractor.companyName!.isNotEmpty) ...[
                    SizedBox(width: 1.w),
                    Image(
                      image: const AssetImage("assets/images/ic_star.png"),
                      height: 2.h,
                    ),
                    SizedBox(width: 1.w),
                    Flexible(
                      child: CustomText(
                        maxlines: 1,
                        text: contractor.companyName!,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                        overflow: TextOverflow.ellipsis,
                        textColor: pinkColor,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          // subtitle: RichText(
          //   text: TextSpan(
          //     children: [
          //       TextSpan(
          //         text: 'Phone: ',
          //         style: TextStyle(
          //           fontSize: 12,
          //           fontWeight: FontWeight.w300,
          //           color: (contractor.isContractorFlagged ?? false)
          //               ? Colors.red
          //               : whiteColor,
          //         ),
          //       ),
          //       TextSpan(
          //         text: '${contractor.mobile} ',
          //         style: TextStyle(
          //           fontSize: isTab() ? 16 : 12,
          //           fontWeight: FontWeight.w600,
          //           color: (contractor.isContractorFlagged ?? false)
          //               ? Colors.red
          //               : whiteColor,
          //         ),
          //       ),
          //       TextSpan(
          //         text: '\nEmail: ',
          //         style: TextStyle(
          //           fontSize: 12,
          //           fontWeight: FontWeight.w300,
          //           color: (contractor.isContractorFlagged ?? false)
          //               ? Colors.red
          //               : whiteColor,
          //         ),
          //       ),
          //       TextSpan(
          //         text: '${contractor.email}',
          //         style: TextStyle(
          //           fontSize: isTab() ? 16 : 12,
          //           fontWeight: FontWeight.w600,
          //           color: (contractor.isContractorFlagged ?? false)
          //               ? Colors.red
          //               : whiteColor,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Container(
              height: 5.5.h,
              width: 5.5.h,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: whiteColor),
              child: contractor.profileImage != null
                  ? CustomWidgets.cachedNetworkImageCustom(
                      imageUrl: contractor.profileImage ?? "",
                      fit: BoxFit.cover,
                    )
                  : const Image(
                      image:
                          AssetImage('assets/images/ic_user_placeholder.png')),
            ),
          ),
          // trailing: CustomText(
          //   text: contractor.isGustoApproved! ? "" : "Unapproved",
          //   textSize: 10,
          //   textColor: redColor,
          // ),
          trailing: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: continerColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomText(
              text: trailingStatus,
              textSize: 9,
              textColor: textColor,
              textAlign: TextAlign.center,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          dense: true,
          isThreeLine: false,
        ),
      ),
    );
  }

  hitSendOpportunity(String sessionId, String positionId, String eventId,
      String? adminMessage) async {
    isLoading.value = true;
    if (isLoading.value) {
      CustomWidgets.showLoader();
    }
    List<Map<String, dynamic>> opportunities =
        sendOpportunityController.selectedContractorsList.map((contractor) {
      return {
        "contractorId": contractor.id,
        "response": {"pending": true, "applied": false, "declined": false}
      };
    }).toList();

    Map<String, dynamic> payload = {
      "sessionId": sessionId,
      "positionId": positionId,
      "opportunities": opportunities,
      if (adminMessage != null && adminMessage.isNotEmpty)
        "adminMessage": adminMessage,
    };

    await DioClient()
        .patch("${ApiUrls.sendOpportunityV3}/$eventId", payload)
        .then((value) {
      isLoading.value = false;
      if (!isLoading.value) {
        Get.back();
      }
      if (value != null) {
        if (value.data["isConflict"] == true) {
          // log(
          //     "List : ${value.data['scheduledConflictContractors']}");
          var response = value.data["scheduledConflictContractors"] == null
              ? []
              : List<ScheduledConflictContractor>.from(value
                  .data["scheduledConflictContractors"]!
                  .map((x) => ScheduledConflictContractor.fromJson(x)));
          showDialog(
            context: Get.context!,
            builder: (_) => AlertDialog(
              contentPadding: EdgeInsets.zero,
              insetPadding:
                  const EdgeInsets.all(15), // Adjust padding around the dialog
              backgroundColor: Colors.black,
              content: Container(
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.of(context).size.width * 1.0, // Maximum width
                ),
                decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1),
                ),
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Dynamically adjusts the height
                  children: [
                    const CustomText(
                      text: "Conflict Alert",
                      textColor: whiteColor,
                    ),
                    SizedBox(height: 2.h),
                    if (sendOpportunityController
                            .selectedContractorsList.length >
                        1)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text:
                                "Opportunities send to all contractors, Except these contractor:",
                            textColor: whiteColor,
                            textAlign: TextAlign.center,
                            textSize: 11,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          ...response.map((contractor) => CustomText(
                                text: contractor.name,
                                textColor: whiteColor,
                                textAlign: TextAlign.left,
                                textSize: 12,
                              )),
                          SizedBox(
                            height: 1.h,
                          ),
                          const CustomText(
                            text:
                                "Send opportunities to contractors with conflicts?",
                            textColor: whiteColor,
                            textAlign: TextAlign.left,
                            textSize: 11,
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text:
                                "These contractors are having schedule conflicts:",
                            textColor: whiteColor,
                            textAlign: TextAlign.center,
                            textSize: 11,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          ...response.map((contractor) => CustomText(
                                text: contractor.name,
                                textColor: whiteColor,
                                textAlign: TextAlign.left,
                                textSize: 12,
                              )),
                          SizedBox(
                            height: 1.h,
                          ),
                          const CustomText(
                            text:
                                "Send opportunities to contractors with conflicts?",
                            textColor: whiteColor,
                            textAlign: TextAlign.left,
                            textSize: 11,
                          ),
                        ],
                      ),
                    SizedBox(height: 2.5.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            color: pinkColor,
                            textColor: whiteColor,
                            onTap: () async {
                              isLoading.value = true;
                              if (isLoading.value) {
                                CustomWidgets.showLoader();
                              }
                              await DioClient()
                                  .patch(
                                      "${ApiUrls.sendOpportunityAnyway}/$eventId",
                                      payload)
                                  .then((value) {
                                isLoading.value = false;
                                if (!isLoading.value) {
                                  Get.back();
                                }
                                if (value != null) {
                                  Get.back();
                                  sendOpportunityController
                                      .contractorsSearchList
                                      .clear();
                                  sendOpportunityController
                                      .selectedContractorsList
                                      .clear();
                                  searchController.clear();
                                  if (value.data['message'] ==
                                      "Opportunities Sent Successfully") {
                                    CustomWidgets.successSnackBar(
                                        content:
                                            "Opportunities Sent Successfully");
                                  }
                                }
                              });
                            },
                            title: "Send Anyway",
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: CustomStrokeBtn(
                            onTap: () {
                              Get.back();
                              sendOpportunityController.selectedContractorsList
                                  .clear();
                            },
                            title: "Cancel",
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        } else {
          sendOpportunityController.contractorsSearchList.clear();
          sendOpportunityController.selectedContractorsList.clear();
          sendOpportunityController.adminMessageController.value.clear();

          searchController.clear();
          if (value.data['message'] == "Opportunities Sent Successfully") {
            CustomWidgets.successSnackBar(
                content: "Opportunities Sent Successfully");
          }
        }
      }
    }).catchError((error) {
      isLoading.value = false;
      CustomWidgets.errorSnackBar(content: "An error occurred: $error");
    });
  }

  Future<void> hitSearchContractor({
    String? search,
    String? filter,
  }) async {
    CustomWidgets.showLoader();

    // Combine both airport lists and remove duplicates by name
    final allAirports = [
      ...airportFilterController.preferredSelectedAirport,
      ...airportFilterController.otherSelectedAirport,
    ];
    final airportSet = allAirports.map((e) => e.airportName).toSet().toList();

    // Encode each airport name individually and replace spaces with +
    final encodedAirports = airportSet
        .map((name) => Uri.encodeComponent(name ?? "").replaceAll('%20', '+'))
        .join(',');

    // Construct query parameters
    String url = ApiUrls.getAllContractors;
    final queryParams = <String, String>{
      if (search != null) 'search': search,
      if (filter != null) 'searchBy': filter,
      if (encodedAirports.isNotEmpty) 'searchAirport': encodedAirports,
      if (allAirports.isNotEmpty)
        'radius': airportFilterController.airportRadius.value.toString(),
    };

    // Attach query parameters to the URL
    if (queryParams.isNotEmpty) {
      url +=
          '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    }

    print("url: $url");

    await DioClient().get(url).then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          sendOpportunityController.allcontractors.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
