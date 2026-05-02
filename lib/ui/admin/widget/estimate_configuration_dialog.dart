import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_dropdown.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class EstimateConfigurationDialog extends StatelessWidget {
  final List<dynamic>? sessionData;
  final dynamic eventData;

  EstimateConfigurationDialog(
      {super.key, this.sessionData, required this.eventData});

  AdminApprovedEventAndPositionsController approvedEventAndPositionsController =
      Get.put(AdminApprovedEventAndPositionsController());
  AdminApprovedEventController adminApprovedEventController =
      Get.put(AdminApprovedEventController());
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: blackColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: pinkColor, width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12),
      titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Row(
        children: [
          const Expanded(
            child: CustomText(
              text: "Estimate Configurations",
              textColor: whiteColor,
              textSize: 14,
            ),
          ),
          IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.refresh,
                color: whiteColor,
              ))
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.6,
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                // Changed from Expanded to Flexible
                child: (adminApprovedEventController
                            .submittedConfiguredEstimateModel
                            .value
                            .configurations
                            ?.isEmpty ??
                        true)
                    ? const Center(
                        child: CustomText(
                          text: "No estimates configured",
                          textColor: Colors.grey,
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: adminApprovedEventController!
                            .submittedConfiguredEstimateModel
                            .value
                            .configurations
                            ?.length,
                        itemBuilder: (context, index) {
                          final config = adminApprovedEventController!
                              .submittedConfiguredEstimateModel
                              .value
                              .configurations![index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8), // Added padding
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildConfigRow("Estimate Name:",
                                      config.estimateName ?? ""),
                                  const SizedBox(height: 4),
                                  _buildConfigRow("Included Sessions:",
                                      _getSessionNames(config.sessionId ?? [])),
                                ],
                              ),
                              trailing: _shouldShowActions(config)
                                  ? ConstrainedBox(
                                      // Added constraints
                                      constraints:
                                          const BoxConstraints(maxWidth: 80),
                                      child: Row(
                                        children: [
                                          _buildIconButton(
                                            icon:
                                                "assets/images/ic_edit_admin.png",
                                            onTap: () =>
                                                _editConfiguration(config),
                                          ),
                                          const SizedBox(width: 8),
                                          _buildIconButton(
                                            icon:
                                                "assets/images/ic_delete_admin.png",
                                            onTap: () => CustomAlertDialog
                                                .showAlertDialog(
                                              onTap: () {
                                                _deleteConfiguration(config);
                                                Navigator.pop(context);
                                              },
                                              title: "Warning",
                                              subTitle:
                                                  "Are you sure, you want to delete this estimate.",
                                              btnText: "Delete",
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
              //dropdown
              // DropdownExampleWidget(),
            ],
          ),
        ),
      ),
      actions: [
        CustomButton(
          onTap: () {
            Navigator.pop(context);
            _createNewEstimate();
          },
          title: "Create Estimate",
          color: pinkColor,
        ),
        SizedBox(height: 1.h),
        CustomStrokeBtn(
          onTap: () {
            Get.back();
          },
          title: "Close",
        )
      ],
    );
  }

  String _getSessionNames(List<String> sessionIds) {
    print("Session IDs: $sessionData");
    return sessionIds.map((id) {
      final session = sessionData!.firstWhere(
        (s) => s.sId == id,
      );
      return session.sessionName;
    }).join(', ');
  }

  bool _shouldShowActions(Configuration config) {
    // final allSessionIds = estimateController.sessionsList
    //     .map((s) => s.sId)
    //     .whereType<String>()
    //     .toList();

    // final configSessionIds = config.sessionId ?? [];
    final configSessionMaster = config.estimateName ?? "";
    final containsSessionMaster =
        configSessionMaster.contains("Event Estimate");
    // Check if config contains all available sessions
    // final containsAllSessions =
    //     configSessionIds.length == allSessionIds.length &&
    //         configSessionIds.every((id) => allSessionIds.contains(id));

    return !containsSessionMaster;
  }

  void _deleteConfiguration(Configuration config) {
    adminApprovedEventController.deleteConfigEstimate(
      eventId: eventData.sId ?? "",
      config: config,
      configurationId: config.id ?? "",
    );
    adminApprovedEventController!
        .submittedConfiguredEstimateModel.value.configurations;
  }

  void _editConfiguration(Configuration config) {
    Get.back();
    _createNewEstimate(
        editConfig: config); // Assume _createNewEstimate handles editing
  }

  void _createNewEstimate({Configuration? editConfig}) {
    final TextEditingController nameController = TextEditingController(
      text: editConfig?.estimateName ?? "",
    );
    final List<String> selectedSessions = editConfig?.sessionId?.toList() ?? [];

    showDialog(
      context: Get.context!,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            scrollable: true,
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: pinkColor, width: 1),
            ),
            title: CustomText(
              text: editConfig == null ? "Create Estimate" : "Edit Estimate",
              textColor: Colors.white,
              textSize: 20,
            ),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Estimate Name",
                    textColor: Colors.white,
                    textSize: 16,
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: nameController,
                    hintText: "Estimate name here",
                  ),
                  const SizedBox(height: 20),
                  const CustomText(
                    text: "Select Sessions",
                    textColor: Colors.white,
                    textSize: 16,
                  ),
                  const SizedBox(height: 12),
                  ...sessionData!.map((session) {
                    final isSelected = selectedSessions.contains(session.sId);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedSessions.remove(session.sId);
                          } else {
                            selectedSessions.add(session.sId!);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? pinkColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: pinkColor,
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  // Add this
                                  child: Row(
                                    children: [
                                      Flexible(
                                        // Add this around session name
                                        child: CustomText(
                                          text: session.sessionName ?? "",
                                          textColor: Colors.white,
                                          textSize: 14,
                                          overflow:
                                              TextOverflow.ellipsis, // Add this
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Image(
                                        image: const AssetImage(
                                            "assets/images/ic_star.png"),
                                        height: 2.h,
                                      ),
                                      SizedBox(width: 2.w),
                                      Flexible(
                                        // Add this around positions text
                                        child: CustomText(
                                          text:
                                              "${session.positionsCount} Positions - ${session.shiftCount} Shifts",
                                          textColor: whiteColor,
                                          textSize: 12,
                                          overflow:
                                              TextOverflow.ellipsis, // Add this
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomText(
                              text:
                                  "Start from ${CustomWidgets.formattedStringDateYy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session.sessionEnd ?? '')}",
                              textColor: whiteColor,
                              textSize: 10,
                              overflow: TextOverflow.ellipsis, // Add this
                              // maxLines: 2, // Add this
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            actions: [
              Row(
                children: [
                  Flexible(
                    child: CustomStrokeBtn(
                      title: "Cancel",
                      onTap: () {
                        Navigator.pop(context);
                      },
                      textColor: whiteColor,
                      borderColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Flexible(
                    child: CustomButton(
                        onTap: () {
                          if (nameController.text.isEmpty) {
                            // ScaffoldMessenger.of(context).showSnackBar(
                            //   const SnackBar(
                            //       content: Text("Please enter estimate name")),
                            // );
                            CustomWidgets.errorSnackBar(
                                content: "Please enter estimate name");
                            return;
                          }

                          if (selectedSessions.isEmpty) {
                            // ScaffoldMessenger.of(context).showSnackBar(
                            //   const SnackBar(
                            //       content: Text(
                            //           "Please select at least one session")),
                            // );
                            CustomWidgets.errorSnackBar(
                                content: "Please select at least one session");
                            return;
                          }
                          if (editConfig == null) {
                            // Normalize input
                            final inputName = nameController.text.trim();
                            final normalizedInput = inputName.toLowerCase();

                            // 1. Check reserved name
                            if (normalizedInput == "event estimate") {
                              CustomAlertDialog.showAlertDialog(
                                title: "Error",
                                subTitle:
                                    "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
                                    "Please use a different name.",
                                onTap: () => Navigator.pop(context),
                                btnText: "OK",
                              );
                              return;
                            }

                            // 2. Check existing configurations
                            final existingNames = adminApprovedEventController!
                                    .submittedConfiguredEstimateModel
                                    .value
                                    .configurations
                                    ?.map((c) =>
                                        c.estimateName?.trim().toLowerCase())
                                    .whereType<String>()
                                    .toList() ??
                                [];

                            if (existingNames.contains(normalizedInput)) {
                              CustomAlertDialog.showAlertDialog(
                                title: "Error",
                                subTitle:
                                    "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
                                    "Please use a different name.",
                                onTap: () => Navigator.pop(context),
                                btnText: "OK",
                              );
                              return;
                            }
                          }

                          if (editConfig == null) {
                            adminApprovedEventController.createEstimate(
                              eventId: eventData.sId ?? "",
                              estimateName: nameController.text,
                              sessionIds: selectedSessions,
                            );
                          } else {
                            adminApprovedEventController.updateConfiguration(
                              config: editConfig,
                              eventId: eventData.sId ?? "",
                              newName: nameController.text,
                              newSessionIds: selectedSessions,
                              isFromEditConfig: true,
                            );
                          }
                          Navigator.pop(context);
                        },
                        color: pinkColor,
                        title: editConfig == null ? "Create" : "Save"),
                  ),
                ],
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildConfigRow(String label, String value) {
    return Row(
      children: [
        CustomText(
          text: label,
          textColor: greenColor,
          textSize: 12,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: CustomText(
            text: value,
            textColor: whiteColor,
            textSize: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton({required String icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Image(
        image: AssetImage(icon),
        height: 2.8.h, // Fixed size
      ),
    );
  }
}

void showEstimateConfigurationDialog(
    {List<dynamic>? sessionData, required dynamic eventData}) {
  showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      return EstimateConfigurationDialog(
          sessionData: sessionData, eventData: eventData);
    },
  );
}
