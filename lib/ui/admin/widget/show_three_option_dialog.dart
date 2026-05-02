import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/approved_events_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/widget/approve_edit_event.dart';
import 'package:showphaze/ui/admin/widget/delete_event_dialoge.dart';
import 'package:showphaze/ui/client_side/edit_event/edit_event.dart';
import 'package:showphaze/ui/client_side/edit_event/event_edit_event.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

showThreeOptionsDialog(dynamic offset, dynamic event, int index,
    bool isFromNewRequest, bool isFromEvents) {
  final userModel = Get.find<Storage>().restoreUserData();

  final adminEventsController = Get.put(AdminEventsController());

  showMenu(
      context: Get.context!,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          onTap: () {
            // Edit
            // Get.back();
            adminEventsController.eventId.value = event.sId ?? "";
            if (isFromNewRequest == true) {
              _showDialogNewRequest(event, index, 1);
            } else if (isFromNewRequest == false && isFromEvents == false) {
              adminEventsController.eventId.value = event.sId ?? "";
              _showDialogEstimate(event, index, 1);
            } else if (isFromEvents == true) {
              adminEventsController.eventId.value = event.sId ?? "";
              _showDialogEvents(event, index, 1);
            }
          },
          child: Row(
            children: [
              Icon(
                size: isTab() ? 30 : 24,
                Icons.edit,
                color: pinkColor,
              ),
              SizedBox(
                width: 2.w,
              ),
              CustomText(
                text: "Edit",
                textSize: isTab() ? 4.sp : 8.sp,
                textColor: pinkColor,
              ),
            ],
          ),
        ),

        if (userModel.userRole != "admin")
          PopupMenuItem(
            onTap: () async {
              // Delete
              DeleteEventDialoge.showAlertDialog(
                  index: index,
                  adminEventsController: adminEventsController,
                  model: event,
                  eventId: event.sId,
                  isFromEvent: isFromNewRequest);
              // CustomWidgets.showLoader();
              // await DioClient().patch(
              //   "${ApiUrls.deleteEvent}/${event.sId}",
              //   {},
              // ).then((value) {
              //   Get.back();
              //   // submittedContractorsController.hitGetAllContractorsApi();
              // });
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.delete,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Delete",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
        if (!isFromNewRequest && !isFromEvents)
          PopupMenuItem(
            onTap: () async {
              Get.back();
              adminEventsController.isLoading.value = true;
              if (adminEventsController.isLoading.value) {
                CustomWidgets.showLoader();
              }
              await DioClient().patch(
                "${ApiUrls.approveEvent}/${event.sId ?? ""}",
                {},
              ).then((value) async {
                adminEventsController.isLoading.value = false;
                Get.back();
                CustomWidgets.successSnackBar(
                    content: "Event is approved Successfully.");
                if (value != null && value.statusCode == 200) {
                  // Add Delete Log
                  UserModel userModel = Get.find<Storage>().restoreUserData();
                  await DioClient().put("${ApiUrls.addLog}/${event.sId}", {
                    "actionById": userModel.id,
                    "description": "${event.eventName} event is approved.",
                  });

                  //  adminEventsController.newRequestList.removeAt(index);
                  // Optionally, refetch session data if needed
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    adminEventsController.hitGetActionRequiredApi();
                    adminEventsController.hitGetApprovedEventsApi();
                  });
                }
              });
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.check_box_outlined,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Approve",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
        if (!isFromNewRequest && !isFromEvents)
          PopupMenuItem(
            onTap: () async {
              Get.back();
              adminEventsController.isLoading.value = true;
              if (adminEventsController.isLoading.value) {
                CustomWidgets.showLoader();
              }
              await DioClient().patch(
                "${ApiUrls.rejectEvent}/${event.sId ?? ""}",
                {},
              ).then((value) async {
                adminEventsController.isLoading.value = false;
                Get.back();
                CustomWidgets.successSnackBar(
                    content: "Event is rejected Successfully.");
                if (value != null && value.statusCode == 200) {
                  // Add Delete Log
                  UserModel userModel = Get.find<Storage>().restoreUserData();
                  await DioClient().put("${ApiUrls.addLog}/${event.sId}", {
                    "actionById": userModel.id,
                    "description": "${event.eventName} event is rejected.",
                  });

                  //  adminEventsController.newRequestList.removeAt(index);
                  // Optionally, refetch session data if needed
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    adminEventsController.hitGetActionRequiredApi();
                    adminEventsController.hitNewRequestsSuperAdminApi();
                  });
                }
              });
            },
            child: Row(
              children: [
                const Icon(
                  Icons.cancel_presentation,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Reject",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),

        // PopupMenuItem(
        //   child: InkWell(
        //     onTap: () {
        //       Get.back();
        //       // View
        //       Get.toNamed(Routes.adminContractorsDetailsScreen,
        //           arguments: event);
        //     },
        //     child: Row(
        //       children: [
        //         const Icon(
        //           Icons.remove_red_eye,
        //           color: pinkColor,
        //         ),
        //         SizedBox(
        //           width: 2.w,
        //         ),
        //         CustomText(
        //           text: "View",
        //           textColor: pinkColor,
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      ]);
}

void _showDialogNewRequest(dynamic eventModel, int index, dynamic dialog) {
  showDialog(
    context: Get.context!,
    builder: (_) => EventDialogNewRequest(
        eventModel: eventModel, index: index, dialog: dialog),
  );
}

void _showDialogEstimate(dynamic eventModel, int index, dynamic dialog) {
  showDialog(
    context: Get.context!,
    builder: (_) =>
        EventDialogEvent(eventModel: eventModel, index: index, dialog: dialog),
  );
}

void _showDialogEvents(ApprovedEvents eventModel, int index, dynamic dialog) {
  showDialog(
    context: Get.context!,
    builder: (_) => EventDialogApproveEvent(
        eventModel: eventModel, index: index, dialog: dialog),
  );
}
