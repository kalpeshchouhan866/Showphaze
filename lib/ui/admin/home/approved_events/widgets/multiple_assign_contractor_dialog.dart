import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/assign_contractors_of_opportunity.dart';

import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_controller.dart';
import 'package:showphaze/ui/admin/airport_filter_widget/airport_filter_dialog.dart';

import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_coordinator_controller.dart';

import 'package:showphaze/ui/admin/widget/add_new_user_dialog.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';

import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../../contractors/contractors_controlller.dart';
import '../../../widget/edit_contractor_dialog.dart';
import '../controller/admin_approved_event_and_positions_controller.dart';
import '../helpers/contact_info_popup_helper.dart';
import '../helpers/sms_consent_helper.dart';

class MutipleAssignContractorDialog extends StatefulWidget {
  final String sessionName;
  final String sessionId;
  final String eventId;
  final bool isFreelanceEC;
  const MutipleAssignContractorDialog({
    super.key,
    required this.sessionName,
    required this.eventId,
    required this.sessionId,
    this.isFreelanceEC = false,
  });

  @override
  State<MutipleAssignContractorDialog> createState() =>
      _MutipleAssignContractorDialogState();
}

class _MutipleAssignContractorDialogState
    extends State<MutipleAssignContractorDialog> {
  // final submittedEventsController = Get.put(SubmittedEventsController());
  final adminApprovedEventCoordinatorController =
      Get.put(AdminApprovedEventCoordinatorController());
  final buildYourEventController = Get.put(BuildYourEventController());
  final approvedEventController = Get.put(AdminApprovedEventController());
  final airportFilterController = Get.put(AirportFilterController());

  String? selectedValue;
  // String? selectedContractor;

  @override
  void initState() {
    super.initState();
    approvedEventController.contractorsOfOpportunityList.clear();
    approvedEventController.assignedContractorsOfPositionsList.clear();
    approvedEventController.assignedContractorsCombineList.clear();
    approvedEventController.getAllContractorsList.clear();
    approvedEventController.holdDownBookingList.clear();
    approvedEventController.scheduledConflictList.clear();
    approvedEventController.warningContractor.clear();
    approvedEventController.isAllContractor.value = true;
    approvedEventController.selectedContractor.value = '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      airportFilterController.preferredSelectedAirport.clear();
      airportFilterController.otherSelectedAirport.clear();
    });
    airportFilterController.airportRadius.value = 50;
    airportFilterController.isSameAirport.value = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      approvedEventController.hitGetContractorsOfOpportunityAPI();
      approvedEventController.hitGetAssignedContractorsOfPositionsAPI();
      // if (!widget.isFreelanceEC) {
      airportFilterController.hitGetAllAirportsApi();
      // }
      approvedEventController.hitGetAllContractorsApi();
    });
    // Get assignedByName from the last selected position
    // if(widget.isFreelanceEC){
    String? assignedByName;
    if (buildYourEventController.positionsSelection.isNotEmpty) {
      final lastPosition = buildYourEventController.positionsSelection.last;
      assignedByName = lastPosition.assignedByName;

      if (assignedByName == null && lastPosition.assignedBy is AssignedBy) {
        assignedByName = (lastPosition.assignedBy as AssignedBy).fullName;
      }
    }
    // }else{
    //   assignedByName = buildYourEventController
    //         .positionsSelection.isNotEmpty
    //     ? buildYourEventController.positionsSelection.last.assignedBy?.fullName
    //     : null;
    // }

    // Fix for "null null" or empty/invalid names
    bool isInvalidName(String? name) =>
        name == null ||
        name.trim().isEmpty ||
        name.trim().toLowerCase() == "null" ||
        name.trim().toLowerCase() == "null null";

    if (isInvalidName(assignedByName)) {
      final userModel = Get.find<Storage>().restoreUserData();
      String firstName = userModel.firstName ?? "";
      String lastName = userModel.lastName ?? "";
      String fullName = [firstName, lastName]
          .where((s) => s.trim().isNotEmpty && s.trim().toLowerCase() != "null")
          .join(" ")
          .trim();

      if (fullName.isEmpty) {
        // If both firstName and lastName are empty or "null", use name
        fullName = (userModel.name ?? "").trim();
      }
      assignedByName = fullName;
    }
    selectedValue = assignedByName;
  }

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    // Get the positions and sort by date if needed

// Group positions by date for display purposes
    Map<String, List<PositionsDetails>> groupedPositions = {};
    for (var position in buildYourEventController.positionsSelection) {
      final date = position.startDate ?? 'Unknown Date';
      groupedPositions.putIfAbsent(date, () => []).add(position);
    }

// Create a list of widgets with date headers and position tables
    List<Widget> table = [
      Stack(
        children: [
          ScrollbarTheme(
            data: ScrollbarThemeData(
              interactive: true, // Allow dragging the scrollbar thumb
              thumbVisibility:
                  WidgetStateProperty.all(true), // Always show thumb
              trackVisibility:
                  WidgetStateProperty.all(true), // Show track for border
              radius:
                  const Radius.circular(4.0), // Rounded thumb for compact look
              thumbColor: WidgetStateProperty.all(
                  const Color(0xFFD175B6)), // Pink thumb
              thickness:
                  WidgetStateProperty.all(6.0), // 1.5x default (~6.0 * 1.5)
              minThumbLength: 24.0, // Half of default (~48.0)
              trackBorderColor: WidgetStateProperty.all(
                Colors.white.withOpacity(0.3), // Thin, transparent white border
              ),
              trackColor: WidgetStateProperty.all(
                Colors.black.withOpacity(0.1), // Subtle track background
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: () {
                      List<Widget> widgets = [];
                      int serialNumber = 1;

                      // Define fixed widths for each column
                      const double srNoWidth = 40;
                      const double positionNameWidth = 150;
                      const double sessionWidth = 100;
                      const double contractorWidth = 150;
                      const double assignedByWidth = 120;

                      // Column headers (once)
                      widgets.add(
                        DataTable(
                          headingRowColor: WidgetStateProperty.all(pinkColor),
                          headingTextStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          dataRowColor: WidgetStateProperty.all(Colors.black),
                          border: const TableBorder.symmetric(
                            inside: BorderSide(color: pinkColor, width: 0.2),
                            outside: BorderSide(color: pinkColor, width: 0.5),
                          ),
                          columns: const [
                            DataColumn(
                              label: SizedBox(
                                width: srNoWidth,
                                child: Center(
                                  child: CustomText(
                                    text: 'Sr No.',
                                    textSize: 9,
                                    textColor: whiteColor,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: SizedBox(
                                width: positionNameWidth,
                                child: Center(
                                  child: CustomText(
                                    text: 'Position Name',
                                    textSize: 9,
                                    textColor: whiteColor,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: SizedBox(
                                width: sessionWidth,
                                child: Center(
                                  child: CustomText(
                                    text: 'Session',
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: SizedBox(
                                width: contractorWidth,
                                child: Center(
                                  child: CustomText(
                                    textColor: whiteColor,
                                    text: 'Assigned Contractor',
                                    textSize: 9,
                                  ),
                                ),
                              ),
                            ),
                            DataColumn(
                              label: SizedBox(
                                width: assignedByWidth,
                                child: Center(
                                  child: CustomText(
                                    text: 'Assigned By',
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          rows: const [], // Header-only table
                        ),
                      );

                      // Grouped data by date
                      groupedPositions.forEach((date, positions) {
                        // Date header
                        widgets.add(
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
                            color: Colors.grey[900],
                            child: CustomText(
                              text: CustomWidgets.formattedStringDates(date),
                              textSize: 11,
                              textColor: whiteColor,
                              fontWeight: FontWeight.bold,
                              textAlign: TextAlign.left,
                            ),
                          ),
                        );

                        // Data rows for this date
                        widgets.add(
                          DataTable(
                            headingRowHeight: 0, // No headers
                            dataRowColor: WidgetStateProperty.all(Colors.black),
                            border: const TableBorder.symmetric(
                              inside: BorderSide(color: pinkColor, width: 0.2),
                              outside: BorderSide(color: pinkColor, width: 0.5),
                            ),
                            columns: [
                              DataColumn(label: Container(width: srNoWidth)),
                              DataColumn(
                                  label: Container(width: positionNameWidth)),
                              DataColumn(label: Container(width: sessionWidth)),
                              DataColumn(
                                  label: Container(width: contractorWidth)),
                              DataColumn(
                                  label: Container(width: assignedByWidth)),
                            ],
                            rows: positions.map((pos) {
                              final currentSerial = serialNumber++;
                              return DataRow(
                                cells: [
                                  DataCell(
                                    SizedBox(
                                      width: srNoWidth,
                                      child: Center(
                                        child: CustomText(
                                          text: '$currentSerial',
                                          textSize: 9,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    SizedBox(
                                      width: positionNameWidth,
                                      child: Center(
                                        child: CustomText(
                                          text: "${pos.positionName ?? ""}"
                                              "${pos.positionOrder != null && pos.positionOrder != 0 ? " -${pos.positionOrder}" : ""}",
                                          textSize: 9,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    SizedBox(
                                      width: sessionWidth,
                                      child: Center(
                                        child: CustomText(
                                          text: widget.sessionName,
                                          textSize: 9,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    SizedBox(
                                      width: contractorWidth,
                                      child: Center(
                                        child: CustomText(
                                          text: (() {
                                            // Check if userRole is thirdPartyContractor
                                            if (pos.userRole ==
                                                "thirdPartyContractor") {
                                              return pos
                                                      .outSourceContractorName ??
                                                  "-";
                                            }

                                            // Prefer outSourceContractorId name if present
                                            if (pos.outSourceContractorId !=
                                                null) {
                                              final fn = pos
                                                      .outSourceContractorId
                                                      ?.firstName ??
                                                  '';
                                              final ln = pos
                                                      .outSourceContractorId
                                                      ?.lastName ??
                                                  '';
                                              final name = "$fn $ln".trim();
                                              return name.isNotEmpty
                                                  ? name
                                                  : "-";
                                            }
                                            // Then preferredName on position
                                            if (pos.preferredName != null &&
                                                pos.preferredName!.isNotEmpty) {
                                              return pos.preferredName!;
                                            }
                                            // Then contractorName on position
                                            if (pos.contractorName != null &&
                                                pos.contractorName!
                                                    .isNotEmpty) {
                                              return pos.contractorName!;
                                            }
                                            // Then assignedContractor details
                                            final ac = pos.assignedContractor;
                                            if (ac != null) {
                                              if (ac.preferredName != null &&
                                                  ac.preferredName!
                                                      .isNotEmpty) {
                                                return ac.preferredName!;
                                              }
                                              final afn = ac.firstName ?? '';
                                              final aln = ac.lastName ?? '';
                                              final aname = "$afn $aln".trim();
                                              if (aname.isNotEmpty)
                                                return aname;
                                            }
                                            // Fallback
                                            return "-";
                                          })(),
                                          textSize: 9,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    SizedBox(
                                      width: assignedByWidth,
                                      child: Center(
                                        child: CustomText(
                                          text: (() {
                                            if (pos.assignedByName != null &&
                                                pos.assignedByName!
                                                    .isNotEmpty) {
                                              return pos.assignedByName!;
                                            }
                                            if (pos.assignedBy is AssignedBy) {
                                              return (pos.assignedBy
                                                      as AssignedBy)
                                                  .fullName;
                                            }
                                            return '';
                                          })(),
                                          textSize: 9,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        );
                      });

                      return widgets;
                    }(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Positioned(
            left: 0,
            top: 15,
            bottom: 0,
            width: 15,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.5), Colors.transparent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 15,
            bottom: 0,
            width: 15,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 80),
    ];

    return Obx(() => Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Center(
                  child: CustomText(
                    text: "Assign Contractor To Selected Positons",
                    textSize: 12,
                    textColor: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  height: 2.h,
                ),
                CustomAssignDropdown(
                    // selectedValue:
                    //     approvedEventController.selectedContractor.value != ''
                    //         ? approvedEventController.selectedContractor.value
                    //         : null,
                    selectedValue: (() {
                      // First check if positions are selected and userRole is thirdPartyContractor
                      if (buildYourEventController
                          .positionsSelection.isNotEmpty) {
                        final pos =
                            buildYourEventController.positionsSelection.first;

                        if (pos.userRole == "thirdPartyContractor" &&
                            pos.outSourceContractorName != null &&
                            pos.outSourceContractorName!.isNotEmpty) {
                          return pos.outSourceContractorName;
                        }
                      }

                      // If third party check fails, use selectedContractor
                      if (approvedEventController.selectedContractor.value !=
                          '') {
                        return approvedEventController.selectedContractor.value;
                      }

                      // Final fallback: check preferredName or contractorName
                      if (buildYourEventController
                          .positionsSelection.isNotEmpty) {
                        final pos =
                            buildYourEventController.positionsSelection.first;
                        if (pos.preferredName != null &&
                            pos.preferredName!.isNotEmpty) {
                          return pos.preferredName;
                        }
                        if (pos.contractorName != null &&
                            pos.contractorName!.isNotEmpty) {
                          return pos.contractorName;
                        }
                      }

                      return null;
                    })(),
                    showContractorInitials: true,
                    sessionId: widget.sessionId,
                    eventId: widget.eventId,
                    isFreelanceEC: widget.isFreelanceEC,
                    onChanged: (e) {
                      approvedEventController.selectedContractor.value =
                          e["name"] ?? "";
                    },
                    isMenuOption: true,
                    onMenuClick: (e) {
                      showMenu(
                          context: context,
                          position: RelativeRect.fromLTRB(
                              e.globalPosition.dx,
                              e.globalPosition.dy,
                              e.globalPosition.dx,
                              e.globalPosition.dy),
                          items: [
                            PopupMenuItem(
                              onTap: () {
                                final List<String> positionIds =
                                    buildYourEventController.positionsSelection
                                        .map((position) =>
                                            position.sId.toString())
                                        .toList();

                                showNewUserAddDialog(
                                    title: "Assign Contractor User",
                                    btnName: "Assign User",
                                    onTap: (payload) async {
                                      // Add assignment-specific data to payload
                                      // Get.back();

                                      payload['isInviteContractor'] = true;
                                      payload['positionIds'] = positionIds
                                          .map((id) => {"id": id})
                                          .toList();
                                      payload['assignToPositions'] = true;
                                      payload['sessionId'] = widget.sessionId;
                                      payload['eventId'] = widget.eventId;
                                      payload['positions'] =
                                          buildYourEventController
                                              .positionsSelection
                                              .map((pos) => {
                                                    "Id": pos.sId,
                                                    "positionId":
                                                        pos.positionId,
                                                    "sessionId":
                                                        widget.sessionId,
                                                  })
                                              .toList();

                                      // bool hasEmail =
                                      //     (payload['email'] as String?)
                                      //             ?.isNotEmpty ??
                                      //         false;
                                      // bool hasPhone =
                                      //     (payload['mobile'] as String?)
                                      //             ?.isNotEmpty ??
                                      //         false;
                                      // bool isProvisional =
                                      //     hasPhone && !hasEmail;

                                      // Call appropriate API method based on contractor type
                                      // if (isProvisional) {
                                      //   // Phone only - use provisional API for 3rd party/outsourced/normal
                                      //   await approvedEventController
                                      //       .hitAddContractorAPi(
                                      //           payload, widget.eventId ?? "",
                                      //           isProvisional: true);
                                      //   // print(payload);
                                      // } else
                                      bool response = false;
                                      if (payload['is3rdParty'] == true) {
                                        String contractorType =
                                            payload['contractorType'] ??
                                                "thirdParty";

                                        if (contractorType == "outSource" ||
                                            contractorType == "thirdParty") {
                                          response =
                                              await approvedEventController
                                                  .hitAddOutsourcedContractorApi(
                                                      payload, widget.eventId,
                                                      isFromFreelance:
                                                          widget.isFreelanceEC,
                                                      sessionId:
                                                          widget.sessionId);
                                        }
                                      } else {
                                        response = await approvedEventController
                                            .hitAddContractorAPi(
                                                payload, widget.eventId,
                                                isProvisional: false,
                                                isFromFreelance:
                                                    widget.isFreelanceEC,
                                                sessionId: widget.sessionId);
                                      }

                                      return response;
                                    });
                              },
                              child: CustomText(
                                text: "Assign New Contractor",
                                textColor: pinkColor,
                                textSize: isTab() ? 4.sp : 8.sp,
                              ),
                            ),
                            if (buildYourEventController.positionsSelection
                                .every((element) =>
                                    element.assignedContractor != null &&
                                    element.isGeneratedPo == false))
                              PopupMenuItem(
                                onTap: () {
                                  CustomAlertDialog.showAlertDialog(
                                      onTap: () {
                                        Get.back();
                                        Get.back();
                                        final payload = {
                                          "Ids": buildYourEventController
                                              .positionsSelection
                                              .map((position) {
                                            final contractor =
                                                position.assignedContractor;

                                            return {
                                              "Id": position.sId,
                                              "contractorId": contractor == null
                                                  ? null
                                                  : contractor is String
                                                      ? contractor
                                                      : contractor.id,
                                            };
                                          }).toList(),
                                        };
                                        approvedEventController
                                            .hitRemoveAssignedContractor(
                                                payload, widget.eventId,
                                                isFromFreelance:
                                                    widget.isFreelanceEC,
                                                sessionId: widget.sessionId);
                                      },
                                      title: "Alert",
                                      btnText: "Unassign",
                                      subTitle:
                                          "Are you sure, you want to remove this contractor from this positon .");
                                },
                                child: CustomText(
                                  text: "Unassign Contractor",
                                  textColor: pinkColor,
                                  textSize: isTab() ? 4.sp : 8.sp,
                                ),
                              ),
                          ]);
                    },
                    heading: "Assign Contractor"),
                SizedBox(
                  height: 1.5.h,
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    text: "Assigned By:",
                    fontWeight: FontWeight.w300,
                    textSize: 12,
                    textColor: whiteColor,
                  ),
                ),
                SizedBox(
                  height: .5.h,
                ),
                Stack(
                  children: [
                    Container(
                      height: 6.h,
                      width: MediaQuery.of(context).orientation ==
                              Orientation.portrait
                          ? MediaQuery.of(context).size.width
                          : MediaQuery.of(context).size.width * 0.8,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor, width: 0.8),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: IgnorePointer(
                        ignoring: widget.isFreelanceEC,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Map<String, String>>(
                            icon: const Icon(Icons.keyboard_arrow_down,
                                color: Colors.transparent),
                            iconEnabledColor: Colors.transparent,
                            isExpanded: true,
                            isDense: true,
                            dropdownColor: blackColor,
                            borderRadius: BorderRadius.circular(10),
                            hint: Text(
                              selectedValue ?? "Select User",
                              style: TextStyle(
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: selectedValue == null
                                    ? lightWhiteColor
                                    : whiteColor,
                              ),
                            ),
                            items: adminApprovedEventCoordinatorController
                                .assignedBy
                                .map((user) {
                              return DropdownMenuItem<Map<String, String>>(
                                value: {
                                  "id": user.id ?? "",
                                  "fullName": user.fullName ?? "",
                                  "userRole": user.userRole ?? ""
                                },
                                child: CustomText(
                                  text: user.fullName ?? "",
                                  textSize: isTab() ? 8 : 11,
                                  textColor: whiteColor,
                                ),
                              );
                            }).toList(),
                            onChanged: (selectedUser) {
                              if (selectedUser != null) {
                                String userId = selectedUser["id"] ?? "";
                                String fullName =
                                    selectedUser["fullName"] ?? "";
                                String userRole =
                                    selectedUser["userRole"] ?? "";
                                setState(() {
                                  selectedValue = fullName;
                                });
                                final payload = {
                                  "ids": buildYourEventController
                                      .positionsSelection
                                      .map((e) {
                                    return {
                                      "id": e.sId,
                                      "sessionId": widget.sessionId,
                                      "userId": userId,
                                      "isFreelanceEC": userRole == "FreelanceEC"
                                          ? true
                                          : false,
                                    };
                                  }).toList(),
                                };
                                approvedEventController.hitAssignByApi(
                                    payload, widget.eventId);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    if (!widget.isFreelanceEC)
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
                SizedBox(
                  height: 2.h,
                ),
                ...table,
                SizedBox(
                  height: 2.h,
                ),
                CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                    },
                    title: "Cancel")
              ],
            ),
          ),
        ));
  }
}

Widget _tableHeader(String text) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: CustomText(
      text: text,
      textSize: 10,
      fontWeight: FontWeight.bold,
      textColor: whiteColor,
    ),
  );
}

Widget _tableCell(String text) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: CustomText(
      text: text,
      textSize: 10,
      textColor: whiteColor,
    ),
  );
}

void showMutipleAssignContractorDialog({
  required String sessionName,
  required String eventId,
  required String sessionId,
  bool isFreelanceEC = false,
}) {
  showDialog(
      context: Get.context!,
      builder: (context) {
        return Dialog(
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: MutipleAssignContractorDialog(
            sessionName: sessionName,
            eventId: eventId,
            sessionId: sessionId,
            isFreelanceEC: isFreelanceEC,
          ),
        );
      });
}

class CustomAssignDropdown extends StatefulWidget {
  final String? selectedValue;
  final String? heading;
  final String eventId;
  final String sessionId;
  final ValueChanged<Map<String, String?>> onChanged;
  final bool? showContractorInitials;
  final bool? isMenuOption;
  final GestureTapDownCallback? onMenuClick;
  final bool? isFreelanceEC;

  const CustomAssignDropdown({
    super.key,
    required this.selectedValue,
    this.showContractorInitials,
    required this.onChanged,
    required this.heading,
    this.isMenuOption,
    this.onMenuClick,
    required this.eventId,
    required this.sessionId,
    required this.isFreelanceEC,
  });

  @override
  _CustomAssignDropdownState createState() => _CustomAssignDropdownState();
}

class _CustomAssignDropdownState extends State<CustomAssignDropdown> {
  final approvedEventController = Get.find<AdminApprovedEventController>();
  String searchQuery = "";
  bool isDropdownOpen = false;
  bool hasFetchedContractors = false;
  final airportFilterController = Get.find<AirportFilterController>();

  TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  List<String> selectedFilters = [];

  @override
  void initState() {
    super.initState();
    selectedFilters = ['name', 'rolesWorked', 'city', 'certifications'];
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        searchQuery = searchController.text.trim();
        isDropdownOpen = true;
      });

      if (approvedEventController.isAllContractor.value) {
        if (searchQuery.isNotEmpty) {
          String filters = selectedFilters.join(',');
          approvedEventController.hitGetAllContractorsApi(
            search: searchQuery,
            filter: filters,
            isInitialLoad: true, // Always treat search as a fresh load
          );
        } else {
          approvedEventController.hitGetAllContractorsApi(
            isInitialLoad: true, // Reset main list when clearing search
          );
        }
      }
    });
  }

  void _showFlaggedContractorAlert() {
    showDialog(
      context: context,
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
              const CustomText(
                text:
                    "This contractor is flagged. The requested action cannot be completed.",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(height: 2.5.h),
              CustomStrokeBtn(
                onTap: () {
                  Get.back();
                },
                title: "Close",
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  final buildYourEventController = Get.find<BuildYourEventController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final Map<String, AssignContractorsOfOpportunity> contractorMap = {};

      // Step 1: Add contractors from assignedContractorsOfPositionsList
      for (final contractorDetails
          in approvedEventController.assignedContractorsOfPositionsList) {
        final id = contractorDetails.id;
        if (id != null) {
          contractorMap[id] = AssignContractorsOfOpportunity(
            contractorDetails: contractorDetails,
            updatedDate: null,
            contAssignedForSameDate: null,
            status: null,
          );
        }
      }

      // Step 2: Override with better data from contractorsOfOpportunityList
      for (final contractor
          in approvedEventController.contractorsOfOpportunityList) {
        final id = contractor.contractorDetails?.id;
        final status = contractor.status?.trim().toLowerCase();

        if (id != null && status != "not responded") {
          contractorMap[id] = contractor;
        } else if (id != null && contractorMap.containsKey(id)) {
          contractorMap.remove(id);
        }
      }

      // Step 3: Assign final filtered list
      approvedEventController.assignedContractorsCombineList.value =
          contractorMap.values.toList();

      // Choose the list to display based on search and contractor mode
      final currentList = approvedEventController.isAllContractor.value
          ? (searchQuery.isNotEmpty
              ? approvedEventController.getSearchContractorsList
              : approvedEventController.getAllContractorsList)
          : approvedEventController.assignedContractorsCombineList;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: (widget.heading ?? "").isNotEmpty,
                child: Text(
                  widget.heading ?? "",
                  style: TextStyle(
                    color: whiteColor,
                    fontWeight: FontWeight.w300,
                    fontSize: 12.sp,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  approvedEventController.isAllContractor.value =
                      !approvedEventController.isAllContractor.value;
                  if (approvedEventController.isAllContractor.value &&
                      !hasFetchedContractors) {
                    approvedEventController.hitGetAllContractorsApi(
                        isInitialLoad: true);
                    hasFetchedContractors = true;
                  }
                  setState(() {
                    searchController.clear();
                    searchQuery = "";
                    isDropdownOpen = false;
                  });
                },
                child: Center(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      approvedEventController.isAllContractor.value
                          ? Image(
                              image: const AssetImage(
                                  "assets/images/ic_pink_check_box.png"),
                              height: 2.h,
                            )
                          : Container(
                              height: 2.h,
                              width: 2.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                      SizedBox(width: 2.w),
                      const CustomText(
                        text: "All Contractors",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: (widget.heading ?? "").isNotEmpty ? 5 : 0),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 6.h,
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: whiteColor, width: 0.8),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 85,
                        child: TextField(
                          controller: searchController,
                          style: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: whiteColor,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                widget.selectedValue ?? "Select Contractor",
                            hintStyle: TextStyle(
                              fontSize: isTab() ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: lightWhiteColor,
                            ),
                            border: InputBorder.none,
                          ),
                          onTap: () {
                            setState(() {
                              isDropdownOpen = true;
                            });
                            if (approvedEventController.isAllContractor.value &&
                                !hasFetchedContractors) {
                              approvedEventController.hitGetAllContractorsApi(
                                  isInitialLoad: true);
                              hasFetchedContractors = true;
                            }
                          },
                        ),
                      ),
                      if (approvedEventController.isAllContractor.value)
                        Expanded(
                          flex: 15,
                          child: InkWell(
                            onTapDown: (tapDownDetails) {
                              _showFilterOptions(tapDownDetails.globalPosition);
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: pinkColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: whiteColor),
                                  ),
                                  child: const Icon(
                                    Icons.filter_alt,
                                    color: whiteColor,
                                    size: 18,
                                  ),
                                ),
                                if (selectedFilters.isNotEmpty)
                                  Positioned(
                                    right: 0,
                                    top: -8,
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: selectedFilters.isNotEmpty
                                            ? pinkColor
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: selectedFilters.isNotEmpty
                                                ? whiteColor
                                                : Colors.transparent),
                                      ),
                                      child: Center(
                                        child: CustomText(
                                            textSize: 9,
                                            textColor:
                                                selectedFilters.isNotEmpty
                                                    ? whiteColor
                                                    : Colors.transparent,
                                            text: "${selectedFilters.length}"),
                                      ),
                                    ),
                                  )
                              ],
                            ),
                          ),
                        ),
                      if (approvedEventController.isAllContractor.value)
                        Expanded(
                          flex: 15,
                          child: Obx(
                            () => InkWell(
                              onTap: () => showAirportFilterDialog(context),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: pinkColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: whiteColor),
                                    ),
                                    child: const Icon(
                                      Icons.airplanemode_active,
                                      color: whiteColor,
                                      size: 18,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: -8,
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: airportFilterController
                                                .preferredSelectedAirport
                                                .isNotEmpty
                                            ? pinkColor
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: airportFilterController
                                                    .preferredSelectedAirport
                                                    .isNotEmpty
                                                ? whiteColor
                                                : Colors.transparent),
                                      ),
                                      child: Center(
                                        child: CustomText(
                                            textSize: 9,
                                            textColor: airportFilterController
                                                    .preferredSelectedAirport
                                                    .isNotEmpty
                                                ? whiteColor
                                                : Colors.transparent,
                                            text:
                                                "${airportFilterController.preferredSelectedAirport.length + airportFilterController.otherSelectedAirport.length}"),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      InkWell(
                          onTap: () {
                            setState(() {
                              isDropdownOpen = !isDropdownOpen;
                            });
                          },
                          child: const Icon(Icons.keyboard_arrow_down,
                              color: whiteColor)),
                    ],
                  ),
                ),
              ),
              if (widget.isMenuOption == true) SizedBox(width: 1.w),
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
          if (isDropdownOpen) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: blackColor,
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(
                minHeight: 80,
                minWidth: double.infinity,
                maxHeight: 250,
              ),
              child: ListView.separated(
                itemCount: currentList.length +
                    (approvedEventController.isContractorLoading.value ? 1 : 0),
                controller: approvedEventController.coordinatorsScroll,
                shrinkWrap: true,
                separatorBuilder: (context, index) {
                  return SizedBox(height: 1.5.h);
                },
                itemBuilder: (context, index) {
                  if (index == currentList.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (currentList.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: CustomText(
                          text: "No contractors found",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    );
                  }
                  final contractor = currentList[index];
                  // log((contractor as Contractor).preferredName)
                  final contractorName = approvedEventController
                          .isAllContractor.value
                      ? "${((contractor as Contractor).preferredName?.isEmpty ?? true) ? '${contractor.firstName ?? ""} ${contractor.lastName ?? ""}' : contractor.preferredName}"
                      : () {
                          final contractorDetails =
                              (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails;
                          final preferredName =
                              contractorDetails?.preferredName;
                          final lastName = contractorDetails?.lastName;
                          final name = contractorDetails?.name;

                          if (preferredName != null &&
                              preferredName.isNotEmpty) {
                            // If preferredName exists and is not empty, show preferredName + lastName
                            return lastName != null && lastName.isNotEmpty
                                ? "$preferredName $lastName"
                                : preferredName;
                          } else {
                            // If preferredName is empty or null, show only name
                            return name ?? "";
                          }
                        }();

                  final contractorPreferredName =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).preferredName
                          : (contractor as AssignContractorsOfOpportunity)
                              .contractorDetails
                              ?.preferredName;

                  final contractorPreferredname =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).preferredname
                          : (contractor as AssignContractorsOfOpportunity)
                              .contractorDetails
                              ?.preferredname;

                  final contractorFullName = approvedEventController
                          .isAllContractor.value
                      ? "${(contractor as Contractor).firstName ?? ""}${(contractor).middleName != null ? ' ${contractor.middleName}' : ''} ${contractor.lastName ?? ""}"
                      : () {
                          final contractorDetails =
                              (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails;
                          final name = contractorDetails?.name;

                          // Show only name (which likely contains first name) and lastName
                          return "${(name ?? "").trim()}${(contractorDetails?.middleName != null ? ' ${contractorDetails?.middleName}' : "")}"
                              .trim();
                        }();
                  final contractEmail =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).email ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.email ?? "";
                            }();

                  final contractMobile =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).mobile ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.mobile ?? "";
                            }();
                  final isContractorFlagged = approvedEventController
                          .isAllContractor.value
                      ? (contractor as Contractor).isContractorFlagged ?? false
                      : () {
                          final contractorDetails =
                              (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails;
                          return contractorDetails?.isContractorFlagged ??
                              false;
                        }();

                  final flaggedRemark =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).flaggedRemark ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.flaggedRemark ?? "";
                            }();
                  final restrictedRemark =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).restrictedRemark ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.restrictedRemark ?? "";
                            }();
                  final isContractorRestricted = approvedEventController
                          .isAllContractor.value
                      ? (contractor as Contractor).isContractorRestricted ??
                          false
                      : () {
                          final contractorDetails =
                              (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails;
                          return contractorDetails?.isContractorRestricted ??
                              false;
                        }();
                  final contractorShowId =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).profileId ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.profileId ?? "";
                            }();
                  final workBookId =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).workBookId ?? ""
                          : () {
                              final contractorDetails =
                                  (contractor as AssignContractorsOfOpportunity)
                                      .contractorDetails;
                              return contractorDetails?.workBookId ?? "";
                            }();
                  final model = approvedEventController.isAllContractor.value
                      ? "${(contractor as Contractor).matchReason}"
                      : null;

                  final contractorId =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).id
                          : (contractor as AssignContractorsOfOpportunity)
                              .contractorDetails
                              ?.id;

                  final status = approvedEventController.isAllContractor.value
                      ? "Opportunities not sent"
                      : (contractor as AssignContractorsOfOpportunity).status ??
                          "Opportunities not sent";

                  final isApproved = widget.isFreelanceEC == true
                      ? false
                      : approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).isApproved ?? false
                          : (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails
                                  ?.isApproved ??
                              false;

                  final isGustoApproved = widget.isFreelanceEC == true
                      ? false
                      : approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).isGustoApproved ?? false
                          : (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails
                                  ?.isGustoApproved ??
                              false;

                  final contractorType =
                      approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).contractorType ?? ""
                          : (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails
                                  ?.contractorType ??
                              "";

                  final isADPCompleted = widget.isFreelanceEC == true
                      ? false
                      : approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).isADPCompleted ?? false
                          : (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails
                                  ?.isADPCompleted ??
                              false;

                  final isActive = widget.isFreelanceEC == true
                      ? false
                      : approvedEventController.isAllContractor.value
                          ? (contractor as Contractor).isActive ?? false
                          : (contractor as AssignContractorsOfOpportunity)
                                  .contractorDetails
                                  ?.isActive ??
                              false;

                  String trailingStatus = ""; // Ensure initialization
                  Color continerColor =
                      redColor.withOpacity(0.4); // Default value
                  Color textColor = redColor; // Default value
                  if (contractorType == "outSource" ||
                      contractorType == "thirdParty") {
                    trailingStatus = contractorType;
                    continerColor = outSourceContainerColor;
                    textColor = outSourceTextColor;
                  } else if (isApproved == true && isGustoApproved == true) {
                    trailingStatus = "HR\nApproved";
                    continerColor = darkGreen;
                    textColor = greenColor;
                  } else if (isApproved == false) {
                    trailingStatus = "Profile\nUnverified";
                    continerColor = redColor.withOpacity(0.4);
                    textColor = redColor;
                  } else if (isGustoApproved == false) {
                    trailingStatus = "HR\nUnapproved";
                    continerColor = redColor.withOpacity(0.4);
                    textColor = redColor;
                  } else {
                    trailingStatus = "";
                    continerColor = redColor.withOpacity(0.4);
                    textColor = redColor;
                  }
                  return Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: pinkColor)),
                      child: ListTile(
                        title: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Name: ",
                              textSize: 10,
                              fontWeight: FontWeight.w600,
                              textColor: isContractorRestricted
                                  ? restrictedColor
                                  : isContractorFlagged
                                      ? flaggedColor
                                      : greenColor,
                            ),
                            Expanded(
                              child: InkWell(
                                // onTapDown: (TapDownDetails details) {
                                //   final RenderBox overlay = Overlay.of(context)
                                //       .context
                                //       .findRenderObject() as RenderBox;

                                //   showMenu(
                                //       color: blackColor,
                                //       position: RelativeRect.fromRect(
                                //         details.globalPosition &
                                //             const Size(20, 20),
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
                                //                   margin: const EdgeInsets
                                //                       .symmetric(vertical: 8),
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
                                //                           fontWeight:
                                //                               FontWeight.w500,
                                //                         ),
                                //                       ),
                                //                       TextSpan(
                                //                         text:
                                //                             contractorFullName,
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
                                //                         text: "HR Approved : ",
                                //                         style: TextStyle(
                                //                           color: pinkColor,
                                //                           fontSize: 15,
                                //                           fontWeight:
                                //                               FontWeight.w500,
                                //                         ),
                                //                       ),
                                //                       TextSpan(
                                //                         text:
                                //                             (isGustoApproved ==
                                //                                     true)
                                //                                 ? "Approved"
                                //                                 : "N/A",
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
                                //                         text:
                                //                             "Contractor Type : ",
                                //                         style: TextStyle(
                                //                           color: pinkColor,
                                //                           fontSize: 15,
                                //                           fontWeight:
                                //                               FontWeight.w500,
                                //                         ),
                                //                       ),
                                //                       TextSpan(
                                //                         text: contractorType,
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
                                //                                         contractEmail)
                                //                                 .isEmpty
                                //                             ? "⚠ Missing Information"
                                //                             : contractEmail,
                                //                         style: TextStyle(
                                //                           color: CustomWidgets
                                //                                       .getDisplayEmail(
                                //                                           contractEmail)
                                //                                   .isEmpty
                                //                               ? orangeColor
                                //                               : whiteColor,
                                //                           fontSize: 15,
                                //                           fontWeight:
                                //                               FontWeight.w300,
                                //                         ),
                                //                       ),
                                //                       // TextSpan(
                                //                       //   text: contractEmail,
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
                                //                         text: contractMobile
                                //                                 .isEmpty
                                //                             ? "⚠ Missing Information"
                                //                             : CustomWidgets
                                //                                 .formatMobileNumber(
                                //                                     contractMobile),
                                //                         style: TextStyle(
                                //                           color: contractMobile
                                //                                   .isEmpty
                                //                               ? orangeColor
                                //                               : whiteColor,
                                //                           fontSize: 15,
                                //                           fontWeight:
                                //                               FontWeight.w300,
                                //                         ),
                                //                       ),
                                //                       // TextSpan(
                                //                       //   // ignore: unnecessary_null_comparison
                                //                       //   text: contractMobile !=
                                //                       //           null
                                //                       //       ? CustomWidgets
                                //                       //           .formatMobileNumber(
                                //                       //               contractMobile)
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
                                //                 if (flaggedRemark.isNotEmpty ||
                                //                     restrictedRemark.isNotEmpty)
                                //                   Column(
                                //                     children: [
                                //                       const SizedBox(height: 8),
                                //                       RichText(
                                //                         text: TextSpan(
                                //                           children: [
                                //                             TextSpan(
                                //                               text: isContractorRestricted
                                //                                   ? "Restricted Remark :"
                                //                                   : "Flagged Remark :",
                                //                               style: TextStyle(
                                //                                 color:
                                //                                     pinkColor,
                                //                                 fontSize: 15,
                                //                                 fontWeight:
                                //                                     FontWeight
                                //                                         .w500,
                                //                               ),
                                //                             ),
                                //                             TextSpan(
                                //                               text: flaggedRemark
                                //                                       .isNotEmpty
                                //                                   ? flaggedRemark
                                //                                   : restrictedRemark,
                                //                               style:
                                //                                   const TextStyle(
                                //                                 color:
                                //                                     whiteColor,
                                //                                 fontSize: 15,
                                //                                 fontWeight:
                                //                                     FontWeight
                                //                                         .w300,
                                //                               ),
                                //                             ),
                                //                           ],
                                //                         ),
                                //                       ),
                                //                     ],
                                //                   )
                                //               ],
                                //             ),
                                //           ),
                                //         ),
                                //       ]);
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
                                    firstName: null,
                                    lastName: null,
                                    displayName: contractorFullName,
                                    preferredName: contractorPreferredname ??
                                        contractorPreferredName,
                                    email: contractEmail,
                                    mobile: contractMobile,
                                    contractorType: contractorType,
                                    isApproved: isApproved == true,
                                    isADPCompleted: isADPCompleted == true,
                                    isActive: isActive == true,
                                    isGustoApproved: isGustoApproved == true,
                                    isContractorFlagged: isContractorFlagged,
                                    isContractorRestricted:
                                        isContractorRestricted,
                                    flaggedRemark: flaggedRemark,
                                    restrictedRemark: restrictedRemark,
                                    showName: true,
                                    contractorId: contractorId?.toString(),
                                    contractorShowId: contractorShowId,
                                    isFreelanceEC: widget.isFreelanceEC == true,
                                    workBookId: workBookId,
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
                                                    Id: contractorId);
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
                                                // await Get.put(
                                                //         AdminApprovedEventAndPositionsController())
                                                //     .fetchSessionPositions(
                                                //         eventIds:
                                                //             widget.eventId ??
                                                //                 '');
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
                                                    contractEmail)
                                                .isEmpty) {
                                              SmsConsentHelper
                                                  .showEmailNotDialog(context);
                                            } else {
                                              SmsConsentHelper
                                                  .handleMessageIconTap(
                                                context,
                                                contractor,
                                                messageIconColor,
                                                eventId: widget.eventId,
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
                                  text: contractorName,
                                  textColor: isContractorRestricted
                                      ? restrictedColor
                                      : isContractorFlagged
                                          ? flaggedColor
                                          : (contractMobile.isEmpty)
                                              ? blueColor
                                              : (CustomWidgets.getDisplayEmail(
                                                          contractEmail)
                                                      .isEmpty)
                                                  ? greenColor
                                                  : whiteColor,
                                  textSize: 10,
                                  underline: true,
                                ),
                              ),
                            ),
                            if (isContractorRestricted)
                              const Padding(
                                padding: EdgeInsets.only(right: 3.0),
                                child: Icon(
                                  Icons.block,
                                  color: restrictedColor,
                                  size: 20,
                                ),
                              ),
                            if (isContractorFlagged && !isContractorRestricted)
                              const Padding(
                                padding: EdgeInsets.only(right: 3.0),
                                child: Icon(
                                  Icons.flag,
                                  color: flaggedColor,
                                  size: 20,
                                ),
                              ),
                            SizedBox(width: 2.w),
                            if (approvedEventController.isAllContractor.value &&
                                selectedFilters.isNotEmpty &&
                                (contractor as Contractor).matchReason !=
                                    null &&
                                (contractor).matchReason!.isNotEmpty)
                              GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {}, // Absorb tap
                                child: Tooltip(
                                  decoration: BoxDecoration(
                                    color: blackColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  triggerMode: TooltipTriggerMode.tap,
                                  richMessage: TextSpan(
                                    children: (contractor)
                                        .matchReason!
                                        .expand((reason) {
                                      final parts = reason.split(':');
                                      final key = parts[0];
                                      final value = parts.length > 1
                                          ? parts.sublist(1).join(':')
                                          : '';

                                      return [
                                        TextSpan(
                                          text: "$key: ",
                                          style: const TextStyle(
                                              color: nameColor, fontSize: 20),
                                        ),
                                        TextSpan(
                                          text: "$value\n",
                                          style: const TextStyle(
                                              color: whiteColor, fontSize: 20),
                                        ),
                                      ];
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
                        subtitle: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Status: ",
                              textSize: 10,
                              fontWeight: FontWeight.w600,
                              textColor: isContractorRestricted
                                  ? restrictedColor
                                  : isContractorFlagged
                                      ? flaggedColor
                                      : greenColor,
                            ),
                            Expanded(
                              child: CustomText(
                                text: status,
                                textColor: isContractorRestricted
                                    ? restrictedColor
                                    : isContractorFlagged
                                        ? flaggedColor
                                        : whiteColor,
                                textSize: 10,
                              ),
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: continerColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomText(
                            text: trailingStatus,
                            textSize: 10,
                            textColor: textColor,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        onTap: () {
                          // if (isContractorFlagged && !isContractorRestricted) {
                          //   _showFlaggedContractorAlert();
                          //   return;
                          // }
                          if (contractorType == "thirdParty") {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () {
                                Get.back();

                                Get.back();
                                buildYourEventController
                                    .isAllPositionEnable.value = false;

                                UserModel userModel =
                                    Get.find<Storage>().restoreUserData();
                                final payload = {
                                  "Ids": buildYourEventController
                                      .positionsSelection
                                      .map((e) {
                                    return {
                                      "Id": e.sId,
                                      "assignedBy": widget.isFreelanceEC!
                                          ? userModel.id
                                          : buildYourEventController
                                                  .positionsSelection.last
                                                  .getAssignedById() ?? // USE THIS METHOD INSTEAD
                                              userModel.id,
                                      "contractorId": contractorId,
                                      "positionId": e.positionId,
                                      "sessionId": widget.sessionId,
                                      "positionDate": e.startDate,
                                      "isFreelanceEC": widget.isFreelanceEC!
                                          ? true
                                          : buildYourEventController
                                                  .positionsSelection
                                                  .last
                                                  .isFreelanceEC ??
                                              false,
                                      if (approvedEventController
                                              .isAllContractor.value &&
                                          (contractor as Contractor)
                                                  .thirdPartyContractorId !=
                                              null)
                                        "thirdPartyContractorId":
                                            approvedEventController
                                                    .isAllContractor.value
                                                ? (contractor)
                                                    .thirdPartyContractorId
                                                : ""
                                    };
                                  }).toList(),
                                };

                                approvedEventController
                                    .hitAssignMultipleContractorsApi(
                                        widget.eventId, payload,
                                        isFromFreelance: widget.isFreelanceEC!,
                                        sessionId: widget.sessionId);
                                buildYourEventController.positionsSelection
                                    .clear();
                              },
                              title: "Warning",
                              subTitle:
                                  "This is a third-party contractor, not an outsourced one. Are you sure you want to assign it?",
                              btnText: "Assign",
                              color: pinkColor,
                            );
                            return;
                          }
                          if (status == "Opportunities Partially accepted") {
                            UserModel userModel =
                                Get.find<Storage>().restoreUserData();

                            CustomAlertDialog.showAlertDialog(
                              onTap: () {
                                Get.back();
                                Get.back();
                                buildYourEventController
                                    .isAllPositionEnable.value = false;

                                final payload = {
                                  "Ids": buildYourEventController
                                      .positionsSelection
                                      .map((e) {
                                    return {
                                      "Id": e.sId,
                                      "assignedBy": widget.isFreelanceEC!
                                          ? userModel.id
                                          : buildYourEventController
                                                  .positionsSelection.last
                                                  .getAssignedById() ?? // USE THIS METHOD INSTEAD
                                              userModel.id,
                                      "contractorId": contractorId,
                                      "positionId": e.positionId,
                                      "sessionId": widget.sessionId,
                                      "positionDate": e.startDate,
                                      "isFreelanceEC": widget.isFreelanceEC!
                                          ? true
                                          : buildYourEventController
                                                  .positionsSelection
                                                  .last
                                                  .isFreelanceEC ??
                                              false,
                                      if (approvedEventController
                                              .isAllContractor.value &&
                                          (contractor as Contractor)
                                                  .thirdPartyContractorId !=
                                              null)
                                        "thirdPartyContractorId":
                                            approvedEventController
                                                    .isAllContractor.value
                                                ? (contractor)
                                                    .thirdPartyContractorId
                                                : ""
                                    };
                                  }).toList(),
                                };

                                approvedEventController
                                    .hitAssignMultipleContractorsApi(
                                        widget.eventId, payload,
                                        isFromFreelance: widget.isFreelanceEC!,
                                        sessionId: widget.sessionId);
                                buildYourEventController.positionsSelection
                                    .clear();
                              },
                              title: "Warning",
                              subTitle:
                                  "This contractor has not accepted all the opportunities.",
                              btnText: "Assign Anyway",
                              color: pinkColor,
                            );
                          } else {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () {
                                Get.back();
                                Get.back();
                                buildYourEventController
                                    .isAllPositionEnable.value = false;

                                UserModel userModel =
                                    Get.find<Storage>().restoreUserData();
                                final payload = {
                                  "Ids": buildYourEventController
                                      .positionsSelection
                                      .map((e) {
                                    return {
                                      "Id": e.sId,
                                      "assignedBy": widget.isFreelanceEC!
                                          ? userModel.id
                                          : buildYourEventController
                                                  .positionsSelection.last
                                                  .getAssignedById() ??
                                              userModel.id,
                                      "contractorId": contractorId,
                                      "positionId": e.positionId,
                                      "sessionId": widget.sessionId,
                                      "positionDate": e.startDate,
                                      "isFreelanceEC": widget.isFreelanceEC!
                                          ? true
                                          : buildYourEventController
                                                  .positionsSelection
                                                  .last
                                                  .isFreelanceEC ??
                                              false,
                                      if (approvedEventController
                                              .isAllContractor.value &&
                                          (contractor as Contractor)
                                                  .thirdPartyContractorId !=
                                              null)
                                        "thirdPartyContractorId":
                                            approvedEventController
                                                    .isAllContractor.value
                                                ? (contractor)
                                                    .thirdPartyContractorId
                                                : ""
                                    };
                                  }).toList(),
                                };

                                approvedEventController
                                    .hitAssignMultipleContractorsApi(
                                        widget.eventId, payload,
                                        isFromFreelance: widget.isFreelanceEC!,
                                        sessionId: widget.sessionId);
                                buildYourEventController.positionsSelection
                                    .clear();
                              },
                              title: "Warning",
                              subTitle:
                                  "Are you sure, you wish to assign $contractorName to these positions?",
                              btnText: "Assign",
                              color: pinkColor,
                            );
                          }
                          widget.onChanged({
                            'id': contractorId,
                            'name': contractorName,
                          });
                          setState(() {
                            isDropdownOpen = false;
                            searchController.clear();
                            searchQuery = "";
                          });
                        },
                      ));
                },
              ),
            ),
          ],
        ],
      );
    });
  }

  bool isTab() {
    return MediaQuery.of(context).size.width > 600;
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
        PopupMenuItem(
            child: TextButton(
          onPressed: () {
            setState(() {
              selectedFilters.clear();
            });
            Navigator.pop(context);
            _showFilterOptions(offset);
          },
          child: const CustomText(
              text: "Clear All",
              textColor: blackColor,
              textSize: 12,
              fontWeight: FontWeight.w300),
        )),
      ],
    );
  }
}
