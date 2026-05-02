import 'package:flutter/cupertino.dart';
import 'package:showphaze/ui/admin/widget/po_history_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../../routes/Routes.dart';
import '../../../../services/js_calculator_service.dart';
import '../../../freelance_ec/controller/freelance_events_controller.dart';
import '../helper/position_badge_helper.dart';
import 'controller/reimbursement_deduction_controller.dart';
import 'controller/travel_day_controller.dart';
import 'deduction_detail_screen.dart';
import 'reimbursement_detail_screen.dart';
// import 'package:share/share.dart';

class AdminSowAndPoGenerateScreen extends StatefulWidget {
  const AdminSowAndPoGenerateScreen({super.key});

  @override
  State<AdminSowAndPoGenerateScreen> createState() =>
      _AdminSowAndPoGenerateScreenState();
}

class _AdminSowAndPoGenerateScreenState
    extends State<AdminSowAndPoGenerateScreen> {
  final ScrollController _sowScrollController = ScrollController();
  final ScrollController _poScrollController = ScrollController();
  bool _isLoading = false;
  final JsCalculatorService _jsService = JsCalculatorService.instance;
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());
  ReimbursementDeductionController? reimbursementDeductionController;
  List<TextEditingController> rateControllers = [];
  List<FocusNode> focusNodes = [];

  Map<String, dynamic> arguments = Get.arguments;
  bool? isFromSwo;
  bool? isFromFreelance;
  String? assignedContractor;
  double grandTotal = 0.0;
  bool isShowMessage = false;
  @override
  void initState() {
    super.initState();
    _initializeJs();

    isFromSwo = arguments['isFromFrom'] as bool?;
    isFromFreelance = arguments['isFromFreelance'] as bool? ?? false;
    assignedContractor = arguments['assignedContractor'] as String?;
    if (arguments['isShowMessage'] as bool? ?? false) {
      isShowMessage = true;
    }

    if (isFromSwo == false) {
      _initReimbursementDeductionController();
    }

    Future.delayed(const Duration(milliseconds: 300), () async {
      if (isFromSwo!) {
        await adminSowAndPoController.hitSowDetailApi(assignedContractor!);
      } else {
        await adminSowAndPoController.hitPoDetailApi(assignedContractor);
      }

      if (mounted) {
        setState(() {
          rateControllers.clear();
          focusNodes.clear();

          final dataList = isFromSwo!
              ? adminSowAndPoController.positionDataList
              : adminSowAndPoController.positionData;

          // Initialize controllers with proper values
          for (var model in dataList) {
            var controller = TextEditingController();

            // Set initial value for California daily rate
            if (adminSowAndPoController.isCaliforniaEvent.value && isFromSwo!) {
              num rate =
                  model.updatedContractorRate ?? model.contractorRate ?? 0.0;
              num dailyRate = rate.round();
              controller.text = dailyRate.toString();
            }

            rateControllers.add(controller);
            focusNodes.add(FocusNode());
          }
        });
      }
    });
    if (mounted) {
      // Check if any position has isPoDeduct set to true
      bool hasPoDeduct = false;
      for (var model in adminSowAndPoController.positionData) {
        if (model.isPoDeduct == true) {
          hasPoDeduct = true;
          break;
        }
      }
      adminSowAndPoController.isPoDeducted.value = hasPoDeduct;
    }
  }

  void _initReimbursementDeductionController() {
    if (!Get.isRegistered<ReimbursementDeductionController>()) {
      Get.put(ReimbursementDeductionController());
    }
    reimbursementDeductionController =
        Get.find<ReimbursementDeductionController>();

    // Fetch data after PO data is loaded
    Future.delayed(const Duration(milliseconds: 500), () {
      if (adminSowAndPoController.eventId.value.isNotEmpty) {
        reimbursementDeductionController?.fetchReimbursementsAndDeductions(
          eventId: adminSowAndPoController.eventId.value,
        );
      }
    });
  }

  Future<void> _initializeJs() async {
    if (!_jsService.isJsLoaded) {
      await _jsService.initializeJavaScript();
    }
    setState(() {});
  }

  @override
  void dispose() {
    // Dispose all controllers and focus nodes
    for (var controller in rateControllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String? totalAmount;

  @override
  Widget build(BuildContext context) {
    SowDetailModel sowDetailModel =
        adminSowAndPoController.sowDetailModel.value;
    final Map<String, double> groupedAmounts = {};

    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        backgroundColor: blackColor,
        body: KeyboardDismissOnTap(
          child: CustomBackgroundContainer(
            child: SafeArea(
              child: Obx(() {
                final sowDetailModel =
                    adminSowAndPoController.sowDetailModel.value;
                if (adminSowAndPoController.isDataLoading.value ||
                    sowDetailModel.eventDetails == null ||
                    sowDetailModel.contractorDetails == null) {
                  // return
                  // const Center(
                  //   child: CircularProgressIndicator(color: pinkColor),
                  // );
                }
                return Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              Get.back();
                            },
                            child: Image(
                              image:
                                  const AssetImage("assets/images/ic_back.png"),
                              height: 4.h,
                            ),
                          ),
                          Expanded(
                              child: Align(
                            alignment: Alignment.centerRight,
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_splash_logo.png"),
                              height: 5.h,
                            ),
                          ))
                        ],
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomText(
                                        text: isFromSwo!
                                            ? "One Invoice Per-SOW"
                                                .toUpperCase()
                                            : "Purchase Order/TimeSheet"
                                                .toUpperCase(),
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      const SizedBox(width: 10),
                                      if (!isFromSwo!)
                                        IconButton(
                                          onPressed: () {
                                            if (!Get.isRegistered<
                                                AdminApprovedEventAndPositionsController>()) {
                                              Get.put(
                                                  AdminApprovedEventAndPositionsController());
                                            }
                                            if (assignedContractor != null &&
                                                sowDetailModel
                                                        .eventDetails?.id !=
                                                    null) {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    POHistoryDialog(
                                                  eventId: sowDetailModel
                                                      .eventDetails!.id!,
                                                  contractorId:
                                                      assignedContractor!,
                                                ),
                                              );
                                            } else {
                                              CustomWidgets.errorSnackBar(
                                                  content:
                                                      "Event or Contractor details missing.");
                                            }
                                          },
                                          icon: const Icon(Icons.history,
                                              color: pinkColor),
                                        ),
                                    ],
                                  ),
                                  if (isShowMessage)
                                    SizedBox(
                                      height: 2.h,
                                    ),
                                  if (isShowMessage)
                                    Container(
                                      decoration: BoxDecoration(
                                        color: pinkColor,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: CustomText(
                                        text:
                                            "The positions data has been updated after the po is generated.",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        textAlign: TextAlign.center,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  if (isFromSwo! &&
                                      sowDetailModel.eventDetails?.eventState
                                              ?.toLowerCase() ==
                                          "california")
                                    Row(
                                      children: [
                                        Obx(
                                          () => Transform.scale(
                                            scale: 1.2,
                                            child: Checkbox(
                                              value: adminSowAndPoController
                                                  .isCaliforniaEvent.value,
                                              onChanged: (value) async {
                                                adminSowAndPoController
                                                    .isCaliforniaEvent
                                                    .value = value!;
                                                if (value) {
                                                  List positionIds =
                                                      adminSowAndPoController
                                                          .positionDataList
                                                          .map((e) =>
                                                              {"id": e.sId})
                                                          .toList();

                                                  // print(
                                                  //     "Position IDs: $positionIds");
                                                  await adminSowAndPoController
                                                      .hitupdateCaliforniaPositionDailyRateApi(
                                                          payload: {
                                                        "positionIds":
                                                            positionIds
                                                      });
                                                } else {
                                                  List positionIds =
                                                      adminSowAndPoController
                                                          .positionDataList
                                                          .map((e) =>
                                                              {"id": e.sId})
                                                          .toList();

                                                  // print(
                                                  //     "Position IDs: $positionIds");
                                                  await adminSowAndPoController
                                                      .hitupdateCaliforniaPositionDailyRateApi(
                                                          payload: {
                                                        "positionIds":
                                                            positionIds
                                                      });
                                                }
                                              },
                                              activeColor: pinkColor,
                                              checkColor: whiteColor,
                                              side: const BorderSide(
                                                  color: Colors
                                                      .white), // Ensure border is white
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                            width: 8), // Adjust spacing
                                        const CustomText(
                                          text: 'California Daily Rate',
                                          textSize: 12,
                                          textColor: whiteColor,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              // if (adminSowAndPoController.sowDetailModel.value
                              //             .contractorDetails?.contractorType ==
                              //         "thirdParty" ||
                              //     adminSowAndPoController.sowDetailModel.value
                              //             .contractorDetails?.contractorType ==
                              //         "outSource")
                              //   Container(
                              //     padding: const EdgeInsets.symmetric(
                              //         horizontal: 10, vertical: 10),
                              //     margin: const EdgeInsets.only(bottom: 10),
                              //     decoration: BoxDecoration(
                              //         border: Border.all(color: pinkColor),
                              //         borderRadius: BorderRadius.circular(5)),
                              //     child: Row(
                              //       children: [
                              //         const Expanded(
                              //             child: CustomText(
                              //           text: 'Contractor Name',
                              //           textColor: whiteColor,
                              //           fontWeight: FontWeight.w500,
                              //           textSize: 10,
                              //         )),
                              //         Expanded(
                              //             child: CustomText(
                              //           text: sowDetailModel.contractorDetails
                              //                   ?.contractorName ??
                              //               '',
                              //           textColor: whiteColor,
                              //           fontWeight: FontWeight.w500,
                              //           textSize: 10,
                              //         )),
                              //       ],
                              //     ),
                              //   ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Contractor Name',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: sowDetailModel.contractorDetails
                                                  ?.contractorName !=
                                              null
                                          ? '${sowDetailModel.contractorDetails!.contractorName} ${sowDetailModel.contractorDetails!.profileId != null ? ' (${sowDetailModel.contractorDetails!.profileId})' : ''}'
                                          : 'N/A',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Contractor Type',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: sowDetailModel.contractorDetails
                                              ?.contractorType ??
                                          'N/A',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              if (sowDetailModel
                                          .contractorDetails?.contractorType
                                          ?.toLowerCase() ==
                                      '1099' ||
                                  sowDetailModel
                                          .contractorDetails?.contractorType
                                          ?.toLowerCase() ==
                                      'v.c.')
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'WorkMarket ID',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel.contractorDetails
                                                ?.workBookId ??
                                            'N/A',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Email',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: CustomWidgets.getDisplayEmail(
                                                  sowDetailModel
                                                          .contractorDetails
                                                          ?.email ??
                                                      '')
                                              .isEmpty
                                          ? 'N/A'
                                          : sowDetailModel
                                                  .contractorDetails?.email ??
                                              'N/A',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Phone Number',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: PhoneNumberFormatter
                                          .formattedPhoneNumber(sowDetailModel
                                                  .contractorDetails?.mobile ??
                                              'N/A'),
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              if (isFromSwo!)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Crew Coordinator',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: (sowDetailModel.contractorDetails
                                                        ?.coordinatorName !=
                                                    null &&
                                                sowDetailModel
                                                    .contractorDetails!
                                                    .coordinatorName!
                                                    .isNotEmpty)
                                            ? sowDetailModel.contractorDetails!
                                                .coordinatorName!
                                                .join(", ")
                                            : "N/A",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Event Name',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: sowDetailModel
                                              .eventDetails?.eventName ??
                                          '',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Event Venue',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: sowDetailModel
                                              .eventDetails?.eventVenue ??
                                          '',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              if (isFromSwo!)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                          child: CustomText(
                                        text: 'Location',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text: sowDetailModel
                                                .eventDetails?.eventLocation ??
                                            '',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    const Expanded(
                                        child: CustomText(
                                      text: 'Date',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text: sowDetailModel.eventDetails
                                                      ?.eventStart !=
                                                  null &&
                                              sowDetailModel
                                                      .eventDetails?.eventEnd !=
                                                  null
                                          ? "${DateFormat('E MM/dd/yyyy').format(DateTime.tryParse(sowDetailModel.eventDetails?.eventStart ?? '') ?? DateTime.now())} - ${DateFormat('E MM/dd/yyyy').format(DateTime.tryParse(sowDetailModel.eventDetails?.eventEnd ?? '') ?? DateTime.now())}"
                                          : '',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Visibility(
                                  visible: adminSowAndPoController
                                          .positionDataList.isEmpty ==
                                      false,
                                  child: const CustomText(
                                    text:
                                        '*Over-Time can only be applied to approved hours\n worked, over 10 Hours.',
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 10,
                                  )),
                              SizedBox(
                                height: 0.3.h,
                              ),
                              Visibility(
                                  visible: adminSowAndPoController
                                          .positionDataList.isEmpty ==
                                      false,
                                  child: const CustomText(
                                    text:
                                        '**Scheduled Hours are not Official Worked Hours',
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 10,
                                  )),
                              SizedBox(
                                height: 0.3.h,
                              ),
                              Visibility(
                                  visible: isFromSwo == true,
                                  child: const CustomText(
                                    text: "***Showphaze doesn't cover Parking",
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 10,
                                  )),
                              SizedBox(
                                height: 2.h,
                              ),

                              Obx(() {
                                if (adminSowAndPoController
                                        .positionDataList.isEmpty &&
                                    adminSowAndPoController
                                        .positionData.isEmpty) {
                                  return CustomText(
                                    text: isFromSwo!
                                        ? "SOW is not generated".toUpperCase()
                                        : "PO is not generated".toUpperCase(),
                                    textAlign: TextAlign.center,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w400,
                                    textSize: 18,
                                  );
                                } else {
                                  // Check if controllers are initialized before rendering the table
                                  final dataList = isFromSwo!
                                      ? adminSowAndPoController.positionDataList
                                      : adminSowAndPoController.positionData;

                                  // Make sure we have controllers for each data item
                                  if (rateControllers.length !=
                                      dataList.length) {
                                    return const Center(
                                        child: CupertinoActivityIndicator(
                                            color: whiteColor, radius: 12));
                                  }
                                  return Column(children: [
                                    RawScrollbar(
                                      interactive: true,
                                      thumbVisibility: true,
                                      trackVisibility: true,
                                      radius: const Radius.circular(4.0),
                                      thumbColor: pinkColor,
                                      thickness: 6.0,
                                      minThumbLength: 24.0,
                                      trackBorderColor:
                                          Colors.white.withOpacity(0.3),
                                      trackColor: Colors.black.withOpacity(0.1),
                                      controller: isFromSwo!
                                          ? _sowScrollController
                                          : _poScrollController,
                                      child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          controller: isFromSwo!
                                              ? _sowScrollController
                                              : _poScrollController,
                                          child: isFromSwo!
                                              ? Container(
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      border: Border.all(
                                                          color: pinkColor)),
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 5),
                                                  child: DataTable(
                                                    columns: [
                                                      const DataColumn(
                                                          label: Text('Sr No',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Date',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Role',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      if (adminSowAndPoController
                                                                  .sowDetailModel
                                                                  .value
                                                                  .contractorDetails
                                                                  ?.contractorType ==
                                                              "thirdParty" ||
                                                          adminSowAndPoController
                                                                  .sowDetailModel
                                                                  .value
                                                                  .contractorDetails
                                                                  ?.contractorType ==
                                                              "outSource")
                                                        const DataColumn(
                                                            label: Text(
                                                                'Contractor',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                      const DataColumn(
                                                          label: Text('In',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Out',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Breaks',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Rate',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      if (adminSowAndPoController
                                                          .isCaliforniaEvent
                                                          .value) ...[
                                                        const DataColumn(
                                                            label: Text(
                                                                'CA Rate',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                        const DataColumn(
                                                            label: Text(
                                                                'OT Rate',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                      ],
                                                      const DataColumn(
                                                          label: Text(
                                                              'Travel Charges',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text(
                                                              'Check-In Location',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text(
                                                              'Onsite Contact',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                      const DataColumn(
                                                          label: Text('Amount',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white))),
                                                    ],
                                                    rows: [
                                                      ...adminSowAndPoController
                                                          .positionDataList
                                                          .asMap()
                                                          .entries
                                                          .map((entry) {
                                                        // Your existing row mapping code stays the same
                                                        int index = entry.key;
                                                        var model = entry.value;
                                                        num rate = 0.0;
                                                        num dailyRate = 0.0;

                                                        rate = double.tryParse(
                                                                rateControllers[
                                                                        index]
                                                                    .text) ??
                                                            model
                                                                .updatedContractorRate ??
                                                            model
                                                                .contractorRate ??
                                                            0.0;

                                                        double hours = 0;
                                                        double overT = 0;
                                                        double overF = 0;

                                                        // Check if both timeIn and timeOut are TBD

                                                        // Then modify your break calculation logic:
                                                        DateTime? break1 =
                                                            DateTime.tryParse(
                                                                model.firstBreak ??
                                                                    "");
                                                        DateTime? break1In =
                                                            DateTime.tryParse(
                                                                model.afterFirstBreakIn ??
                                                                    "");
                                                        double?
                                                            hoursDifferenceBreak1;

                                                        // 1. Check if it's "1 hour walk away", else skip
                                                        hoursDifferenceBreak1 =
                                                            hourFirstBreakSow(
                                                                model,
                                                                hoursDifferenceBreak1,
                                                                break1,
                                                                break1In);

                                                        bool hasOt = false;
                                                        if (adminSowAndPoController
                                                            .isCaliforniaEvent
                                                            .value) {
                                                          final terms =
                                                              adminSowAndPoController
                                                                  .sowDetailModel
                                                                  .value
                                                                  .eventDetails
                                                                  ?.terms;
                                                          bool isFullDay =
                                                              model.isFullDay ??
                                                                  false;
                                                          bool isHalfDay = (model
                                                                      .isHalfdayHours
                                                                      ?.value ??
                                                                  false)
                                                              ? (model.positionTerms
                                                                      ?.contractorHalfDayInc ??
                                                                  terms
                                                                      ?.contractorHalfDayInc ??
                                                                  false)
                                                              : false;
                                                          bool isHourlyRate = model
                                                                  .positionTerms
                                                                  ?.contractorHourlyRate ??
                                                              terms
                                                                  ?.contractorHourlyRate ??
                                                              false;
                                                          hasOt = _jsService
                                                              .hasOtForCaliforniaEstimate(
                                                            halfDayHours: (isFullDay &&
                                                                    !isHalfDay &&
                                                                    !isHourlyRate)
                                                                ? 0
                                                                : 5,
                                                            fullDayHours: 8,
                                                            overTimeHours: 4,
                                                            appliedRate:
                                                                rate.toDouble(),
                                                            timeIn:
                                                                model.timeIn,
                                                            timeOut:
                                                                model.timeOut,
                                                            eventTimezone:
                                                                adminSowAndPoController
                                                                    .sowDetailModel
                                                                    .value
                                                                    .eventDetails
                                                                    ?.eventTimeZone,
                                                            numberOfHours: model
                                                                .numberOfHours
                                                                ?.toDouble(),
                                                            isHalfDay:
                                                                isHalfDay,
                                                            isHourlyRate:
                                                                isHourlyRate,
                                                            firstBreak:
                                                                hoursDifferenceBreak1
                                                                        ?.toInt() ??
                                                                    0,
                                                          );
                                                        }

                                                        if (model.timeIn !=
                                                                null &&
                                                            model.timeOut !=
                                                                null) {
                                                          String timeIn = "";
                                                          String timeOut = "";
                                                          timeIn = CustomWidgets
                                                              .utcToTimezoneDateAndTime(
                                                                  model.timeIn ??
                                                                      "",
                                                                  adminSowAndPoController
                                                                          .sowDetailModel
                                                                          .value
                                                                          .eventDetails
                                                                          ?.eventTimeZone ??
                                                                      "");

                                                          timeOut = CustomWidgets.utcToTimezoneDateAndTime(
                                                              model.timeOut ??
                                                                  "",
                                                              adminSowAndPoController
                                                                      .sowDetailModel
                                                                      .value
                                                                      .eventDetails
                                                                      ?.eventTimeZone ??
                                                                  "");

                                                          final timeDiffData =
                                                              getDifferenceInHours(
                                                            timeIn ?? "",
                                                            timeOut ?? "",
                                                            model.selectOption ??
                                                                "",
                                                            terms: adminSowAndPoController
                                                                .sowDetailModel
                                                                .value
                                                                .eventDetails
                                                                ?.terms,
                                                          );
                                                          if (model.timeIn ==
                                                                  "TBD" &&
                                                              model.timeOut ==
                                                                  "TBD") {
                                                            hours = model
                                                                    .numberOfHours
                                                                    ?.toDouble() ??
                                                                0;
                                                          } else {
                                                            hours = timeDiffData[
                                                                    'timeDiff'] ??
                                                                0;
                                                          }

                                                          overT = timeDiffData[
                                                              'overtime'];
                                                          overF = timeDiffData[
                                                              'overtimeHalfDay'];
                                                        }
                                                        double estimate = 0.0;
                                                        double
                                                            travelDaysPayable =
                                                            getTravelDaysPay(
                                                                model,
                                                                rate.toDouble(),
                                                                hours,
                                                                overT,
                                                                overF,
                                                                hoursDifferenceBreak1);
                                                        if (adminSowAndPoController
                                                            .isCaliforniaEvent
                                                            .value) {
                                                          estimate = calculateCaliforniaEstimateSow(
                                                              model,
                                                              model.californiaContractorRate ??
                                                                  0,
                                                              hours,
                                                              overT,
                                                              overF,
                                                              hoursDifferenceBreak1);
                                                        } else {
                                                          estimate =
                                                              calculateEstimateSow(
                                                                  model,
                                                                  rate.toDouble(),
                                                                  hours,
                                                                  overT,
                                                                  overF,
                                                                  hoursDifferenceBreak1);
                                                        }

                                                        return DataRow(
                                                          cells: [
                                                            DataCell(Text(
                                                                '${index + 1}', // Sr No starting from 1
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.startDate !=
                                                                        null
                                                                    ? DateFormat(
                                                                            'E MM/dd/yyyy')
                                                                        .format(DateTime.tryParse(model.startDate!) ??
                                                                            DateTime
                                                                                .now())
                                                                    : "",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(
                                                              Row(
                                                                children: [
                                                                  Text(
                                                                    "${model.positionName ?? ""}"
                                                                    "${model.positionOrder != null && model.positionOrder != "0" ? " -${model.positionOrder}" : ""}",
                                                                    // () {
                                                                    //   // Count occurrences of same position on same date
                                                                    //   int count =
                                                                    //       0;
                                                                    //   // int currentIndex =
                                                                    //   //     0;
                                                                    //   for (int i =
                                                                    //           0;
                                                                    //       i < adminSowAndPoController.positionDataList.length;
                                                                    //       i++) {
                                                                    //     var item =
                                                                    //         adminSowAndPoController.positionDataList[i];
                                                                    //     if (item.startDate == model.startDate &&
                                                                    //         item.positionName ==
                                                                    //             model.positionName) {
                                                                    //       count++;
                                                                    //       // if (item.sId ==
                                                                    //       //     model.sId) {
                                                                    //       //   currentIndex =
                                                                    //       //       count;
                                                                    //       // }
                                                                    //     }
                                                                    //   }
                                                                    //   // Add suffix if there are duplicates
                                                                    //   if (count >
                                                                    //       1) {
                                                                    //     return '${model.positionName ?? '-'} -${model.positionOrder} ';
                                                                    //   }
                                                                    //   return model
                                                                    //           .positionName ??
                                                                    //       '-';
                                                                    // }(),
                                                                    style: const TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  if (model
                                                                          .traveldayDetails !=
                                                                      null)
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          right:
                                                                              4,
                                                                          bottom:
                                                                              4),
                                                                      child:
                                                                          InkWell(
                                                                        onTap:
                                                                            () async {
                                                                          final travelDayController =
                                                                              Get.put(TravelDayController());
                                                                          Get
                                                                              .toNamed(
                                                                            Routes.travelDayScreen,
                                                                            arguments: {
                                                                              'eventId': adminSowAndPoController.eventId.value,
                                                                              'positionId': model.sId,
                                                                              'positionName': model.positionName,
                                                                              'contractorName': model.contractorName,
                                                                              'positionStartDate': DateTime.tryParse(model.startDate ?? ''),
                                                                              'traveldayDetails': {
                                                                                'travelDayType': model.traveldayDetails!.travelDayType,
                                                                                'numberOfDays': model.traveldayDetails!.numberOfDays,
                                                                                'note': model.traveldayDetails!.note,
                                                                                'travelDetails': model.traveldayDetails!.travelDetails
                                                                                    ?.map((e) => {
                                                                                          'date': e.date,
                                                                                          'rate': e.rate,
                                                                                          'customRateValue': e.customRateValue,
                                                                                          'chargesAppliesTo': e.chargesAppliesTo,
                                                                                          'customRateType': e.customRateType,
                                                                                        })
                                                                                    .toList(),
                                                                              },
                                                                              'isEditMode': true,
                                                                            },
                                                                          )?.then(
                                                                              (_) {
                                                                            if (travelDayController.isDataModified.value) {
                                                                              travelDayController.isDataModified.value = false; // Reset flag
                                                                              adminSowAndPoController.hitSowDetailApi(assignedContractor);
                                                                              Get.find<AdminApprovedEventAndPositionsController>().fetchSessionPositions(eventIds: adminSowAndPoController.eventId.value ?? '');
                                                                              // hitGetSessionPositions(); // Refresh the list
                                                                            }
                                                                          });
                                                                        },
                                                                        child: Image(
                                                                            image:
                                                                                const AssetImage("assets/images/calendar_aeroplane.png"),
                                                                            height: 3.h,
                                                                            color: whiteColor),
                                                                      ),
                                                                    ),
                                                                  SizedBox(
                                                                    width:
                                                                        1.0.h,
                                                                  ),
                                                                  if (PositionBadgeHelper
                                                                      .shouldShowFullDayBadge(
                                                                    isFullDay:
                                                                        model.isFullDay ??
                                                                            false,
                                                                    isHalfDay: (model.isHalfdayHours?.value ??
                                                                            false)
                                                                        ? (model.positionTerms?.contractorHalfDayInc ??
                                                                            adminSowAndPoController.sowDetailModel.value.eventDetails!.terms?.contractorHalfDayInc ??
                                                                            false)
                                                                        : false,

                                                                    isHourlyRate: (model
                                                                            .positionTerms
                                                                            ?.contractorHourlyRate ??
                                                                        adminSowAndPoController
                                                                            .sowDetailModel
                                                                            .value
                                                                            .eventDetails!
                                                                            .terms
                                                                            ?.contractorHourlyRate ??
                                                                        false),

                                                                    // model: model,
                                                                    // terms: adminSowAndPoController
                                                                    //     .sowDetailModel
                                                                    //     .value
                                                                    //     .eventDetails
                                                                    //     ?.terms,
                                                                  ))
                                                                    PositionBadgeHelper
                                                                        .fullDayBadge(
                                                                            context),
                                                                ],
                                                              ),
                                                            ),
                                                            if (adminSowAndPoController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .contractorDetails
                                                                        ?.contractorType ==
                                                                    "thirdParty" ||
                                                                adminSowAndPoController
                                                                        .sowDetailModel
                                                                        .value
                                                                        .contractorDetails
                                                                        ?.contractorType ==
                                                                    "outSource")
                                                              DataCell(Text(
                                                                  model.contractorName ??
                                                                      '-',
                                                                  style: const TextStyle(
                                                                      color: Colors
                                                                          .white))),
                                                            DataCell(Text(
                                                              model.timeIn !=
                                                                      null
                                                                  ? (model.timeIn ==
                                                                          "TBD"
                                                                      ? "TBD(${model.numberOfHours} ${(model.numberOfHours != null && model.numberOfHours!.toInt() > 1) ? "Hours" : "Hour"})"
                                                                      : CustomWidgets.utcToTimezone(
                                                                          model.timeIn ??
                                                                              "",
                                                                          sowDetailModel.eventDetails?.eventTimeZone ??
                                                                              "UTC"))
                                                                  : "-",
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                            )),
                                                            DataCell(Text(
                                                              model.timeOut != null
                                                                  ? (model.timeOut ==
                                                                          "TBD"
                                                                      ? "TBD(${model.numberOfHours} ${(model.numberOfHours != null && model.numberOfHours!.toInt() > 1) ? "Hours" : "Hour"})"
                                                                      : CustomWidgets.utcToTimezone(
                                                                          model.timeOut ??
                                                                              "",
                                                                          sowDetailModel.eventDetails?.eventTimeZone ??
                                                                              "UTC"))
                                                                  : "-",
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                            )),
                                                            DataCell(Text(
                                                              (hoursDifferenceBreak1 !=
                                                                      null)
                                                                  ? "${hoursDifferenceBreak1?.toStringAsFixed(0)} Hour Break"
                                                                  : "-",
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                            )),
                                                            DataCell(
                                                              Container(
                                                                width: 8.h,
                                                                margin: const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        6),
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical:
                                                                        6),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  border: Border.all(
                                                                      color: Colors
                                                                          .white),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                child: Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .center,
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  children: [
                                                                    const Text(
                                                                        "\$",
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white)),
                                                                    const SizedBox(
                                                                        width:
                                                                            5),
                                                                    Expanded(
                                                                      child: isFromFreelance!
                                                                          ? Text(
                                                                              rate.toStringAsFixed(2),
                                                                              style: const TextStyle(color: Colors.white, fontSize: 14),
                                                                            )
                                                                          : TextFormField(
                                                                              controller: rateControllers[index],
                                                                              maxLines: 1,
                                                                              style: const TextStyle(color: Colors.white, fontSize: 14),
                                                                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                                              textInputAction: TextInputAction.done,
                                                                              // inputFormatters: [
                                                                              //   FilteringTextInputFormatter.allow(
                                                                              //       RegExp(r'^\d*\.?\d*')),
                                                                              // ],
                                                                              decoration: InputDecoration(
                                                                                border: InputBorder.none,
                                                                                contentPadding: EdgeInsets.zero,
                                                                                isDense: true,
                                                                                hintText: rate.toStringAsFixed(2),
                                                                                hintStyle: const TextStyle(color: Colors.white, fontSize: 14),
                                                                              ),
                                                                              onChanged: (value) {
                                                                                if (value.isNotEmpty) {
                                                                                  final double newRate = double.tryParse(value) ?? 0.0;

                                                                                  // Update local CA rate if California event
                                                                                  if (adminSowAndPoController.isCaliforniaEvent.value) {
                                                                                    updateCaliforniaRateLocally(model, newRate);
                                                                                  }
                                                                                }
                                                                                // Trigger rebuild to update amount
                                                                                setState(() {});
                                                                              },
                                                                              onFieldSubmitted: (value) {
                                                                                if (value.isNotEmpty) {
                                                                                  final double newRate = double.tryParse(value) ?? 0.0;

                                                                                  // Update CA rate locally for California events
                                                                                  if (adminSowAndPoController.isCaliforniaEvent.value) {
                                                                                    updateCaliforniaRateLocally(model, newRate);
                                                                                  }

                                                                                  // Update contractor rate in controller
                                                                                  adminSowAndPoController.updateContractorRate(model.sId!, newRate);

                                                                                  // Trigger rebuild
                                                                                  setState(() {});
                                                                                }
                                                                              },
                                                                            ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                            if (adminSowAndPoController
                                                                .isCaliforniaEvent
                                                                .value) ...[
                                                              DataCell(Text(
                                                                  "\$${(model.californiaContractorRate ?? 0).toStringAsFixed(2)}",
                                                                  style: const TextStyle(
                                                                      color: Colors
                                                                          .white))),
                                                              DataCell(Text(
                                                                  hasOt
                                                                      ? "\$${(model.californiaContractorRate ?? 0 * 1.5).toStringAsFixed(2)}"
                                                                      : "N/A",
                                                                  style: const TextStyle(
                                                                      color: Colors
                                                                          .white))),
                                                            ],
                                                            DataCell(Text(
                                                                '\$${travelDaysPayable.toStringAsFixed(2)}',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.meetingLocation ??
                                                                    '-',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.sessionContactPoint ??
                                                                    'N/A',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                "\$${estimate.toStringAsFixed(2)}",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                          ],
                                                        );
                                                      }),
                                                      DataRow(
                                                        cells: [
                                                          const DataCell(Text(
                                                              '')), // Sr No
                                                          const DataCell(
                                                              Text('')), // Date
                                                          const DataCell(
                                                              Text('')), // Role
                                                          if (adminSowAndPoController
                                                                      .sowDetailModel
                                                                      .value
                                                                      .contractorDetails
                                                                      ?.contractorType ==
                                                                  "thirdParty" ||
                                                              adminSowAndPoController
                                                                      .sowDetailModel
                                                                      .value
                                                                      .contractorDetails
                                                                      ?.contractorType ==
                                                                  "outSource")
                                                            const DataCell(Text(
                                                                '')), // Role
                                                          const DataCell(
                                                              Text('')), // In
                                                          const DataCell(
                                                              Text('')), // Out
                                                          const DataCell(Text(
                                                              '')), // Breaks
                                                          const DataCell(Text(
                                                              '')), // Rate column
                                                          if (adminSowAndPoController
                                                              .isCaliforniaEvent
                                                              .value) ...[
                                                            const DataCell(Text(
                                                                '')), // CA Rate column
                                                            const DataCell(Text(
                                                                '')), // OT Rate column
                                                          ],
                                                          const DataCell(
                                                              Text('')),
                                                          const DataCell(Text(
                                                              '')), // Check-In Location
                                                          const DataCell(Text(
                                                              'Grand Total',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold))),
                                                          DataCell(Text(
                                                              "\$${grandTotalSOW().toStringAsFixed(2)}",
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold))), // Amount
                                                        ],
                                                      ),
                                                    ],
                                                    headingRowColor:
                                                        WidgetStateProperty.all(
                                                            Colors.black),
                                                    dataRowColor:
                                                        WidgetStateProperty.all(
                                                            Colors.black),
                                                    headingRowHeight: 50.0,
                                                    dataRowHeight: 50.0,
                                                    border: TableBorder(
                                                        horizontalInside:
                                                            const BorderSide(
                                                                color:
                                                                    pinkColor),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10)),
                                                    columnSpacing: 24.0,
                                                  ),
                                                )
                                              : buildPoTable(groupedAmounts)),
                                    ),
                                    const CustomText(
                                      text: "Scroll right to see more",
                                      textColor: whiteColor,
                                      textSize: 10,
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(
                                      height: 0.5.h,
                                    ),
                                  ]);
                                }
                              }),
                              SizedBox(
                                height: 2.h,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(5)),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: CustomText(
                                      text: 'Payment Schedule',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                    Expanded(
                                        child: CustomText(
                                      text:
                                          'Expect payment as early as fourteen (14) days and up to thirty (30) days from the date the PO is approved.',
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    )),
                                  ],
                                ),
                              ),
                              if (adminSowAndPoController
                                      .isCaliforniaEvent.value ||
                                  (sowDetailModel.eventDetails?.eventState ==
                                          "CA" ||
                                      sowDetailModel.eventDetails?.eventState ==
                                          "California"))
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: const Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: CustomText(
                                        text: 'California Compliance Notice:',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                      Expanded(
                                          child: CustomText(
                                        text:
                                            'Services performed in California will be engaged and paid in compliance with California labor laws. Where applicable, individuals will be classified as W-2 employees and paid on a biweekly payroll schedule.',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w500,
                                        textSize: 10,
                                      )),
                                    ],
                                  ),
                                ),
                              if (adminSowAndPoController.sowDetailModel.value
                                          .contractorDetails?.isGustoApproved !=
                                      true &&
                                  (isFromSwo == true))
                                const CustomText(
                                  text:
                                      "This statement of work is only valid once you have been fully onboarded in HR. Please complete that process as soon as possible to secure this offer.",
                                  textColor: greenColor,
                                  textSize: 10,
                                  textAlign: TextAlign.center,
                                ),
                              SizedBox(
                                height: 2.h,
                              ),
                              // for (var data in scheduleController.positionData)
                              if (!isFromSwo!)
                                reimbursementList(adminSowAndPoController
                                    .sowDetailModel.value),
                              SizedBox(
                                height: 2.h,
                              ),
                              if (!isFromSwo!)
                                Obx(() => (adminSowAndPoController
                                            .isPOAccepted.value &&
                                        adminSowAndPoController
                                            .isPoAutoAccepted.value)
                                    ? const CustomText(
                                        text:
                                            "Purchase Order/TimeSheet is auto accepted",
                                        textColor: greenColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w600,
                                      )
                                    : (adminSowAndPoController
                                            .isPOAccepted.value)
                                        ? const CustomText(
                                            text:
                                                "Purchase Order/TimeSheet is accepted by the contractor",
                                            textColor: greenColor,
                                            textSize: 12,
                                            fontWeight: FontWeight.w600,
                                          )
                                        : (adminSowAndPoController
                                                .isPORejected.value)
                                            ? const CustomText(
                                                text:
                                                    "Purchase Order/TimeSheet is rejected by the contractor",
                                                textColor: redColor,
                                                textSize: 12,
                                                fontWeight: FontWeight.w600,
                                              )
                                            : (adminSowAndPoController
                                                    .isPORegenerated.value)
                                                ? const CustomText(
                                                    text:
                                                        "Purchase Order/TimeSheet is regenerated",
                                                    textColor: whiteColor,
                                                    textSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  )
                                                : const SizedBox.shrink()),

                              if (!isFromSwo!)
                                SizedBox(
                                  height: 2.h,
                                ),

                              // generate pdf button
                              Row(
                                children: [
                                  if (isFromSwo!)
                                    Expanded(
                                        child: CustomButton(
                                            onTap: () async {
                                              if (assignedContractor == null ||
                                                  assignedContractor!.isEmpty) {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        "No contractor assigned");
                                                return;
                                              }

                                              try {
                                                // Prepare all updates
                                                List<Map<String, dynamic>>
                                                    sessionUpdates = [];
                                                List<Map<String, dynamic>>
                                                    positions = [];

                                                for (int i = 0;
                                                    i <
                                                        adminSowAndPoController
                                                            .positionDataList
                                                            .length;
                                                    i++) {
                                                  var model =
                                                      adminSowAndPoController
                                                          .positionDataList[i];

                                                  // Parse rate
                                                  num enteredRate = 0.0;
                                                  if (rateControllers[i]
                                                      .text
                                                      .isNotEmpty) {
                                                    try {
                                                      enteredRate =
                                                          double.parse(
                                                              rateControllers[i]
                                                                  .text);
                                                    } catch (e) {
                                                      CustomWidgets.errorSnackBar(
                                                          content:
                                                              "Invalid rate at position ${i + 1}");
                                                      return;
                                                    }
                                                  } else {
                                                    enteredRate = model
                                                            .updatedContractorRate ??
                                                        model.contractorRate ??
                                                        0.0;
                                                  }

                                                  // Calculate breaks
                                                  double? hoursDifferenceBreak1;

                                                  DateTime? break1 =
                                                      DateTime.tryParse(
                                                          model.firstBreak ??
                                                              "");
                                                  DateTime? break1In =
                                                      DateTime.tryParse(model
                                                              .afterFirstBreakIn ??
                                                          "");

                                                  hoursDifferenceBreak1 =
                                                      hourFirstBreakSow(
                                                          model,
                                                          hoursDifferenceBreak1,
                                                          break1,
                                                          break1In);

                                                  // if (break1 != null &&
                                                  //     break1In != null) {
                                                  //   int differencebreak1 =
                                                  //       break1In
                                                  //           .difference(break1)
                                                  //           .inMilliseconds;
                                                  //   int absoluteDifference1 =
                                                  //       differencebreak1.abs();
                                                  //   hoursDifferenceBreak1 =
                                                  //       absoluteDifference1 /
                                                  //           (1000 * 60 * 60);
                                                  // }

                                                  // Calculate hours and overtime
                                                  double hours = 0;
                                                  double overT = 0;
                                                  double overF = 0;

                                                  if (model.timeIn != null &&
                                                      model.timeOut != null) {
                                                    String timeIn = CustomWidgets
                                                        .utcToTimezoneDateAndTime(
                                                            model.timeIn!,
                                                            adminSowAndPoController
                                                                .sowDetailModel
                                                                .value
                                                                .eventDetails!
                                                                .eventTimeZone!);

                                                    String timeOut = CustomWidgets
                                                        .utcToTimezoneDateAndTime(
                                                            model.timeOut!,
                                                            adminSowAndPoController
                                                                .sowDetailModel
                                                                .value
                                                                .eventDetails!
                                                                .eventTimeZone!);

                                                    final timeDiffData =
                                                        getDifferenceInHours(
                                                      timeIn,
                                                      timeOut,
                                                      model.selectOption ?? "",
                                                      terms:
                                                          adminSowAndPoController
                                                              .sowDetailModel
                                                              .value
                                                              .eventDetails
                                                              ?.terms!,
                                                    );

                                                    if (model.timeIn == "TBD" &&
                                                        model.timeOut ==
                                                            "TBD") {
                                                      hours = model
                                                              .numberOfHours
                                                              ?.toDouble() ??
                                                          0;
                                                    } else {
                                                      hours = timeDiffData[
                                                              'timeDiff'] ??
                                                          0;
                                                    }

                                                    overT = timeDiffData[
                                                            'overtime'] ??
                                                        0;
                                                    overF = timeDiffData[
                                                            'overtimeHalfDay'] ??
                                                        0;
                                                  }

                                                  // Calculate estimate based on event type
                                                  double estimate = 0.0;

                                                  if (adminSowAndPoController
                                                      .isCaliforniaEvent
                                                      .value) {
                                                    // For California events
                                                    num californiaRate = model
                                                            .californiaContractorRate ??
                                                        enteredRate;

                                                    // If California rate needs updating based on entered rate
                                                    if (rateControllers[i]
                                                        .text
                                                        .isNotEmpty) {
                                                      updateCaliforniaRateLocally(
                                                          model,
                                                          enteredRate
                                                              .toDouble());
                                                      californiaRate = model
                                                          .californiaContractorRate!;
                                                    }

                                                    estimate =
                                                        calculateCaliforniaEstimateSow(
                                                            model,
                                                            californiaRate,
                                                            hours,
                                                            overT,
                                                            overF,
                                                            hoursDifferenceBreak1);
                                                  } else {
                                                    // For non-California events
                                                    estimate =
                                                        calculateEstimateSow(
                                                            model,
                                                            enteredRate
                                                                .toDouble(),
                                                            hours,
                                                            overT,
                                                            overF,
                                                            hoursDifferenceBreak1);
                                                  }

                                                  // Prepare update data
                                                  if (model.sessionId != null) {
                                                    Map<String, dynamic>
                                                        updateData = {
                                                      "sessionId":
                                                          model.sessionId,
                                                      "positionId": model.sId,
                                                      "updatedContractorRate":
                                                          enteredRate
                                                              .toStringAsFixed(
                                                                  2),
                                                      "totalAmount": estimate
                                                          .toStringAsFixed(2),
                                                    };

                                                    // Add California rate if applicable
                                                    if (adminSowAndPoController
                                                        .isCaliforniaEvent
                                                        .value) {
                                                      updateData[
                                                              "californiaContractorRate"] =
                                                          (model.californiaContractorRate ??
                                                                  enteredRate)
                                                              .toStringAsFixed(
                                                                  2);
                                                    }

                                                    sessionUpdates
                                                        .add(updateData);
                                                  }

                                                  positions.add({
                                                    "id": model.sId,
                                                    "totalSowAmount": estimate
                                                        .toStringAsFixed(2),
                                                  });
                                                }

                                                // Step 1: Generate PO
                                                await generateSow();

                                                // Step 2: Update all session rates and send email
                                                if (!isFromFreelance!) {
                                                  await adminSowAndPoController
                                                      .hitUpdateAllSessionRatesApi(
                                                    sessionUpdates:
                                                        sessionUpdates,
                                                    assignedContractor:
                                                        assignedContractor!,
                                                  );
                                                }

                                                // Step 3: Send SOW page URL
                                                await adminSowAndPoController
                                                    .hitSendSOWPageUrlApi(
                                                  contractorId:
                                                      assignedContractor ?? "",
                                                  eventID:
                                                      adminSowAndPoController
                                                          .eventId.value,
                                                  positions: positions,
                                                );

                                                if (isFromFreelance!) {
                                                  await Get.find<
                                                          FreelanceEventsController>()
                                                      .getSessionPositionDetails(
                                                          adminSowAndPoController
                                                              .sessionId.value);
                                                } else {
                                                  await Get.find<
                                                          AdminApprovedEventAndPositionsController>()
                                                      .fetchSessionPositions(
                                                          eventIds:
                                                              adminSowAndPoController
                                                                      .eventId
                                                                      .value ??
                                                                  '');
                                                }
                                                // Get.find<
                                                //         AdminApprovedEventAndPositionsController>()
                                                //     .updateAppliedContractorRate(
                                                //   index,
                                                //   effectiveAppliedContractorRate,
                                                //   adminSowAndPoController.sessionId.value,
                                                // );
                                                // Get.find<AdminApprovedEventAndPositionsController>()
                                                //         .sessionId
                                                //         .value =
                                                //     adminSowAndPoController
                                                //         .sessionId.value;
                                              } catch (e) {
                                                print(
                                                    "Error in save and send: $e");
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        "Failed to save and send: ${e.toString()}");
                                              }
                                            },
                                            color: pinkColor,
                                            title: "Save And Send Email")),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Expanded(
                                    child: _isLoading
                                        ? const CupertinoActivityIndicator(
                                            color: whiteColor, radius: 12)
                                        : CustomButton(
                                            title: "Generate PDF",
                                            color: pinkColor,
                                            onTap: () {
                                              isFromSwo!
                                                  ? generatePdfSOW()
                                                  : generatePdfPO();
                                            },
                                          ),
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  if (!isFromSwo!)
                                    Obx(() {
                                      if (adminSowAndPoController
                                              .isPoLinkSend.value ==
                                          false) {
                                        return const SizedBox.shrink();
                                      }
                                      bool showRegenerate =
                                          adminSowAndPoController
                                              .isPORejected.value;
                                      if (!showRegenerate) {
                                        for (var pos in adminSowAndPoController
                                            .positionData) {
                                          if ((pos.isContractorChanged ??
                                                  false) ||
                                              (pos.isShiftEditedAfterPOSent ??
                                                  false)) {
                                            showRegenerate = true;
                                            break;
                                          }
                                        }
                                      }
                                      return showRegenerate
                                          ? Expanded(
                                              child: CustomButton(
                                                title: "Regenerate",
                                                color: pinkColor,
                                                onTap: () async {
                                                  CustomWidgets.showLoader();
                                                  await adminSowAndPoController
                                                      .hitReGeneratePOApi(
                                                          eventID:
                                                              adminSowAndPoController
                                                                  .eventId
                                                                  .value,
                                                          contractorId:
                                                              assignedContractor!);
                                                  await Get.find<
                                                          AdminApprovedEventAndPositionsController>()
                                                      .fetchSessionPositions(
                                                          eventIds:
                                                              adminSowAndPoController
                                                                      .eventId
                                                                      .value ??
                                                                  '');
                                                  CustomWidgets.hideLoader();
                                                },
                                              ),
                                            )
                                          : const SizedBox.shrink();
                                    }),
                                  if (!isFromSwo!)
                                    Obx(() => adminSowAndPoController
                                                .isPoLinkSend.value ==
                                            false
                                        ? Expanded(
                                            child: CustomButton(
                                              title: "Save",
                                              color: pinkColor,
                                              onTap: () async {
                                                // Build the complete PO data payload
                                                final eventId =
                                                    adminSowAndPoController
                                                        .eventId.value;
                                                final contractorId =
                                                    assignedContractor!;

                                                // Group positions by session
                                                final Map<
                                                        String,
                                                        List<
                                                            Map<String,
                                                                dynamic>>>
                                                    positionsBySession = {};

                                                // First pass to organize positions by sessionId
                                                for (var model
                                                    in adminSowAndPoController
                                                        .positionData) {
                                                  final sessionId =
                                                      model.sessionId!;
                                                  if (!positionsBySession
                                                      .containsKey(sessionId)) {
                                                    positionsBySession[
                                                        sessionId] = [];
                                                  }

                                                  // Check if position is split (client/contractor terms different)
                                                  bool isSplit =
                                                      isClientAndConPosTermsDifferent(
                                                    pos: model,
                                                    isCalifornia:
                                                        adminSowAndPoController
                                                                .sowDetailModel
                                                                .value
                                                                .eventDetails
                                                                ?.terms
                                                                ?.californiaContractorPO_SOW ??
                                                            false,
                                                  );

                                                  // Calculate position totals using the same method as the table
                                                  final positionTotal =
                                                      _calculatePositionTotal(
                                                    model,
                                                    adminSowAndPoController
                                                            .sowDetailModel
                                                            .value
                                                            .eventDetails
                                                            ?.eventTimeZone ??
                                                        "UTC",
                                                    adminSowAndPoController
                                                        .sowDetailModel
                                                        .value
                                                        .eventDetails
                                                        ?.terms,
                                                  );

                                                  // Extract calculated values
                                                  final double ftHours =
                                                      positionTotal['ftHour'] ??
                                                          0.0;
                                                  final double otHours =
                                                      positionTotal['otHour'] ??
                                                          0.0;
                                                  final double dtHours =
                                                      positionTotal[
                                                              'dtHours'] ??
                                                          0.0;
                                                  final double motHours =
                                                      positionTotal[
                                                              'motHours'] ??
                                                          0.0;
                                                  final double estimate =
                                                      positionTotal[
                                                              'estimate'] ??
                                                          0.0;

                                                  // Determine the base rate using the same logic as the table
                                                  final double baseRate;
                                                  if (adminSowAndPoController
                                                      .isCaliforniaEvent
                                                      .value) {
                                                    // For California, use californiaContractorRate
                                                    baseRate = model
                                                            .californiaContractorRate
                                                            ?.toDouble() ??
                                                        model
                                                            .updatedContractorRate
                                                            ?.toDouble() ??
                                                        model.contractorRate
                                                            ?.toDouble() ??
                                                        0.0;
                                                  } else {
                                                    // For non-California, use regular rate
                                                    baseRate = model
                                                            .updatedContractorRate
                                                            ?.toDouble() ??
                                                        model.contractorRate
                                                            ?.toDouble() ??
                                                        0.0;
                                                  }

                                                  // Calculate rates based on the correct base rate
                                                  final double motRate =
                                                      baseRate * 0.5;
                                                  final double otRate =
                                                      baseRate * 1.5;
                                                  final double dtRate =
                                                      baseRate * 2.0;

                                                  // Handle meal penalty hours based on split status
                                                  double mealPenaltyHours = 0.0;
                                                  String mealPenalty = "No";
                                                  if (isSplit) {
                                                    mealPenaltyHours =
                                                        double.tryParse(model
                                                                    .contractorMealPenaltyHours ??
                                                                model
                                                                    .mealPenaltyHours ??
                                                                "0") ??
                                                            0.0;
                                                    mealPenalty = model
                                                            .contractorMealPenalty ??
                                                        model.mealPenalty ??
                                                        "No";
                                                  } else {
                                                    mealPenaltyHours =
                                                        double.tryParse(model
                                                                    .mealPenaltyHours ??
                                                                "0") ??
                                                            0.0;
                                                    mealPenalty =
                                                        model.mealPenalty ??
                                                            "No";
                                                  }

                                                  // Build position data with all required fields
                                                  final positionData = {
                                                    "id": model.sId,
                                                    "positionId":
                                                        model.positionId,
                                                    "assignedContractor": model
                                                        .assignedContractor,
                                                    "assignedBy":
                                                        model.assignedBy,
                                                    "outSourceContractorId": model
                                                        .outSourceContractorId,
                                                    "positionTermsId":
                                                        model.positionTermsId,
                                                    "latestPODocId":
                                                        model.latestPODocId,
                                                    // "traveldayId": model
                                                    //     .traveldayId, // Added
                                                    "positionName":
                                                        model.positionName,
                                                    "positionOrder":
                                                        model.positionOrder,
                                                    "startDate":
                                                        model.startDate,
                                                    "timeIn": model.timeIn,
                                                    "timeOut": model.timeOut,
                                                    "quantity":
                                                        model.quantity ?? 1,
                                                    "complexity":
                                                        model.complexity,
                                                    "selectOption":
                                                        model.selectOption,
                                                    "attire":
                                                        model.attire ?? "",
                                                    "notes": model.notes ?? "",

                                                    // Use appropriate actual times based on split status
                                                    "actualStart": isSplit
                                                        ? (model.contractorActualStart ??
                                                            model.actualStart)
                                                        : model.actualStart,
                                                    "actualEnd": isSplit
                                                        ? (model.contractorActualEnd ??
                                                            model.actualEnd)
                                                        : model.actualEnd,
                                                    "firstBreak": isSplit
                                                        ? (model.contractorFirstBreak ??
                                                            model.firstBreak)
                                                        : model.firstBreak,
                                                    "afterFirstBreakIn": isSplit
                                                        ? (model.contractorAfterFirstBreakIn ??
                                                            model
                                                                .afterFirstBreakIn)
                                                        : model
                                                            .afterFirstBreakIn,
                                                    "secondBreak": isSplit
                                                        ? (model.contractorSecondBreak ??
                                                            model.secondBreak)
                                                        : model.secondBreak,
                                                    "afterSecondBreakIn": isSplit
                                                        ? (model.contractorAfterSecondBreakIn ??
                                                            model
                                                                .afterSecondBreakIn)
                                                        : model
                                                            .afterSecondBreakIn,
                                                    "oT": isSplit
                                                        ? (model.contractorOT ??
                                                            model.oT)
                                                        : model.oT,
                                                    "dT": isSplit
                                                        ? (model.contractorDT ??
                                                            model.dT)
                                                        : model.dT,
                                                    "actualMidnightOT": isSplit
                                                        ? (model.contractorActualMidnightOT ??
                                                            model
                                                                .actualMidnightOT)
                                                        : model
                                                            .actualMidnightOT,

                                                    "positionDescription": model
                                                            .positionDescription ??
                                                        "",
                                                    "positionBrief":
                                                        model.positionBrief ??
                                                            "",
                                                    "equipmentRequired": model
                                                            .equipmentRequired ??
                                                        [],
                                                    "tag": model.tag ?? [],
                                                    "defaultRate":
                                                        model.defaultRate ??
                                                            0.0,
                                                    "contractorRate":
                                                        baseRate, // Use calculated base rate
                                                    "estimateAppliedRate": model
                                                        .estimateAppliedRate, // Added
                                                    "updatedContractorRate": model
                                                        .updatedContractorRate,
                                                    "isPoAccepted":
                                                        model.isPoAccepted ??
                                                            false,
                                                    "isPoRejected":
                                                        model.isPoRejected ??
                                                            false,
                                                    "isPoLinkSend":
                                                        model.isPoLinkSend ??
                                                            false,
                                                    "isSowLinkSend":
                                                        model.isSowLinkSend ??
                                                            false,
                                                    "isPORegenerated":
                                                        model.isPORegenerated ??
                                                            false,
                                                    "PoReGenStatus":
                                                        model.PoReGenStatus ??
                                                            "Pending",
                                                    "POReGenCount":
                                                        model.POReGenCount ?? 0,
                                                    "reImbursement":
                                                        model.reImbursement ??
                                                            [],
                                                    "reportedIssues":
                                                        model.reportedIssues ??
                                                            [],
                                                    "isPoAutoAccepted": model
                                                            .isPoAutoAccepted ??
                                                        false,
                                                    "mealPenaltyHours":
                                                        mealPenaltyHours
                                                            .toString(),
                                                    "mealPenalty": mealPenalty,
                                                    "numberOfHours":
                                                        model.numberOfHours,
                                                    "isPoDeduct":
                                                        adminSowAndPoController
                                                            .isPoDeducted.value,
                                                    "isHalfdayHours": model
                                                            .isHalfdayHours
                                                            ?.value ??
                                                        false,
                                                    "isHalfDayManualOverride":
                                                        model.isHalfDayManualOverride ??
                                                            false,
                                                    "isCaliforniaPositionDailyRate":
                                                        model.isCaliforniaPositionDailyRate ??
                                                            false,
                                                    "californiaContractorRate":
                                                        adminSowAndPoController
                                                                .isCaliforniaEvent
                                                                .value
                                                            ? model
                                                                .californiaContractorRate
                                                            : null,

                                                    // Add contractor-specific fields
                                                    "contractorActualStart": model
                                                        .contractorActualStart,
                                                    "contractorActualEnd": model
                                                        .contractorActualEnd,
                                                    "contractorFirstBreak": model
                                                        .contractorFirstBreak,
                                                    "contractorAfterFirstBreakIn":
                                                        model
                                                            .contractorAfterFirstBreakIn,
                                                    "contractorSecondBreak": model
                                                        .contractorSecondBreak,
                                                    "contractorAfterSecondBreakIn":
                                                        model
                                                            .contractorAfterSecondBreakIn,
                                                    "contractorOT":
                                                        model.contractorOT ??
                                                            "0",
                                                    "contractorDT":
                                                        model.contractorDT ??
                                                            "0",
                                                    "contractorActualMidnightOT":
                                                        model.contractorActualMidnightOT ??
                                                            "0",
                                                    "contractorMealPenalty":
                                                        model.contractorMealPenalty ??
                                                            "No",
                                                    "contractorMealPenaltyHours":
                                                        model.contractorMealPenaltyHours ??
                                                            "0",

                                                    "contractorName":
                                                        model.contractorName ??
                                                            "",
                                                    "preferredName":
                                                        model.preferredName,
                                                    "sessionId":
                                                        model.sessionId,
                                                    "sessionName":
                                                        model.sessionName,
                                                    "sessionStart":
                                                        model.sessionStart,
                                                    "sessionEnd":
                                                        model.sessionEnd,
                                                    "sessionContactPoint": model
                                                        .sessionContactPoint,
                                                    "meetingLocation":
                                                        model.meetingLocation,
                                                    "mobile":
                                                        (model.mobile ?? "")
                                                            .replaceAll("-", "")
                                                            .trim(),
                                                    "_id": model.sId,

                                                    // Use calculated values from positionTotal
                                                    "hours": ftHours,
                                                    "oTHours": otHours,
                                                    "dTHours": dtHours,
                                                    "mealPenaltyRate":
                                                        mealPenaltyHours,

                                                    // Use correct base rate for rate calculations
                                                    "midNightRate": motRate
                                                        .toStringAsFixed(2),
                                                    "oTRate": otRate
                                                        .toStringAsFixed(2),
                                                    "dtRate": dtRate
                                                        .toStringAsFixed(2),
                                                    "totalRate": estimate,
                                                    "Id": model.sId
                                                  };

                                                  positionsBySession[sessionId]!
                                                      .add(positionData);
                                                }

                                                // Build sessions array
                                                final List<Map<String, dynamic>>
                                                    sessions = [];
                                                positionsBySession.forEach(
                                                    (sessionId, positions) {
                                                  sessions.add({
                                                    "sessionId": sessionId,
                                                    "positions": positions,
                                                  });
                                                });

                                                // Calculate grand total
                                                final grandTotal = grandTotalPO(
                                                        adminSowAndPoController,
                                                        groupedAmounts)
                                                    .toStringAsFixed(2);

                                                // Build the complete payload
                                                final Map<String, dynamic>
                                                    poPayload = {
                                                  "poData": {
                                                    "eventId": eventId,
                                                    "contractorId":
                                                        contractorId,
                                                    "grandTotal": grandTotal,
                                                    "sessions": sessions,
                                                    "reimbursements": []
                                                  }
                                                };

                                                await generatePO();

                                                // Call the API with the complete payload
                                                await adminSowAndPoController
                                                    .hitAddPOData(
                                                        payload: poPayload);

                                                // Build the positions array for sendPOPageUrl
                                                List<Map<String, dynamic>>
                                                    positions = [];
                                                for (var model
                                                    in adminSowAndPoController
                                                        .positionData) {
                                                  final positionTotal =
                                                      _calculatePositionTotal(
                                                          model,
                                                          adminSowAndPoController
                                                                  .sowDetailModel
                                                                  .value
                                                                  .eventDetails
                                                                  ?.eventTimeZone ??
                                                              "UTC",
                                                          adminSowAndPoController
                                                              .sowDetailModel
                                                              .value
                                                              .eventDetails
                                                              ?.terms);

                                                  final double estimate =
                                                      positionTotal[
                                                              'estimate'] ??
                                                          0.0;

                                                  positions.add({
                                                    "id": model.sId,
                                                    "totalAmount": estimate,
                                                  });
                                                }

                                                // Send PO page URL
                                                adminSowAndPoController
                                                    .hitSendPOPageUrlApi(
                                                        eventID:
                                                            adminSowAndPoController
                                                                .eventId.value,
                                                        contractorId:
                                                            assignedContractor!,
                                                        positions: positions);

                                                await Get.find<
                                                        AdminApprovedEventAndPositionsController>()
                                                    .fetchSessionPositions(
                                                        eventIds:
                                                            adminSowAndPoController
                                                                    .eventId
                                                                    .value ??
                                                                '');
                                              },
                                            ),
                                          )
                                        : const SizedBox.shrink()),
                                ],
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              if (!isFromSwo!)
                                Obx(() => adminSowAndPoController
                                                .isPOAccepted.value ==
                                            false &&
                                        adminSowAndPoController
                                                .isPORejected.value ==
                                            false
                                    ? const CustomText(
                                        text:
                                            "Purchase Order/TimeSheet will be auto accepted within 48 hours.",
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w600,
                                        textSize: 12,
                                      )
                                    : const SizedBox.shrink()),
                              SizedBox(
                                height: 1.h,
                              ),
                              if (!isFromSwo!)
                                CustomText(
                                  text: () {
                                    final positions = adminSowAndPoController
                                        .sowDetailModel.value.positionData;
                                    if (positions != null &&
                                        positions.isNotEmpty) {
                                      final first = positions.first;
                                      if (first.isPORegenerated == true) {
                                        return "PO/TimeSheet Regenerated at: ${CustomWidgets.utcDateAndTimeToTimezone(first.POReGenTime ?? "", adminSowAndPoController.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC", "E MM/dd/yyyy, 'at' hh:mm a'")}";
                                      } else {
                                        return "PO/TimeSheet Generated at: ${CustomWidgets.utcDateAndTimeToTimezone(first.POGenerationTime ?? "", adminSowAndPoController.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC", "E MM/dd/yyyy, 'at' hh:mm a'")}";
                                      }
                                    }
                                    return "PO/TimeSheet Generated at: -";
                                  }(),
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  textSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ));
  }

  generateSow() async {
    CustomWidgets.showLoader();
    // String url = "${ApiUrls.SOWGenerated}?eventId=${eventId!}&contractorId=${data.assignedContractor.id}";
    // String id = "${data.assignedContractor.id}";
    await DioClient().patch(
        "${ApiUrls.SOWGenerated}?eventId=${adminSowAndPoController.eventId.value!}&contractorId=$assignedContractor",
        {}).then((value) async {
      Get.back();
      if (value != null) {
        await adminSowAndPoController.hitSowDetailApi(assignedContractor);
        // var response = SingleResponse<SowDetailModel>.fromJson(
        //     value.data, (json) => SowDetailModel.fromJson(json));
        // adminSowAndPoController.sowDetailModel.value =
        //     response.data ?? SowDetailModel();
        // adminSowAndPoController.positionData.clear();
        // for (PositionDataModel positionDatas
        //     in (adminSowAndPoController.sowDetailModel.value.positionData ??
        //         [])) {
        //   adminSowAndPoController.positionData.add(positionDatas);
        // }
        // Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
        //   "isFromFrom": false,
        //   "assignedContractor": contractorId
        // });
      }
    });
  }

  generatePO() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
        "${ApiUrls.POGenerated}?eventId=${adminSowAndPoController.eventId.value}&contractorId=$assignedContractor",
        {}).then((value) async {
      Get.back();
      if (value != null) {
        await adminSowAndPoController.hitPoDetailApi(assignedContractor);
        Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(
                eventIds: adminSowAndPoController.eventId.value ?? '');
        // addPositionsActualStartEndTime(data.sId, id);

        // var response = SingleResponse<SowDetailModel>.fromJson(
        //     value.data, (json) => SowDetailModel.fromJson(json));
        // adminSowAndPoController.sowDetailModel.value =
        //     response.data ?? SowDetailModel();
        // adminSowAndPoController.positionData.clear();
        // for (PositionDataModel positionDatas
        //     in (adminSowAndPoController.sowDetailModel.value.positionData ??
        //         [])) {
        //   adminSowAndPoController.positionData.add(positionDatas);
        // }
        // Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
        //   "isFromFrom": false,
        //   "assignedContractor": contractorId
        // });
      }
    });
  }

  Widget buildPoTable(Map<String, double> groupedAmounts) {
    final sowDetailModel = adminSowAndPoController.sowDetailModel.value;
    final contractorType =
        sowDetailModel.contractorDetails?.contractorType?.toLowerCase() ?? "";
    final bool showContractorColumn =
        contractorType == "thirdparty" || contractorType == "outsource";

    // Get grouped reimbursements and deductions from API response
    final groupedReimbursements = sowDetailModel.groupedReimbursements ?? [];
    final groupedDeductions = sowDetailModel.groupedDeductions ?? [];

    // Adjust labels based on whether to show contractor column or not
    final labels = [
      'Sr No',
      'Date',
      'Position',
      if (showContractorColumn) 'Contractor',
      'Description',
      'Hours',
      'Rate',
      'MOT Hours',
      'MOT Rate',
      'OT Hours',
      'OT Rate',
      'DT Hours',
      'DT Rate',
      'Meal Penalty',
      'Travel Charges',
      'Total',
    ];

    Text whiteText(String text, {bool bold = false}) => Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        );

    DataCell textCell(String? text, {bool bold = false, Widget? child}) =>
        DataCell(child ?? whiteText(text ?? "N/A", bold: bold));

    DataCell hoursCell(double hours) => textCell(
          hours != 0
              ? '${hours.toStringAsFixed(2)} ${hours == 1 ? "Hour" : "Hours"}'
              : "N/A",
        );

    DataCell rateCell(double hours, num rate) => textCell(
          hours != 0 ? '\$${rate.toStringAsFixed(2)}' : "N/A",
        );

    // Calculate subtotal from positions
    double positionsSubtotal = 0;
    for (final model in adminSowAndPoController.positionData) {
      final positionTotal = _calculatePositionTotal(
        model,
        sowDetailModel.eventDetails?.eventTimeZone ?? "UTC",
        sowDetailModel.eventDetails?.terms,
      );
      positionsSubtotal += positionTotal['estimate'] ?? 0;
    }

    // Calculate total reimbursements from API grouped data
    double totalReimbursements = 0;
    final allReimbursements = sowDetailModel.reimbursements ?? [];
    for (var reimbursement in allReimbursements) {
      if (reimbursement.reImbursementStatus == "Accepted") {
        totalReimbursements += (reimbursement.approvedAmount ?? 0).toDouble();
      }
    }

// Calculate total deductions (all deductions are assumed to be approved)
    double totalDeductions = 0;
    final allDeductions = sowDetailModel.deductions ?? [];
    for (var deduction in allDeductions) {
      totalDeductions += (deduction.deductionAmount ?? 0).toDouble();
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pinkColor),
      ),
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: DataTable(
        columns: labels.map((e) => DataColumn(label: whiteText(e))).toList(),
        rows: [
          // Position rows
          ...adminSowAndPoController.positionData.asMap().entries.map((entry) {
            int index = entry.key;
            var model = entry.value;
            num rate =
                model.updatedContractorRate ?? model.contractorRate ?? 0.0;
            final posTotal = _calculatePositionTotal(
              model,
              sowDetailModel.eventDetails?.eventTimeZone ?? "UTC",
              sowDetailModel.eventDetails?.terms,
            );

            final ftHours = posTotal['ftHour'] ?? 0.0;
            final otHours = posTotal['otHour'] ?? 0.0;
            final dtHours = posTotal['dtHours'] ?? 0.0;
            final estimate = posTotal['estimate'] ?? 0.0;
            final travelAmount = posTotal['travelAmount'] ?? 0.0;
            final motHours = posTotal['motHours'] ?? 0.0;

            final double baseRate;
            if (adminSowAndPoController.isCaliforniaEvent.value) {
              baseRate = model.californiaContractorRate?.toDouble() ??
                  model.updatedContractorRate?.toDouble() ??
                  model.contractorRate?.toDouble() ??
                  0.0;
            } else {
              baseRate = model.updatedContractorRate?.toDouble() ??
                  model.contractorRate?.toDouble() ??
                  0.0;
            }

            final motRate = baseRate * 0.5;
            final otRate = baseRate * 1.5;
            final dtRate = baseRate * 2;

            double mealHours = 0.0;
            bool isSplit = isClientAndConPosTermsDifferent(
              pos: model,
              isCalifornia: sowDetailModel
                      .eventDetails?.terms?.californiaContractorPO_SOW ??
                  false,
            );
            if (isSplit) {
              mealHours = double.tryParse(model.contractorMealPenaltyHours ??
                      model.mealPenaltyHours ??
                      "0.0") ??
                  0.0;
            } else {
              mealHours =
                  double.tryParse(model.mealPenaltyHours ?? "0.0") ?? 0.0;
            }

            return DataRow(
              cells: [
                textCell('${index + 1}'),
                textCell(CustomWidgets.formattedStringDateMonthDayYear(
                    model.startDate!)),
                textCell(
                  null,
                  child: Row(
                    children: [
                      Text(
                        "${model.positionName ?? ""}"
                        "${model.positionOrder != null && model.positionOrder != "0" ? " -${model.positionOrder}" : ""}",
                        // () {
                        //   int count = 0;
                        //   // int currentIndex = 0;
                        //   for (int i = 0;
                        //       i < adminSowAndPoController.positionData.length;
                        //       i++) {
                        //     var item = adminSowAndPoController.positionData[i];
                        //     if (item.startDate == model.startDate &&
                        //         item.positionName == model.positionName) {
                        //       count++;
                        //       // if (item.sId == model.sId) {
                        //       //   currentIndex = count;
                        //       // }
                        //     }
                        //   }
                        //   if (count > 1) {
                        //     return '${model.positionName ?? '-'} -${model.positionOrder}';
                        //   }
                        //   return model.positionName ?? '-';
                        // }(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(width: 5),
                      if (model.traveldayDetails != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 4, bottom: 4),
                          child: InkWell(
                            onTap: () async {
                              final travelDayController =
                                  Get.put(TravelDayController());
                              Get.toNamed(
                                Routes.travelDayScreen,
                                arguments: {
                                  'eventId':
                                      adminSowAndPoController.eventId.value,
                                  'positionId': model.sId,
                                  'positionName': model.positionName,
                                  'contractorName': model.contractorName,
                                  'positionStartDate':
                                      DateTime.tryParse(model.startDate ?? ''),
                                  'traveldayDetails': {
                                    'travelDayType':
                                        model.traveldayDetails!.travelDayType,
                                    'numberOfDays':
                                        model.traveldayDetails!.numberOfDays,
                                    'note': model.traveldayDetails!.note,
                                    'travelDetails':
                                        model.traveldayDetails!.travelDetails
                                            ?.map((e) => {
                                                  'date': e.date,
                                                  'rate': e.rate,
                                                  'customRateValue':
                                                      e.customRateValue,
                                                  'chargesAppliesTo':
                                                      e.chargesAppliesTo,
                                                  'customRateType':
                                                      e.customRateType,
                                                })
                                            .toList(),
                                  },
                                  'isEditMode': true,
                                },
                              )?.then((_) {
                                if (travelDayController.isDataModified.value) {
                                  travelDayController.isDataModified.value =
                                      false; // Reset flag

                                  adminSowAndPoController
                                      .hitPoDetailApi(assignedContractor);
                                  Get.find<
                                          AdminApprovedEventAndPositionsController>()
                                      .fetchSessionPositions(
                                          eventIds: adminSowAndPoController
                                                  .eventId.value ??
                                              '');
                                  // hitGetSessionPositions(); // Refresh the list
                                }
                              });
                            },
                            child: Image(
                                image: const AssetImage(
                                    "assets/images/calendar_aeroplane.png"),
                                height: 3.h,
                                color: whiteColor),
                          ),
                        ),
                      SizedBox(
                        width: 1.0.h,
                      ),
                      if (PositionBadgeHelper.shouldShowFullDayBadge(
                        isFullDay: model.isFullDay ?? false,
                        isHalfDay: (model.isHalfdayHours?.value ?? false)
                            ? (model.positionTerms?.contractorHalfDayInc ??
                                sowDetailModel.eventDetails?.terms
                                    ?.contractorHalfDayInc ??
                                false)
                            : false,
                        isHourlyRate:
                            model.positionTerms?.contractorHourlyRate ??
                                sowDetailModel.eventDetails?.terms
                                    ?.contractorHourlyRate ??
                                false,
                      ))
                        PositionBadgeHelper.fullDayBadge(context),
                    ],
                  ),
                ),
                if (showContractorColumn)
                  textCell(model.contractorName ?? 'N/A'),
                textCell(model.notes),
                hoursCell(ftHours),
                rateCell(
                    ftHours,
                    adminSowAndPoController.isCaliforniaEvent.value
                        ? (model.californiaContractorRate ?? rate.toDouble())
                        : rate.toDouble()),
                hoursCell(motHours),
                rateCell(motHours, motRate),
                hoursCell(otHours),
                rateCell(otHours, otRate),
                hoursCell(dtHours),
                rateCell(dtHours, dtRate),
                hoursCell(mealHours),
                textCell(
                    '\$${travelAmount.toStringAsFixed(2)}'), // Travel Charges placeholder
                textCell('\$${estimate.toStringAsFixed(2)}'),
              ],
            );
          }),

          // Reimbursement rows from API groupedReimbursements
          ...(sowDetailModel.reimbursements ?? [])
              .where((r) => r.reImbursementStatus == "Accepted")
              .toList()
              .asMap()
              .entries
              .map((entry) {
            final reimbursement = entry.value;
            final amount = reimbursement.approvedAmount ?? 0;
            final categoryType =
                reimbursement.reImbursementCategoryType ?? "Unknown";

            return DataRow(
              cells: List.generate(
                labels.length,
                (i) {
                  if (i == labels.length - 2) {
                    return textCell(
                      'Reimbursement ($categoryType)',
                      bold: true,
                    );
                  } else if (i == labels.length - 1) {
                    return textCell(
                      '\$${amount.toStringAsFixed(2)}',
                      bold: true,
                    );
                  } else {
                    return const DataCell(Text(''));
                  }
                },
              ),
            );
          }),

// Deduction rows - Show all deductions (assuming all are approved)
          ...(sowDetailModel.deductions ?? []).map((deduction) {
            final amount = deduction.deductionAmount ?? 0;
            final categoryType = deduction.deductionCategoryType ?? "Unknown";

            return DataRow(
              cells: List.generate(
                labels.length,
                (i) {
                  if (i == labels.length - 2) {
                    return textCell(
                      'Deduction ($categoryType)',
                      bold: true,
                    );
                  } else if (i == labels.length - 1) {
                    return textCell(
                      '-\$${amount.toStringAsFixed(2)}',
                      bold: true,
                    );
                  } else {
                    return const DataCell(Text(''));
                  }
                },
              ),
            );
          }),

          // Non-Resident Tax row (California 1099 contractors only)
          if (adminSowAndPoController
                      .sowDetailModel.value.contractorDetails?.contractorType
                      ?.toLowerCase() ==
                  "1099" &&
              adminSowAndPoController.isCaliforniaEvent.value)
            DataRow(
              cells: List.generate(
                labels.length,
                (i) {
                  if (i == labels.length - 2) {
                    return DataCell(
                      Row(
                        children: [
                          Obx(() => Transform.scale(
                                scale: 0.8,
                                child: Checkbox(
                                  value: adminSowAndPoController
                                      .isPoDeducted.value,
                                  onChanged: (value) {
                                    adminSowAndPoController.isPoDeducted.value =
                                        value ?? false;
                                  },
                                  activeColor: pinkColor,
                                  checkColor: whiteColor,
                                  side: const BorderSide(color: Colors.white),
                                ),
                              )),
                          const SizedBox(width: 4),
                          whiteText('Non-Resident Tax', bold: true),
                        ],
                      ),
                    );
                  } else if (i == labels.length - 1) {
                    return DataCell(
                      Obx(() => Text(
                            adminSowAndPoController.isPoDeducted.value
                                ? '-\$${(positionsSubtotal * 0.07).toStringAsFixed(2)}'
                                : '\$0.00',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                    );
                  } else {
                    return const DataCell(Text(''));
                  }
                },
              ),
            ),

          // Grand Total row
          DataRow(
            cells: List.generate(
              labels.length,
              (i) => i == labels.length - 2
                  ? textCell('Grand Total:', bold: true)
                  : i == labels.length - 1
                      ? DataCell(
                          Obx(() => Text(
                                '\$${_calculateGrandTotalPONew(
                                  positionsSubtotal,
                                  totalReimbursements,
                                  totalDeductions,
                                ).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              )),
                        )
                      : const DataCell(Text('')),
            ),
          ),
        ],
        headingRowColor: WidgetStateProperty.all(Colors.black),
        dataRowColor: WidgetStateProperty.all(Colors.black),
        headingRowHeight: 50,
        dataRowHeight: 50,
        border: TableBorder(
          horizontalInside: const BorderSide(color: Colors.pink),
          borderRadius: BorderRadius.circular(10),
        ),
        columnSpacing: 24,
      ),
    );
  }

  // addPositionsActualStartEndTime(pId, sessionId) async {
  //   // CustomWidgets.showLoader();
  //   await DioClient().put(
  //       "${ApiUrls.addPositionsActualStartEndTime}?sessionId=${sessionId!}&id=$pId",
  //       {}).then((value) {
  //     // Get.back();
  //     if (value != null) {}
  //   });
  // }

  void generatePdfSOW() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.downloadSowPDF(
        contractorId: assignedContractor!,
        token: Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "",
        eventId: adminSowAndPoController.eventId.value,
        isAdmin: true,
        fileName:
            "SOW_${adminSowAndPoController.sowDetailModel.value.eventDetails?.eventName ?? 'Event'}",
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error
    }
    // final pdf = pw.Document();
    // final logo = pw.MemoryImage(
    //   (await rootBundle.load('assets/images/ic_splash_logo4.png'))
    //       .buffer
    //       .asUint8List(),
    // );
    // // final positionData = adminSowAndPoController.positionData;
    // final startDate =
    //     adminSowAndPoController.sowDetailModel.value.eventDetails?.eventStart;
    // // final startDate = positionData.isEmpty ? null : positionData.first.startDate;

    // pdf.addPage(
    //   pw.MultiPage(
    //     pageTheme: const pw.PageTheme(
    //       margin: pw.EdgeInsets.all(10.0),
    //     ),
    //     build: (pw.Context context) => <pw.Widget>[
    //       pw.Row(
    //         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //         crossAxisAlignment: pw.CrossAxisAlignment.start,
    //         children: [
    //           pw.Container(
    //             width: PdfPageFormat.a4.width / 2 - 20,
    //             child: pw.Column(
    //               crossAxisAlignment: pw.CrossAxisAlignment.start,
    //               children: [
    //                 pw.Text(
    //                   'Date: ${DateFormat('MMM dd, yyyy').format(DateTime.tryParse(startDate ?? '') ?? DateTime.now())}',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //                 pw.Text(
    //                   'Recipient: ${adminSowAndPoController.sowDetailModel.value.contractorDetails?.contractorName ?? ''}',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //                 pw.Text(
    //                   'Event: ${adminSowAndPoController.sowDetailModel.value.eventDetails?.eventName ?? ''} - ${adminSowAndPoController.sowDetailModel.value.eventDetails?.eventVenue ?? ''}',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //                 pw.Text(
    //                   'Email: ${adminSowAndPoController.sowDetailModel.value.contractorDetails?.email ?? ''}',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //                 pw.Text(
    //                   'Phone: ${PhoneNumberFormatter.formattedPhoneNumber(adminSowAndPoController.sowDetailModel.value.contractorDetails?.mobile ?? '')}',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //           pw.Container(
    //             width: PdfPageFormat.a4.width / 2 - 20,
    //             child: pw.Column(
    //               crossAxisAlignment: pw.CrossAxisAlignment.end,
    //               children: [
    //                 pw.Container(
    //                   width: PdfPageFormat.a4.width * 0.25,
    //                   alignment: pw.Alignment.centerRight,
    //                   child: pw.Image(
    //                     logo,
    //                   ),
    //                 ),
    //                 pw.SizedBox(height: 10),
    //                 pw.Text(
    //                   '8817 Burleson Manor Rd\nManor, TX 78653\n(512) 365-0440\ninvoices@showphaze.com',
    //                   style: pw.TextStyle(
    //                     fontSize: 10,
    //                     fontWeight: pw.FontWeight.bold,
    //                     lineSpacing: 1.5,
    //                   ),
    //                   textAlign: pw.TextAlign.right,
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //       pw.SizedBox(height: 20),
    //       pw.Container(
    //         width: double.infinity,
    //         alignment: pw.Alignment.center,
    //         child: pw.Text(
    //           'Scope Of Work',
    //           style: pw.TextStyle(
    //             fontSize: 26,
    //             fontWeight: pw.FontWeight.bold,
    //           ),
    //           textAlign: pw.TextAlign.center,
    //         ),
    //       ),
    //       pw.SizedBox(height: 10),
    //       pw.Divider(color: PdfColors.black, thickness: 1),
    //       pw.Container(
    //         decoration: pw.BoxDecoration(
    //           border: pw.Border.all(color: PdfColors.black),
    //           borderRadius: pw.BorderRadius.circular(5),
    //         ),
    //         child: pw.Column(
    //           children: [
    //             pw.Padding(
    //               padding: const pw.EdgeInsets.all(8),
    //               child: pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
    //                 children: [
    //                   _buildTableHeader('Date', 0.1),
    //                   _buildTableHeader('Role', 0.1),
    //                   _buildTableHeader('In', 0.1),
    //                   _buildTableHeader('Out', 0.1),
    //                   _buildTableHeader('Breaks', 0.1),
    //                   _buildTableHeader('Rate', 0.1),
    //                   _buildTableHeader('Check-In Location', 0.15),
    //                   _buildTableHeader('Onsite Contact', 0.15),
    //                   _buildTableHeader('Total Amounts', 0.1),
    //                 ],
    //               ),
    //             ),
    //             pw.Divider(color: PdfColors.black, thickness: 1),
    //             ...adminSowAndPoController.positionDataList.map((model) {
    //               num rate = model.updatedContractorRate ??
    //                   model.contractorRate ??
    //                   0.0;
    //               bool californiaState =
    //                   adminSowAndPoController.isCaliforniaEvent.value;

    //               double hours = 0;
    //               double overT = 0;
    //               double overF = 0;
    //               bool afterFullTime = true;

    //               DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
    //               DateTime? break1In =
    //                   DateTime.tryParse(model.afterFirstBreakIn ?? "");
    //               double? hoursDifferenceBreak1;
    //               if (break1 != null && break1In != null) {
    //                 int differencebreak1 =
    //                     break1In.difference(break1).inMilliseconds;
    //                 int absoluteDifference1 = differencebreak1.abs();
    //                 // Convert milliseconds to hours
    //                 hoursDifferenceBreak1 =
    //                     absoluteDifference1 / (1000 * 60 * 60);
    //               }
    //               DateTime? break2 = DateTime.tryParse(
    //                   model.secondBreak ?? ""); // Changed to secondBreak
    //               DateTime? break2In = DateTime.tryParse(
    //                   model.afterSecondBreakIn ??
    //                       ""); // Changed to afterSecondBreakIn
    //               double? hoursDifferenceBreak2;
    //               if (break2 != null && break2In != null) {
    //                 int differencebreak2 = break2In
    //                     .difference(break2)
    //                     .inMilliseconds; // Corrected variables
    //                 int absoluteDifference2 = differencebreak2.abs();
    //                 hoursDifferenceBreak2 =
    //                     absoluteDifference2 / (1000 * 60 * 60);
    //               }

    //               if (model.timeIn != null && model.timeOut != null) {
    //                 String timeIn = "";
    //                 String timeOut = "";
    //                 timeIn = CustomWidgets.utcToTimezoneDateAndTime(
    //                     model.timeIn!,
    //                     adminSowAndPoController
    //                         .sowDetailModel.value.eventDetails!.eventTimeZone!);

    //                 timeOut = CustomWidgets.utcToTimezoneDateAndTime(
    //                     model.timeOut!,
    //                     adminSowAndPoController
    //                         .sowDetailModel.value.eventDetails!.eventTimeZone!);

    //                 final timeDiffData = getDifferenceInHours(
    //                   timeIn ?? "",
    //                   timeOut ?? "",
    //                   model.selectOption ?? "",
    //                   terms: adminSowAndPoController
    //                       .sowDetailModel.value.eventDetails?.terms!,
    //                 );
    //                 if (model.timeIn == "TBD" && model.timeOut == "TBD") {
    //                   hours = model.numberOfHours?.toDouble() ?? 0;
    //                 } else {
    //                   hours = timeDiffData['timeDiff'] ?? 0;
    //                 }
    //                 afterFullTime = timeDiffData['afterFullTime'];
    //                 overT = timeDiffData['overtime'];
    //                 overF = timeDiffData['overtimeHalfDay'];
    //               }
    //               double estimate = 0.0;
    //               if (adminSowAndPoController.isCaliforniaEvent.value) {
    //                 estimate = Calculator.calcEstimateCalifornia(
    //                     adminSowAndPoController
    //                         .sowDetailModel.value.eventDetails?.terms!,
    //                     rate,
    //                     hours,
    //                     afterFullTime: afterFullTime,
    //                     overT: overT,
    //                     overtimeForHalfDay: overF,
    //                     position: model);
    //               } else {
    //                 estimate = Calculator.calcEstimate(
    //                     adminSowAndPoController
    //                         .sowDetailModel.value.eventDetails?.terms!,
    //                     rate,
    //                     hours,
    //                     afterFullTime: afterFullTime,
    //                     overT: overT,
    //                     overtimeForHalfDay: overF,
    //                     position: model);
    //               }

    //               return pw.Column(
    //                 children: [
    //                   pw.Row(
    //                     mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
    //                     children: [
    //                       _buildTableData(
    //                           model.startDate ?? '', 0.1, californiaState),
    //                       _buildTableData(
    //                           model.positionName ?? '-', 0.1, californiaState),
    //                       _buildTableData(
    //                           model.timeIn != null
    //                               ? (model.timeIn == "TBD"
    //                                   ? "TBD(${model.numberOfHours} ${model.numberOfHours!.toInt() > 1 ? "Hours" : "Hour"})"
    //                                   : CustomWidgets
    //                                       .formattedStringDateTimeWithFormatIOSNotification(
    //                                       model.timeIn ?? "",
    //                                       "hh:mm a",
    //                                     ))
    //                               : "-",
    //                           0.1,
    //                           californiaState),
    //                       _buildTableData(
    //                           model.timeOut != null
    //                               ? (model.timeOut == "TBD"
    //                                   ? "TBD(${model.numberOfHours} ${model.numberOfHours!.toInt() > 1 ? "Hours" : "Hour"})"
    //                                   : CustomWidgets
    //                                       .formattedStringDateTimeWithFormatIOSNotification(
    //                                       model.timeOut ?? "",
    //                                       "hh:mm a",
    //                                     ))
    //                               : "-",
    //                           0.1,
    //                           californiaState),
    //                       _buildTableData(
    //                           (model.firstBreak != null &&
    //                                   model.firstBreak!.isNotEmpty)
    //                               ? "${hoursDifferenceBreak1?.toStringAsFixed(0)} Hour Break"
    //                               : "-",
    //                           0.1,
    //                           californiaState),
    //                       _buildTableData(
    //                           "\$${model.updatedContractorRate?.toStringAsFixed(2) ?? model.contractorRate?.toStringAsFixed(2) ?? "0.00"}",
    //                           0.1,
    //                           californiaState),
    //                       _buildTableData(model.meetingLocation ?? '-', 0.15,
    //                           californiaState),
    //                       _buildTableData(model.sessionContactPoint ?? '-',
    //                           0.15, californiaState),
    //                       _buildTableData("\$${estimate.toStringAsFixed(2)}",
    //                           0.1, californiaState),
    //                     ],
    //                   ),
    //                   // pw.Row(
    //                   //   mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
    //                   //   children: [
    //                   //     _buildTableData(
    //                   //         model.startDate ?? '', 0.1, californiaState),
    //                   //     _buildTableData(
    //                   //         model.positionName ?? '-', 0.1, californiaState),
    //                   //     _buildTableData(
    //                   //         model.timeIn != null
    //                   //             ? (model.timeIn == "TBD"
    //                   //                 ? "TBD(${model.numberOfHours} ${model.numberOfHours!.toInt() > 1 ? "Hours" : "Hour"})"
    //                   //                 : CustomWidgets
    //                   //                     .formattedStringDateTimeWithFormatIOSNotification(
    //                   //                     model.timeIn ?? "",
    //                   //                     "hh:mm a",
    //                   //                   ))
    //                   //             : "-",
    //                   //         0.1,
    //                   //         californiaState),
    //                   //     _buildTableData(
    //                   //         model.timeOut != null
    //                   //             ? (model.timeOut == "TBD"
    //                   //                 ? "TBD(${model.numberOfHours} ${model.numberOfHours!.toInt() > 1 ? "Hours" : "Hour"})"
    //                   //                 : CustomWidgets
    //                   //                     .formattedStringDateTimeWithFormatIOSNotification(
    //                   //                     model.timeOut ?? "",
    //                   //                     "hh:mm a",
    //                   //                   ))
    //                   //             : "-",
    //                   //         0.1,
    //                   //         californiaState),
    //                   //     _buildTableData(
    //                   //         (model.firstBreak != null &&
    //                   //                 model.firstBreak!.isNotEmpty)
    //                   //             ? "${hoursDifferenceBreak1?.toStringAsFixed(0)} Hour Break"
    //                   //             : "-",
    //                   //         0.1,
    //                   //         californiaState),
    //                   //     if (adminSowAndPoController.isCaliforniaEvent.value)
    //                   //       _buildTableData("\$${(rate * 11).round()}", 0.1,
    //                   //           californiaState),
    //                   //     _buildTableData(
    //                   //         "\$${model.updatedContractorRate?.toStringAsFixed(2) ?? "${model.contractorRate?.toStringAsFixed(2) ?? 0}"}",
    //                   //         0.1,
    //                   //         californiaState),
    //                   //     _buildTableData(model.meetingLocation ?? '-', 0.15,
    //                   //         californiaState),
    //                   //     _buildTableData(model.sessionContactPoint ?? '-',
    //                   //         0.15, californiaState),
    //                   //     _buildTableData(
    //                   //         model.attire ?? "-", 0.1, californiaState),
    //                   //     _buildTableData(
    //                   //         "\$${double.parse((estimate ?? 0).toString()).toStringAsFixed(2)}",
    //                   //         0.1,
    //                   //         californiaState),
    //                   //   ],
    //                   // ),
    //                   (adminSowAndPoController.positionDataList.last != model)
    //                       ? pw.Divider(color: PdfColors.black, thickness: 1)
    //                       : pw.SizedBox(height: 8),
    //                 ],
    //               );
    //             }),
    //             pw.Divider(color: PdfColors.black, thickness: 1),
    //             pw.Padding(
    //               padding: const pw.EdgeInsets.all(8),
    //               child: pw.Row(
    //                 mainAxisAlignment: pw.MainAxisAlignment.end,
    //                 children: [
    //                   pw.Container(
    //                     width: PdfPageFormat.a4.width / 10,
    //                     child: pw.Text(
    //                       'Grand Total',
    //                       style: pw.TextStyle(
    //                         fontSize: 10,
    //                         fontWeight: pw.FontWeight.bold,
    //                       ),
    //                     ),
    //                   ),
    //                   pw.SizedBox(width: 20),
    //                   pw.Container(
    //                     // width: PdfPageFormat.a4.width / 10,
    //                     child: pw.Text(
    //                       '\$${grandTotalSOW().toStringAsFixed(2)}',
    //                       style: pw.TextStyle(
    //                         fontSize: 10,
    //                         fontWeight: pw.FontWeight.bold,
    //                       ),
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //       pw.SizedBox(
    //         height: 2.h,
    //       ),
    //       pw.Container(
    //         decoration: pw.BoxDecoration(
    //           border: pw.Border.all(color: PdfColors.black),
    //           borderRadius: pw.BorderRadius.circular(5),
    //         ),
    //         padding: const pw.EdgeInsets.all(8),
    //         child: pw.Row(
    //           children: [
    //             pw.Container(
    //               width: PdfPageFormat.a4.width * (1 / 3) - 20,
    //               child: pw.Text(
    //                 'Payment Schedule',
    //                 style: pw.TextStyle(
    //                   fontSize: 10,
    //                   fontWeight: pw.FontWeight.bold,
    //                 ),
    //               ),
    //             ),
    //             pw.Container(
    //               width: PdfPageFormat.a4.width * (2 / 3) - 20,
    //               child: pw.Text(
    //                 'Expect payment within (14) days of invoice submission after Gusto Profile Setup',
    //                 style: const pw.TextStyle(
    //                   fontSize: 10,
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //       pw.SizedBox(height: 1.h),
    //       pw.Container(
    //         decoration: pw.BoxDecoration(
    //           border: pw.Border.all(color: PdfColors.black),
    //           borderRadius: pw.BorderRadius.circular(5),
    //         ),
    //         padding: const pw.EdgeInsets.all(8),
    //         child: pw.Row(
    //           children: [
    //             pw.Container(
    //               width: (PdfPageFormat.a4.width * (1 / 3)) - 20,
    //               child: pw.Text(
    //                 'Reimbursable Expenses',
    //                 style: pw.TextStyle(
    //                   fontSize: 10,
    //                   fontWeight: pw.FontWeight.bold,
    //                 ),
    //               ),
    //             ),
    //             pw.Container(
    //               width: (PdfPageFormat.a4.width * (2 / 3)) - 20,
    //               child: pw.Text(
    //                 'N/A',
    //                 style: const pw.TextStyle(
    //                   fontSize: 10,
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //       pw.SizedBox(height: 2.h),
    //       pw.SizedBox(height: 2.h),
    //       pw.Container(
    //         width: double.infinity,
    //         child: pw.Column(
    //           crossAxisAlignment: pw.CrossAxisAlignment.center,
    //           children: [
    //             pw.Text(
    //               '*Over-Time can only be applied to approved hours worked, over 10 Hours.',
    //               style: pw.TextStyle(
    //                 fontSize: 10,
    //                 fontWeight: pw.FontWeight.normal,
    //               ),
    //               textAlign: pw.TextAlign.center,
    //             ),
    //           ],
    //         ),
    //       ),
    //     ],
    //   ),
    // );
    // // Download the pdf

    // final String dir = (await Directory.systemTemp.createTemp('invoice')).path;
    // final String path =
    //     '$dir/${adminSowAndPoController.sowDetailModel.value.contractorDetails?.contractorName ?? 'Sow'}-Sow.pdf';
    // final File file = File.fromUri(Uri.parse(path));
    // await file.writeAsBytes(await pdf.save());
    // log('PDF saved to $path');
    // final box = context.findRenderObject() as RenderBox?;
    // if (await file.exists()) {
    //   log('File exists: $path');
    //   Share.shareXFiles([XFile(path)],
    //       sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size);
    // } else {
    //   log('File not found: $path');
    // }
  }

  // Function to calculate the grand total based on the current position data
  double grandTotalSOW() {
    double total = 0.0;

    for (int index = 0;
        index < adminSowAndPoController.positionDataList.length;
        index++) {
      var model = adminSowAndPoController.positionDataList[index];
      num rate = 0.0;
      if (adminSowAndPoController.isCaliforniaEvent.value) {
        rate = model.updatedContractorRate ?? model.contractorRate ?? 0.0;
      } else {
        rate = rateControllers[index].text.isNotEmpty
            ? double.tryParse(rateControllers[index].text) ?? 0.0
            : model.updatedContractorRate ?? model.contractorRate ?? 0.0;
      }

      double hours = 0;
      double overT = 0;
      double overF = 0;
      bool afterFullTime = true;

      DateTime? break1 = DateTime.tryParse(model.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(model.afterFirstBreakIn ?? "");
      double? hoursDifferenceBreak1;

      hoursDifferenceBreak1 =
          hourFirstBreakSow(model, hoursDifferenceBreak1, break1, break1In);

      if (model.timeIn != null && model.timeOut != null) {
        String timeIn = "";
        String timeOut = "";
        timeIn = CustomWidgets.utcToTimezoneDateAndTime(
            model.timeIn!,
            adminSowAndPoController
                .sowDetailModel.value.eventDetails!.eventTimeZone!);

        timeOut = CustomWidgets.utcToTimezoneDateAndTime(
            model.timeOut!,
            adminSowAndPoController
                .sowDetailModel.value.eventDetails!.eventTimeZone!);

        final timeDiffData = getDifferenceInHours(
          timeIn ?? "",
          timeOut ?? "",
          model.selectOption ?? "",
          terms:
              adminSowAndPoController.sowDetailModel.value.eventDetails?.terms!,
        );
        if (model.timeIn == "TBD" && model.timeOut == "TBD") {
          hours = model.numberOfHours?.toDouble() ?? 0;
        } else {
          hours = timeDiffData['timeDiff'] ?? 0;
        }
        afterFullTime = timeDiffData['afterFullTime'];
        overT = timeDiffData['overtime'];
        overF = timeDiffData['overtimeHalfDay'];
      }
      double estimate = 0.0;

      if (adminSowAndPoController.isCaliforniaEvent.value) {
        estimate = calculateCaliforniaEstimateSow(
            model,
            model.californiaContractorRate ?? 0,
            hours,
            overT,
            overF,
            hoursDifferenceBreak1);
      } else {
        estimate = calculateEstimateSow(
            model, rate.toDouble(), hours, overT, overF, hoursDifferenceBreak1);
      }
      double totalCount = estimate;

      total += totalCount;
    }
    return total;
  }

  double? hourFirstBreakSow(PositionDataModel model,
      double? hoursDifferenceBreak1, DateTime? break1, DateTime? break1In) {
    if (model.selectOption?.toLowerCase() == "1 hour walk away") {
      // 2. Check if times are TBD
      if (model.timeIn == "TBD" && model.timeOut == "TBD") {
        // Check if numberOfHours > 5
        if (model.numberOfHours != null && model.numberOfHours! > 5) {
          // Return 1 hour as first break
          hoursDifferenceBreak1 = 1.0;
        }
        // If numberOfHours <= 5, hoursDifferenceBreak1 remains null
      } else {
        // 3. Times are not TBD, calculate actual break difference
        if (break1 != null && break1In != null) {
          int differencebreak1 = break1In.difference(break1).inMilliseconds;
          int absoluteDifference1 = differencebreak1.abs();
          // Convert milliseconds to hours
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
        // If break times are null, hoursDifferenceBreak1 remains null
      }
    }
    return hoursDifferenceBreak1;
  }

  pw.Widget _buildTableHeader(String text, double widthFactor) {
    final double totalWidth = PdfPageFormat.a4.width - 20;
    bool californiaState = adminSowAndPoController.isCaliforniaEvent.value;
    final columns =
        californiaState ? 10 : 9; // Updated count without Daily Rate and Attire
    final double columnWidth = totalWidth / columns;
    return pw.Container(
      width: (columnWidth),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _buildTableData(
      String text, double widthFactor, isCaliforniaState) {
    final double totalWidth = PdfPageFormat.a4.width - 20;
    final columns = isCaliforniaState ? 10 : 9; // Updated count
    final double columnWidth = totalWidth / columns;
    return pw.Container(
      width: (columnWidth),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: const pw.TextStyle(
          fontSize: 8,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  void generatePdfPO() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.downloadPoPDF(
        contractorId: assignedContractor!,
        token: Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "",
        eventId: adminSowAndPoController.eventId.value,
        fileName:
            'Purchase_Order_${adminSowAndPoController.sowDetailModel.value.contractorDetails?.contractorName ?? ''}',
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error
    }
  }

  double grandTotalPO(AdminSowAndPoController controller, [groupedAmounts]) {
    final sowDetailModel = controller.sowDetailModel.value;

    // Calculate positions subtotal
    double positionsSubtotal = 0;
    for (final model in controller.positionData) {
      final positionTotal = _calculatePositionTotal(
        model,
        sowDetailModel.eventDetails?.eventTimeZone ?? "UTC",
        sowDetailModel.eventDetails?.terms,
      );
      positionsSubtotal += positionTotal['estimate'] ?? 0;
    }

    // Get reimbursements from API response (grouped)
    double totalReimbursements = 0;
    for (var reimbursement in (sowDetailModel.groupedReimbursements ?? [])) {
      totalReimbursements += (reimbursement.amount ?? 0).toDouble();
    }

    // Get deductions from API response (grouped)
    double totalDeductions = 0;
    for (var deduction in (sowDetailModel.groupedDeductions ?? [])) {
      totalDeductions += (deduction.amount ?? 0).toDouble();
    }

    double grandTotal =
        positionsSubtotal + totalReimbursements - totalDeductions;

    // Apply non-resident tax if applicable
    if (controller.sowDetailModel.value.contractorDetails?.contractorType
                ?.toLowerCase() ==
            "1099" &&
        controller.isCaliforniaEvent.value &&
        controller.isPoDeducted.value) {
      grandTotal -= (positionsSubtotal * 0.07);
    }

    return grandTotal;
  }

  Map<String, double> poAmount(AdminSowAndPoController controller) {
    double total = 0;
    double deducted = 0;

    for (final model in controller.positionData) {
      final positionTotal = _calculatePositionTotal(
          model,
          controller.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC",
          adminSowAndPoController.sowDetailModel.value.eventDetails?.terms);

      final double estimate = positionTotal['estimate'] ?? 0;
      total += estimate;
    }
    deducted = (total * 0.07);

    return {"total": total, "deductedTax": deducted};
  }

  double calcEstimate(dynamic terms, dynamic appliedRate, double timeDiff,
      {bool afterFullTime = true,
      double overT = 0,
      PositionsDetails? position}) {
    // log(appliedRate);
    double halfDay = terms?.halfDayHours?.toDouble() ?? 0;
    double fullDay = terms?.fullDayHours?.toDouble() ?? 0;
    double overTime = terms?.overTimeHours?.toDouble() ?? 0;

    // Parse the UTC dates
    DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
    DateTime? break2 = DateTime.tryParse(position?.secondBreak ?? "");
    DateTime? break2In = DateTime.tryParse(position?.afterSecondBreakIn ?? "");

    double? hoursDifferenceBreak2;
    double? hoursDifferenceBreak1;
    if (position?.selectOption != "NA") {
      if (position?.selectOption != "meal provided") {
        if (break1 != null && break1In != null) {
          int differencebreak1 = break1In.difference(break1).inMilliseconds;
          int absoluteDifference1 = differencebreak1.abs();
          // Convert milliseconds to hours
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }

        if (break2 != null && break2In != null) {
          int differencebreak2 = break2In.difference(break2).inMilliseconds;
          int absoluteDifference2 = differencebreak2.abs();

          // Convert milliseconds to hours
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
      }
    }

    // Get the absolute value of the time difference

    double firstBreak = 0;
    double secondBreak = 0;
    if (position?.timeIn == "TBD" || position?.timeOut == "TBD") {
      firstBreak = 1;
    } else {
      firstBreak = hoursDifferenceBreak1 ?? 0;
      secondBreak = hoursDifferenceBreak2 ?? 0;
    }

    timeDiff -= (firstBreak + secondBreak);

    // log("halfDay $halfDay");
    double estimate = 0;

    // if (timeDiff == 0) {
    //   timeDiff = fullDay.toDouble();
    // }

    if (halfDay == 0 && fullDay == 0 && overTime == 0) {
      return 0;
    }

    if (afterFullTime) {
      if (timeDiff <= halfDay) {
        estimate = appliedRate * halfDay;
      } else if (timeDiff <= fullDay) {
        estimate = appliedRate * fullDay;
      } else if (timeDiff <= (fullDay + overTime)) {
        estimate = (appliedRate * fullDay) +
            ((timeDiff - fullDay) * (appliedRate * 1.5));
      } else {
        estimate = (appliedRate * fullDay) + //overlapHours
            overTime * (appliedRate * 1.5) + //overlapHours
            (timeDiff - fullDay - overTime) * (appliedRate * 2);
      }
    } else {
      double overtimePay = overT * (appliedRate * 1.5);
      if (timeDiff <= halfDay) {
        estimate = appliedRate * (halfDay - overT) + overtimePay;
      } else if (timeDiff <= fullDay) {
        estimate = appliedRate * (fullDay - overT) + overtimePay;
      } else if (timeDiff <= (fullDay + overTime)) {
        estimate = appliedRate * (fullDay - overT) +
            ((timeDiff - fullDay) * (appliedRate * 1.5)) +
            overtimePay;
      } else {
        estimate = appliedRate * (fullDay - overT) +
            overTime * (appliedRate * 1.5) +
            (timeDiff - fullDay - overTime) * (appliedRate * 2) +
            overtimePay;
      }
    }

    // log('Estimate: $estimate');
    return estimate;
  }

  Map<String, dynamic> getDifferenceInHours(
    String utcDate1,
    String utcDate2,
    String WA, {
    Terms? terms,
  }) {
    try {
      // 1. Validate inputs.
      if (utcDate1.isEmpty || utcDate2.isEmpty || WA.isEmpty) {
        throw Exception("Missing required inputs");
      }

      // 2. Parse the UTC date strings.
      DateTime? date1 = DateTime.tryParse(utcDate1);
      DateTime? date2 = DateTime.tryParse(utcDate2);
      if (date1 == null || date2 == null) {
        throw Exception("Invalid date format");
      }

      // 3. Adjust if date2 is before date1 (overnight shift adjustment).
      if (!date2.isAfter(date1)) {
        // If date2 is before or exactly equal to date1, add one day
        date2 = date2.add(const Duration(days: 1));
      }

      // 4. Calculate the total time difference in hours.
      int differenceInMs = date2.difference(date1).inMilliseconds;
      double totalHours = differenceInMs / (1000 * 60 * 60);
      double timeDiff = double.parse(totalHours.toStringAsFixed(2));

      // 5. Determine the "full day" and "half day" end times.
      // Convert the full day threshold (in hours) into milliseconds.
      int fullDayMilliseconds = (terms?.fullDayHours)! * 60 * 60 * 1000;

      int halfDayMilliseconds = (terms?.halfDayHours)! * 60 * 60 * 1000;

      // Use whichever comes first: date1 + fullDay or date2.
      DateTime candidateFullDay =
          date1.add(Duration(milliseconds: fullDayMilliseconds));
      DateTime fullTimeEnd =
          candidateFullDay.isBefore(date2) ? candidateFullDay : date2;

      DateTime candidateHalfTimeEnd =
          date1.add(Duration(milliseconds: halfDayMilliseconds));
      DateTime halfTimeEnd =
          candidateHalfTimeEnd.isBefore(date2) ? candidateHalfTimeEnd : date2;

      // 6. Determine the overtime window (midnight to 8 AM).
      // Decide which day's midnight to use: if the shift is at least 24 hours,
      // use the day of date1; otherwise, use the day of date2.
      const int dayInMs = 24 * 60 * 60 * 1000;
      DateTime midnight;
      if (date2.difference(date1).inMilliseconds >= dayInMs) {
        midnight = DateTime(date1.year, date1.month, date1.day);
      } else {
        midnight = DateTime(date2.year, date2.month, date2.day);
      }
      DateTime midnightTo6amStart = midnight;
      DateTime midnightTo6amEnd = midnight.add(const Duration(hours: 6));

      // 7. Calculate the effective overlap between the shift and the overtime window.
      // In the JavaScript version, the end of the overlap is taken as the earlier of
      // midnight+8 hours and fullTimeEnd.
      DateTime overlapStart =
          date1.isAfter(midnightTo6amStart) ? date1 : midnightTo6amStart;
      DateTime overlapEnd = fullTimeEnd.isBefore(midnightTo6amEnd)
          ? fullTimeEnd
          : midnightTo6amEnd;

      DateTime overlapHalfDayEnd = halfTimeEnd.isBefore(midnightTo6amEnd)
          ? halfTimeEnd
          : midnightTo6amEnd;

      double overtimeHours = 0.0;
      double overtimeHalfDay = 0.0;

      if (overlapEnd.isAfter(overlapStart)) {
        overtimeHours = overlapEnd.difference(overlapStart).inMilliseconds /
            (1000 * 60 * 60);
        overtimeHours = double.parse(overtimeHours.toStringAsFixed(2));

        overtimeHalfDay =
            overlapHalfDayEnd.difference(overlapStart).inMilliseconds /
                (1000 * 60 * 60);
        overtimeHalfDay = double.parse(overtimeHalfDay.toStringAsFixed(2));
      }

      // 8. Determine if the shift is "after full time"
      // (i.e. the full-time period ends before the overtime window begins).
      bool afterFullTime = !fullTimeEnd.isAfter(midnightTo6amStart);

      return {
        "timeDiff": timeDiff,
        "afterFullTime": afterFullTime,
        "overtime": overtimeHours,
        "overtimeHalfDay": overtimeHalfDay,
      };
    } catch (error) {
      // In case of any error, return safe defaults.
      return {
        "timeDiff": 0.00,
        "afterFullTime": true,
        "overtime": 0.00,
        "overtimeHalfDay": 0.00,
      };
    }
  }

  Map<String, dynamic> _calculatePositionTotal(
      PositionDataModel position, dynamic eventTimeZone, dynamic terms) {
    // Determine which rate to use
    final double rate;
    if (adminSowAndPoController.isCaliforniaEvent.value) {
      // For California events, use californiaContractorRate
      rate = position.californiaContractorRate?.toDouble() ??
          position.updatedContractorRate?.toDouble() ??
          position.contractorRate?.toDouble() ??
          0.0;
    } else {
      // For non-California events, use regular rate
      rate = position.updatedContractorRate?.toDouble() ??
          position.contractorRate?.toDouble() ??
          0.0;
    }

    bool isSplit = isClientAndConPosTermsDifferent(
      pos: position,
      isCalifornia: terms?.californiaContractorPO_SOW ?? false,
    );

    // Calculate break durations (keep existing break calculation code)
    double? hoursDifferenceBreak1;
    double? hoursDifferenceBreak2;
    if (isSplit) {
      DateTime? break1 = DateTime.tryParse(
          position.contractorFirstBreak ?? position.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(
          position.contractorAfterFirstBreakIn ??
              position.afterFirstBreakIn ??
              "");
      DateTime? break2 = DateTime.tryParse(
          position.contractorSecondBreak ?? position.secondBreak ?? "");
      DateTime? break2In = DateTime.tryParse(
          position.contractorAfterSecondBreakIn ??
              position.afterSecondBreakIn ??
              "");
      if (break1 != null && break1In != null) {
        int differencebreak1 = break1In.difference(break1).inMilliseconds;
        int absoluteDifference1 = differencebreak1.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
        // hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
      }

      if (break2 != null && break2In != null) {
        int differencebreak2 = break2In.difference(break2).inMilliseconds;
        int absoluteDifference2 = differencebreak2.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
        // hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
      }
    } else {
      DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
      DateTime? break1In = DateTime.tryParse(position.afterFirstBreakIn ?? "");
      DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
      DateTime? break2In = DateTime.tryParse(position.afterSecondBreakIn ?? "");
      if (break1 != null && break1In != null) {
        int differencebreak1 = break1In.difference(break1).inMilliseconds;
        int absoluteDifference1 = differencebreak1.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
        // hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
      }

      if (break2 != null && break2In != null) {
        int differencebreak2 = break2In.difference(break2).inMilliseconds;
        int absoluteDifference2 = differencebreak2.abs();
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
        // hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
      }
    }

    // Use JS calculation for PO
    Map<String, dynamic> result;

    if (adminSowAndPoController.isCaliforniaEvent.value) {
      // California PO calculation using JS
      if (isSplit) {
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForCaliforniaPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
          halfDayHoursData: 5,
          fullDayHours: 8,
          overTimeHours: 4,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.contractorActualStart ?? position.timeIn,
          timeOut: position.contractorActualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.contractorOT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorOT.toString(),
          givenDt: (position.contractorDT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorDT.toString(),
          givenMOt:
              (position.contractorActualMidnightOT?.toString().isEmpty ?? true)
                  ? "0"
                  : position.contractorActualMidnightOT.toString(),
          isFullDayPos:
              (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
        );
      } else {
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        result = _jsService.calcEstimateForCaliforniaPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
          halfDayHoursData: 5,
          fullDayHours: 8,
          overTimeHours: 4,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.actualStart ?? position.timeIn,
          timeOut: position.actualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.oT?.toString().isEmpty ?? true)
              ? "0"
              : position.oT.toString(),
          givenDt: (position.dT?.toString().isEmpty ?? true)
              ? "0"
              : position.dT.toString(),
          givenMOt: (position.actualMidnightOT?.toString().isEmpty ?? true)
              ? "0"
              : position.actualMidnightOT.toString(),
          isFullDayPos:
              (isFullDay && !isHalfDay && !isHourlyRate) ? true : false,
        );
      }
    } else {
      if (isSplit) {
        // Use contractor values when available for non-California
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;

        result = _jsService.calcEstimateForPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
              ? 0
              : (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          halfDayHoursData:
              (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          fullDayHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.fullDayHours
              : terms?.fullDayHours,
          overTimeHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.overTimeHours
              : terms?.overTimeHours,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.contractorActualStart ?? position.timeIn,
          timeOut: position.contractorActualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.contractorOT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorOT.toString(),
          givenDt: (position.contractorDT?.toString().isEmpty ?? true)
              ? "0"
              : position.contractorDT.toString(),
          givenMOt:
              (position.contractorActualMidnightOT?.toString().isEmpty ?? true)
                  ? "0"
                  : position.contractorActualMidnightOT.toString(),
        );
      } else {
        bool isFullDay = position.isFullDay ?? false;
        bool isHalfDay = (position.isHalfdayHours?.value ?? false)
            ? (position.positionTerms?.contractorHalfDayInc ??
                terms?.contractorHalfDayInc ??
                false)
            : false;
        bool isHourlyRate = position.positionTerms?.contractorHourlyRate ??
            terms?.contractorHourlyRate ??
            false;
        // Use regular values when contractor values not available
        result = _jsService.calcEstimateForPO(
          halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
              ? 0
              : (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          halfDayHoursData:
              (position.positionTerms?.termsForContractor ?? false)
                  ? position.positionTerms?.halfDayHours
                  : terms?.halfDayHours,
          fullDayHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.fullDayHours
              : terms?.fullDayHours,
          overTimeHours: (position.positionTerms?.termsForContractor ?? false)
              ? position.positionTerms?.overTimeHours
              : terms?.overTimeHours,
          appliedRate: rate,
          travelDays: position.traveldayDetails,
          isClient: false,
          timeIn: position.actualStart ?? position.timeIn,
          timeOut: position.actualEnd ?? position.timeOut,
          eventTimezone: eventTimeZone,
          numberOfHours: position.numberOfHours?.toDouble(),
          isHalfDay: isHalfDay,
          isHourlyRate: isHourlyRate,
          firstBreak: hoursDifferenceBreak1?.toInt() ?? 0,
          secondBreak: hoursDifferenceBreak2?.toInt() ?? 0,
          givenOt: (position.oT?.toString().isEmpty ?? true)
              ? "0"
              : position.oT.toString(),
          givenDt: (position.dT?.toString().isEmpty ?? true)
              ? "0"
              : position.dT.toString(),
          givenMOt: (position.actualMidnightOT?.toString().isEmpty ?? true)
              ? "0"
              : position.actualMidnightOT.toString(),
        );
      }
    }
    var mealHours = 0.0;
    // Calculate meal penalty
    if (isSplit) {
      mealHours = double.tryParse(position.contractorMealPenaltyHours ??
              position.mealPenaltyHours ??
              "0") ??
          0.0;
    } else {
      mealHours = double.tryParse(position.mealPenaltyHours ?? "0") ?? 0.0;
    }
    final mealPenalty = mealHours * rate * 1.5;

    // Add meal penalty to estimate
    final totalEstimate = (result["estimate"] ?? 0.0) + mealPenalty;

    return {
      "estimate": totalEstimate,
      "travelAmount": result["travelAmount"] ?? 0.0,
      "posname": position.positionName,
      "ftHour": result["ftHours"] ?? 0.0,
      "otHour": result["otHours"] ?? 0.0,
      "dtHours": result["dtHours"] ?? 0.0,
      "motHours": result["overT"] ?? 0.0,
      "totalHours": result["totalHours"] ?? 0.0,
    };
  }

  // Widget reimbursementList(SowDetailModel? data) {
  //   List<ReimbursementModel> reImbursement = [];

  //   // Grouping reimbursements by type
  //   final Map<String, int> groupedData = {};
  //   final Map<String, String> groupedIds = {};
  //   PositionDataModel positionsDetails = PositionDataModel();
  //   ContractorDetails contractorDetails =
  //       data?.contractorDetails ?? ContractorDetails();

  //   for (var item in data?.positionData ?? []) {
  //     for (var expense in item.reImbursement ?? []) {
  //       if (expense.reImbursementType != null &&
  //           expense.reImbursementStatus == "Accepted") {
  //         groupedData[expense.reImbursementCategoryType ?? ""] =
  //             (groupedData[expense.reImbursementCategoryType ?? ""] ?? 0) + 1;
  //         groupedIds[expense.id!] = expense.id!;
  //       }
  //     }
  //     if (item.reImbursement != null) {
  //       reImbursement.addAll(item.reImbursement!
  //           .where((expense) => expense.reImbursementStatus == "Accepted"));
  //     }
  //     positionsDetails = item;
  //   }

  //   final bool isEmpty = groupedData.isEmpty;

  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  //     margin: const EdgeInsets.only(bottom: 10),
  //     decoration: BoxDecoration(
  //       border: Border.all(color: pinkColor),
  //       borderRadius: BorderRadius.circular(5),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const SizedBox(height: 16),
  //         if (isEmpty)
  //           Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const CustomText(
  //                 text: "Reimbursable Expenses: ",
  //                 textColor: whiteColor,
  //                 fontWeight: FontWeight.w500,
  //                 textSize: 12,
  //               ),
  //               SizedBox(
  //                 width: 8.w,
  //               ),
  //               const CustomText(
  //                 text: "N/A",
  //                 textColor: whiteColor,
  //                 fontWeight: FontWeight.w500,
  //                 textSize: 12,
  //               ),
  //             ],
  //           )
  //         else
  //           const CustomText(
  //             text: "Reimbursable Expenses: ",
  //             textColor: whiteColor,
  //             fontWeight: FontWeight.w500,
  //             textSize: 12,
  //           ),
  //         const SizedBox(height: 12),
  //         if (!isEmpty)
  //           // ...groupedData.entries.map((entry) {
  //           //   return Padding(
  //           //     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //           //     child: Row(
  //           //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           //       children: [
  //           //         Text(
  //           //           "${entry.key}:",
  //           //           style: const TextStyle(
  //           //             color: Colors.white,
  //           //             fontSize: 16,
  //           //             fontWeight: FontWeight.bold,
  //           //           ),
  //           //         ),
  //           //         Container(
  //           //           padding: const EdgeInsets.symmetric(
  //           //               horizontal: 12, vertical: 6),
  //           //           decoration: BoxDecoration(
  //           //             color: Colors.cyanAccent,
  //           //             borderRadius: BorderRadius.circular(8),
  //           //           ),
  //           //           child: Text(
  //           //             "${entry.value}",
  //           //             style: const TextStyle(
  //           //               color: Colors.black,
  //           //               fontSize: 14,
  //           //               fontWeight: FontWeight.bold,
  //           //             ),
  //           //           ),
  //           //         ),
  //           //       ],
  //           //     ),
  //           //   );
  //           // }),
  //           Wrap(
  //             spacing: 10,
  //             runSpacing: 10,
  //             children: groupedData.entries.map((expense) {
  //               return GestureDetector(
  //                 onTap: () async {
  //                   Get.toNamed(Routes.adminReimbursementSOW, arguments: {
  //                     'reimbursementData': reImbursement,
  //                     "positionData": positionsDetails,
  //                     "ConractorData": contractorDetails,
  //                     "sessionId": adminSowAndPoController.sessionId.value,
  //                     "eventId": adminSowAndPoController.eventId.value,
  //                   });
  //                 },
  //                 child: Container(
  //                   padding:
  //                       const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                   decoration: BoxDecoration(
  //                     color: nameColor,
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   child: CustomText(
  //                     text: "${expense.key} : ${expense.value}",
  //                     textColor: blackColor,
  //                     textSize: 10,
  //                   ),
  //                 ),
  //               );
  //             }).toList(),
  //           ),
  //         const SizedBox(height: 16),
  //         if (!isEmpty)
  //           Wrap(
  //             spacing: 10,
  //             runSpacing: 10,
  //             children: groupedIds.entries.map((expense) {
  //               return GestureDetector(
  //                 onTap: () async {
  //                   Get.toNamed(Routes.adminReimbursementSOW, arguments: {
  //                     'reimbursementData': reImbursement,
  //                     "positionData": positionsDetails,
  //                     "ConractorData": contractorDetails,
  //                     "sessionId": adminSowAndPoController.sessionId.value,
  //                     "eventId": adminSowAndPoController.eventId.value,
  //                   });
  //                 },
  //                 child: Container(
  //                   padding:
  //                       const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //                   decoration: BoxDecoration(
  //                     color: pinkColor,
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   child: CustomText(
  //                     text: expense.key,
  //                     textColor: blackColor,
  //                     textSize: 8,
  //                   ),
  //                 ),
  //               );
  //             }).toList(),
  //           ),
  //         const SizedBox(height: 16),
  //       ],
  //     ),
  //   );
  // }
  Widget reimbursementList(SowDetailModel? data) {
    // Get reimbursements from API response - filter only accepted
    final reimbursements = data?.reimbursements ?? [];
    final acceptedReimbursements = reimbursements
        .where((r) => r.reImbursementStatus == "Accepted")
        .toList();

    // Get deductions from API response
    final deductions = data?.deductions ?? [];

    final bool isReimbursementEmpty = acceptedReimbursements.isEmpty;
    final bool isDeductionEmpty = deductions.isEmpty;

    return Column(
      children: [
        // Payment Schedule (existing)
        // Container(
        //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        //   margin: const EdgeInsets.only(bottom: 10),
        //   decoration: BoxDecoration(
        //       border: Border.all(color: pinkColor),
        //       borderRadius: BorderRadius.circular(5)),
        //   child: const Row(
        //     children: [
        //       Expanded(
        //           child: CustomText(
        //         text: 'Payment Schedule',
        //         textColor: whiteColor,
        //         fontWeight: FontWeight.w500,
        //         textSize: 10,
        //       )),
        //       Expanded(
        //           child: CustomText(
        //         text:
        //             'Expect payment within (14) days of invoice submission after Gusto Profile Setup',
        //         textColor: whiteColor,
        //         fontWeight: FontWeight.w500,
        //         textSize: 10,
        //       )),
        //     ],
        //   ),
        // ),

        // Reimbursable Expenses Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 130,
                child: CustomText(
                  text: "Reimbursable Expenses",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 10,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: isReimbursementEmpty
                    ? Row(
                        children: [
                          const CustomText(
                            text: "N/A",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                          const Spacer(),
                          _buildAddButton(
                            label: "Add Reimbursement",
                            onTap: () => _navigateToAddReimbursement(),
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...acceptedReimbursements.map((reimbursement) {
                            final date = _formatDate(reimbursement.expanseDate);
                            final category =
                                reimbursement.reImbursementCategoryType ??
                                    "Other";
                            final amount = reimbursement.approvedAmount ?? 0;

                            return GestureDetector(
                              onTap: () => _navigateToReimbursementDetails(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: pinkColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: CustomText(
                                  text: "$date - $category - \$$amount",
                                  textColor: blackColor,
                                  textSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }),
                          _buildAddButton(
                            label: "Add Reimbursement",
                            onTap: () => _navigateToAddReimbursement(),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),

        // Deductions Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 130,
                child: CustomText(
                  text: "Deductions",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 10,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: isDeductionEmpty
                    ? Row(
                        children: [
                          const CustomText(
                            text: "N/A",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                          const Spacer(),
                          _buildAddButton(
                            label: "Add Deduction",
                            onTap: () => _navigateToAddDeduction(),
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...deductions.map((deduction) {
                            final category =
                                deduction.deductionCategoryType ?? "Other";
                            final amount = deduction.deductionAmount ?? 0;

                            return GestureDetector(
                              onTap: () => _navigateToDeductionDetails(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: pinkColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: CustomText(
                                  text: "$category - \$$amount",
                                  textColor: blackColor,
                                  textSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }),
                          _buildAddButton(
                            label: "Add Deduction",
                            onTap: () => _navigateToAddDeduction(),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

// Helper: Build Add Button
  Widget _buildAddButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: mustardYellowColor,
          borderRadius: BorderRadius.circular(5),
        ),
        child: CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

// Helper: Format Date
  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final date = DateTime.tryParse(dateStr);
      if (date == null) return dateStr;
      return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateStr;
    }
  }

// Navigation: Add Reimbursement
  void _navigateToAddReimbursement() {
    final sowDetailModel = adminSowAndPoController.sowDetailModel.value;
    final contractor = sowDetailModel.contractorDetails;

    // Show position selection dialog first
    _showPositionSelectionDialog(
      isForReimbursement: true,
      contractorId: contractor?.id ?? '',
      contractorName: contractor?.contractorName ?? '',
    );
  }

// Navigation: Reimbursement Details
  void _navigateToReimbursementDetails() {
    final sowDetailModel = adminSowAndPoController.sowDetailModel.value;
    final contractor = sowDetailModel.contractorDetails;

    final contractorReimbursements = reimbursementDeductionController
            ?.reimbursements
            .where((r) => r.contractorId == contractor?.id)
            .toList() ??
        [];

    reimbursementDeductionController?.isDataModified.value = false;

    Get.toNamed(
      Routes.reimbursementDetailScreen,
      arguments: {
        'contractorName': contractor?.contractorName ?? '',
        'contractorId': contractor?.id ?? '',
        'eventId': adminSowAndPoController.eventId.value,
        'reimbursements': contractorReimbursements,
        'isFromPO': true,
      },
    )?.then((_) {
      if (reimbursementDeductionController?.isDataModified.value == true) {
        adminSowAndPoController.hitPoDetailApi(assignedContractor);
        Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(
                eventIds: adminSowAndPoController.eventId.value ?? '');
        reimbursementDeductionController?.isDataModified.value = false;
      }
    });
  }

// Navigation: Add Deduction
  void _navigateToAddDeduction() {
    final sowDetailModel = adminSowAndPoController.sowDetailModel.value;
    final contractor = sowDetailModel.contractorDetails;

    // Show position selection dialog first
    _showPositionSelectionDialog(
      isForReimbursement: false,
      contractorId: contractor?.id ?? '',
      contractorName: contractor?.contractorName ?? '',
    );
  }

// Navigation: Deduction Details
  void _navigateToDeductionDetails() {
    final sowDetailModel = adminSowAndPoController.sowDetailModel.value;
    final contractor = sowDetailModel.contractorDetails;

    final contractorDeductions = reimbursementDeductionController?.deductions
            .where((d) => d.contractorId == contractor?.id)
            .toList() ??
        [];

    reimbursementDeductionController?.isDataModified.value = false;

    Get.toNamed(
      Routes.deductionDetailScreen,
      arguments: {
        'contractorName': contractor?.contractorName ?? '',
        'contractorId': contractor?.id ?? '',
        'eventId': adminSowAndPoController.eventId.value,
        'positionId': null,
        'deductions': contractorDeductions,
      },
    )?.then((_) {
      if (reimbursementDeductionController?.isDataModified.value == true) {
        adminSowAndPoController.hitPoDetailApi(assignedContractor);
        Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(
                eventIds: adminSowAndPoController.eventId.value ?? '');
        reimbursementDeductionController?.isDataModified.value = false;
      }
    });
  }

  double calculateEstimateSow(dynamic model, num rate, double hours,
      double overT, double overF, double? breakHours) {
    final terms =
        adminSowAndPoController.sowDetailModel.value.eventDetails?.terms;
    final doubleRate = rate.toDouble();
    try {
      bool isFullDay = model.isFullDay ?? false;
      bool isHalfDay = (model.isHalfdayHours?.value ?? false)
          ? (model.positionTerms?.contractorHalfDayInc ??
              terms?.contractorHalfDayInc ??
              false)
          : false;
      bool isHourlyRate = model.positionTerms?.contractorHourlyRate ??
          terms?.contractorHourlyRate ??
          false;
      final result = _jsService.calcEstimateSowJs(
        halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
            ? 0
            : (model.positionTerms?.termsForContractor ?? false)
                ? model.positionTerms?.halfDayHours
                : terms?.halfDayHours,
        halfDayHoursData: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.halfDayHours
            : terms?.halfDayHours,
        fullDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.fullDayHours
            : terms?.fullDayHours,
        overTimeHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.overTimeHours
            : terms?.overTimeHours,
        appliedRate: doubleRate,
        travelDays: model.traveldayDetails,
        isClient: false,
        timeIn: model.timeIn,
        timeOut: model.timeOut,
        eventTimezone: adminSowAndPoController
            .sowDetailModel.value.eventDetails?.eventTimeZone,
        numberOfHours: model.numberOfHours?.toDouble(),
        isHalfDay: isHalfDay,
        isHourlyRate: isHourlyRate,
        firstBreak: breakHours?.toInt() ?? 0,
      );
      return result['totalEstimate'] ?? 0;
    } catch (e) {
      print('JS calculation failed, falling back to Dart: $e');
      return 0;
    }
  }

  double getTravelDaysPay(dynamic model, num rate, double hours, double overT,
      double overF, double? breakHours) {
    final terms =
        adminSowAndPoController.sowDetailModel.value.eventDetails?.terms;
    final doubleRate = rate.toDouble();
    try {
      final travalAmountSow = _jsService.getTravelDaysPay(
        halfDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.halfDayHours
            : terms?.halfDayHours,
        fullDayHours: (model.positionTerms?.termsForContractor ?? false)
            ? model.positionTerms?.fullDayHours
            : terms?.fullDayHours,
        // overTimeHours: (model.positionTerms?.termsForContractor ?? false)
        //     ? model.positionTerms?.overTimeHours
        //     : terms?.overTimeHours,
        appliedRate: doubleRate,
        travelDays: model.traveldayDetails,
        isClient: false,
        timeIn: model.timeIn,
        timeOut: model.timeOut,
        eventTimezone: adminSowAndPoController
            .sowDetailModel.value.eventDetails?.eventTimeZone,
        numberOfHours: model.numberOfHours?.toDouble(),
        // isHalfDay: isHalfDay,
        // isHourlyRate: isHourlyRate,
        // firstBreak: breakHours?.toInt() ?? 0,
      );
      return travalAmountSow['totalTravelDay'] ?? 0;
    } catch (e) {
      print('JS calculation failed, falling back to Dart: $e');
      return 0;
    }
  }

  double calculateCaliforniaEstimateSow(dynamic model, num rate, double hours,
      double overT, double overF, double? breakHours) {
    final terms =
        adminSowAndPoController.sowDetailModel.value.eventDetails?.terms;
    final californiaRate = rate.toDouble();

    bool isFullDay = model.isFullDay ?? false;
    bool isHalfDay = (model.isHalfdayHours?.value ?? false)
        ? (model.positionTerms?.contractorHalfDayInc ??
            terms?.contractorHalfDayInc ??
            false)
        : false;
    bool isHourlyRate = model.positionTerms?.contractorHourlyRate ??
        terms?.contractorHourlyRate ??
        false;

    final result = _jsService.calcEstimateCaliforniaSowJs(
      halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate) ? 0 : 5,
      halfDayHoursData: 5,
      fullDayHours: 8,
      overTimeHours: 4,
      appliedRate: californiaRate,
      travelDays: model.traveldayDetails,
      isClient: false,
      timeIn: model.timeIn,
      timeOut: model.timeOut,
      eventTimezone: adminSowAndPoController
          .sowDetailModel.value.eventDetails?.eventTimeZone,
      numberOfHours: model.numberOfHours?.toDouble(),
      isHalfDay: isHalfDay,
      isHourlyRate: isHourlyRate,
      firstBreak: breakHours?.toInt() ?? 0,
    );
    return result['totalEstimate'] ?? 0;
  }

  void updateCaliforniaRateLocally(
      PositionDataModel model, double appliedContractorRate) {
    // Calculate CA rate based on conditions
    double newCARate;

    // Check the three conditions (with OR logic)
    bool condition1ContractorHourlyRate =
        model.positionTerms?.contractorHourlyRate ?? false;
    bool condition2ContractorHalfDay =
        model.positionTerms?.contractorHalfDayInc ?? false;

    // Calculate time difference
    double timeDiff = 0;
    if (model.timeIn != null &&
        model.timeOut != null &&
        model.timeIn != "TBD" &&
        model.timeOut != "TBD") {
      String timeIn = model.timeIn!;
      String timeOut = model.timeOut!;

      final timeDiffData = getDifferenceInHours(
        timeIn,
        timeOut,
        model.selectOption ?? "",
        terms:
            adminSowAndPoController.sowDetailModel.value.eventDetails?.terms!,
      );
      timeDiff = timeDiffData['timeDiff'] ?? 0;
    } else if (model.numberOfHours != null) {
      timeDiff = model.numberOfHours!.toDouble();
    }

    bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;
    bool isFullDay = model.isFullDay ?? false;
    // Apply conditions
    // if (contractorHourlyRateOn ||
    //     contractorHalfDayOn ||
    //     timeDiffLessThanOrEqual5) {
    //   newCARate = appliedContractorRate; // Equal to applied contractor rate
    // } else {
    //   newCARate = (appliedContractorRate * 10) / 11; // Apply formula
    // }

    if (condition3TimeDiffLessThanOrEqual5) {
      // For <= 5 hours case
      if (isFullDay &&
          !condition1ContractorHourlyRate &&
          !condition2ContractorHalfDay) {
        // Default full day is true and hourly/half-day are disabled
        newCARate = (appliedContractorRate * 10) / 11; // California rate
      } else {
        // Others: contractor rate == California rate
        newCARate = appliedContractorRate;
      }
    } else {
      // For > 5 hours case
      if (condition1ContractorHourlyRate ||
          condition2ContractorHalfDay ||
          condition3TimeDiffLessThanOrEqual5) {
        newCARate = appliedContractorRate;
      } else {
        newCARate = (appliedContractorRate * 10) / 11;
      }
    }

    // Update the model locally only
    model.californiaContractorRate = double.parse(newCARate.toStringAsFixed(2));
  }

  double calculateSubtotal(
      AdminSowAndPoController controller, Map<String, double> groupedAmounts) {
    double total = 0;

    for (final model in controller.positionData) {
      final positionTotal = _calculatePositionTotal(
          model,
          controller.sowDetailModel.value.eventDetails?.eventTimeZone ?? "UTC",
          controller.sowDetailModel.value.eventDetails?.terms);

      final double estimate = positionTotal['estimate'] ?? 0;
      total += estimate;
    }

    return total;
  }

  bool isClientAndConPosTermsDifferent({
    required PositionDataModel pos, // Add type here
    bool isCalifornia = false,
  }) {
    if (isCalifornia) {
      return true;
    }
    final termsForContractor =
        isCalifornia ? false : (pos.positionTerms?.termsForContractor ?? false);
    return (pos.positionTerms?.termsForClient ?? false) != termsForContractor ||
        (pos.positionTerms?.clientHourlyRate ?? false) !=
            (pos.positionTerms?.contractorHourlyRate ?? false) ||
        (pos.positionTerms?.clientHalfDayInc ?? false) !=
            (pos.positionTerms?.contractorHalfDayInc ?? false);
  }

  double _calculateGrandTotalPONew(
    double positionsSubtotal,
    double totalReimbursements,
    double totalDeductions,
  ) {
    double grandTotal = positionsSubtotal;

    // Add reimbursements
    grandTotal += totalReimbursements;

    // Subtract deductions
    grandTotal -= totalDeductions;

    // Apply non-resident tax if applicable (California 1099 contractors)
    if (adminSowAndPoController
                .sowDetailModel.value.contractorDetails?.contractorType
                ?.toLowerCase() ==
            "1099" &&
        adminSowAndPoController.isCaliforniaEvent.value &&
        adminSowAndPoController.isPoDeducted.value) {
      grandTotal -= (positionsSubtotal * 0.07);
    }

    return grandTotal;
  }

  void _showPositionSelectionDialog({
    required bool isForReimbursement,
    required String contractorId,
    required String contractorName,
  }) {
    String? selectedPositionId;
    String? selectedPositionName;
    String? positionName;
    bool isPositionDropdownOpen = false;
    List<Map<String, String>> positions = [];
    String? selectedPositionStartDate;

    Get.dialog(
      Dialog(
        backgroundColor: blackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor, width: 2),
        ),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        text: isForReimbursement
                            ? "Add Reimbursement"
                            : "Add Deduction",
                        textColor: greenColor,
                        textSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close, color: whiteColor),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  // Select Position
                  const CustomText(
                    text: "Select Position *",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                  SizedBox(height: 1.h),

                  // Position Dropdown Field
                  InkWell(
                    onTap: () {
                      // Load positions filtered by current contractor
                      positions = [];
                      final positionsController =
                          Get.find<AdminApprovedEventAndPositionsController>();

                      for (var session in positionsController.sessionsList) {
                        final sessionId = session.sId ?? '';
                        final sessionPositions =
                            positionsController.sessionPositions[sessionId] ??
                                [];

                        for (var position in sessionPositions) {
                          // Filter: only show positions assigned to this contractor
                          final posContractorId =
                              position.assignedContractor?.id ?? '';

                          if (position.isBackupPosition != true &&
                              contractorId.isNotEmpty &&
                              posContractorId == contractorId) {
                            // Convert date to yyyy-MM-dd format
                            String formattedStartDate = '';
                            if (position.startDate != null &&
                                position.startDate!.isNotEmpty) {
                              try {
                                final parsedDate =
                                    DateTime.parse(position.startDate!);
                                formattedStartDate =
                                    "${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
                              } catch (e) {
                                formattedStartDate = position.startDate ?? '';
                              }
                            }

                            positions.add({
                              'id': position.sId ?? '',
                              'name':
                                  position.positionName ?? 'Unknown Position',
                              'positionOrder':
                                  position.positionOrder.toString(),
                              'sessionName':
                                  session.sessionName ?? 'Unknown Session',
                              'startDate': formattedStartDate,
                              'contractorId':
                                  position.assignedContractor?.id ?? '',
                              'contractorName': _getContractorDisplayName(
                                  position.assignedContractor),
                            });
                          }
                        }
                      }

                      setState(() {
                        isPositionDropdownOpen = !isPositionDropdownOpen;
                      });
                    },
                    child: Container(
                      height: 6.h,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: whiteColor.withOpacity(0.8),
                          width: 0.8,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              selectedPositionName ?? "Select Position",
                              style: TextStyle(
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: selectedPositionName == null
                                    ? lightWhiteColor
                                    : whiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isPositionDropdownOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Position Dropdown List
                  if (isPositionDropdownOpen && positions.isNotEmpty) ...[
                    SizedBox(height: 1.h),
                    Container(
                      constraints: BoxConstraints(maxHeight: 40.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        itemCount: positions.length,
                        itemBuilder: (context, index) {
                          final position = positions[index];

                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedPositionId = position['id'];
                                positionName = position['name'];
                                selectedPositionName =
                                    '${position['name'] ?? ""}'
                                    '${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""} - ${_formatDateString(position['startDate'] ?? '')}';
                                isPositionDropdownOpen = false;
                                selectedPositionStartDate =
                                    position['startDate'];
                              });
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 1.h),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: pinkColor.withOpacity(0.5)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "${position['name'] ?? ""}"
                                        "${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""}",
                                    textColor: whiteColor,
                                    textSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  SizedBox(height: 0.3.h),
                                  CustomText(
                                    text:
                                        'Date: ${_formatDateString(position['startDate'] ?? '')}',
                                    textColor: greenColor,
                                    textSize: 9,
                                  ),
                                  SizedBox(height: 0.3.h),
                                  CustomText(
                                    text: (position['contractorName'] != null &&
                                            position['contractorName']!
                                                .isNotEmpty)
                                        ? 'Contractor: ${position['contractorName']}'
                                        : 'Contractor: Not assigned',
                                    textColor:
                                        (position['contractorName'] != null &&
                                                position['contractorName']!
                                                    .isNotEmpty)
                                            ? whiteColor.withOpacity(0.7)
                                            : Colors.orange.withOpacity(0.7),
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  if (isPositionDropdownOpen && positions.isEmpty) ...[
                    SizedBox(height: 1.h),
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: const Center(
                        child: CustomText(
                          text: "No positions available for this contractor",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // Create Button
                  InkWell(
                    onTap: () {
                      // Validation: Position is mandatory
                      if (selectedPositionId == null) {
                        Get.snackbar(
                          'Validation Error',
                          'Please select a position',
                          backgroundColor: Colors.red,
                          colorText: whiteColor,
                          snackPosition: SnackPosition.TOP,
                        );
                        return;
                      }

                      Get.back();

                      // Navigate to appropriate screen
                      reimbursementDeductionController?.isDataModified.value =
                          false;

                      if (isForReimbursement) {
                        final contractorReimbursements =
                            reimbursementDeductionController?.reimbursements
                                    .where(
                                        (r) => r.contractorId == contractorId)
                                    .toList() ??
                                [];

                        Get.toNamed(
                          Routes.reimbursementDetailScreen,
                          arguments: {
                            'contractorName': contractorName,
                            'contractorId': contractorId,
                            'eventId': adminSowAndPoController.eventId.value,
                            'positionId': selectedPositionId,
                            'positionName': positionName,
                            'positionStartDate': selectedPositionStartDate,
                            'reimbursements': contractorReimbursements,
                            'isFromPO': true,
                            'isNewDraft': true,
                          },
                        )?.then((_) {
                          if (reimbursementDeductionController
                                  ?.isDataModified.value ==
                              true) {
                            adminSowAndPoController
                                .hitPoDetailApi(assignedContractor);
                            Get.find<AdminApprovedEventAndPositionsController>()
                                .fetchSessionPositions(
                                    eventIds:
                                        adminSowAndPoController.eventId.value ??
                                            '');
                            reimbursementDeductionController
                                ?.isDataModified.value = false;
                          }
                        });
                      } else {
                        final contractorDeductions =
                            reimbursementDeductionController?.deductions
                                    .where(
                                        (d) => d.contractorId == contractorId)
                                    .toList() ??
                                [];

                        Get.toNamed(
                          Routes.deductionDetailScreen,
                          arguments: {
                            'contractorName': contractorName,
                            'contractorId': contractorId,
                            'eventId': adminSowAndPoController.eventId.value,
                            'positionId': selectedPositionId,
                            'positionName': positionName,
                            'positionStartDate': selectedPositionStartDate,
                            'deductions': contractorDeductions,
                            'isNewDraft': true,
                          },
                        )?.then((_) {
                          if (reimbursementDeductionController
                                  ?.isDataModified.value ==
                              true) {
                            adminSowAndPoController
                                .hitPoDetailApi(assignedContractor);
                            Get.find<AdminApprovedEventAndPositionsController>()
                                .fetchSessionPositions(
                                    eventIds:
                                        adminSowAndPoController.eventId.value ??
                                            '');
                            reimbursementDeductionController
                                ?.isDataModified.value = false;
                          }
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: CustomText(
                          text: isForReimbursement
                              ? "Create Reimbursement"
                              : "Create Deduction",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return '';

    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      return contractor.preferredName!;
    }

    final firstName = contractor.firstName ?? '';
    final lastName = contractor.lastName ?? '';
    return '$firstName $lastName'.trim();
  }

  String _formatDateString(String date) {
    if (date.isEmpty) return '';

    try {
      if (date.contains('/')) {
        return date;
      }

      if (date.contains('-')) {
        final parsedDate = DateTime.parse(date);
        final outputFormat = DateFormat('E MM/dd/yyyy');
        return outputFormat.format(parsedDate);
      }

      final parsedDate = DateTime.parse(date);
      final outputFormat = DateFormat('E MM/dd/yyyy');
      return outputFormat.format(parsedDate);
    } catch (e) {
      return date;
    }
  }
}
