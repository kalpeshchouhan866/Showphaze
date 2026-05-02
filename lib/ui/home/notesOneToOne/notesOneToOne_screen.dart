import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/admin_model/one_on_one_notes.dart';
import 'package:showphaze/network/model/admin_model/position_notes_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  NotesController notesController = Get.find<NotesController>();
  ScheduleController scheduleController = Get.put(ScheduleController());
  UserModel _userModel = UserModel();

  @override
  void initState() {
    super.initState();
    // Initialize the controller and fetch notes
    _userModel = Get.find<Storage>().restoreUserData();
    notesController.hitGetAllNotesApi();
    if (_userModel.userRole == "contractor") {
      notesController.getNotesPositions();
    }
    notesController.onInit();
  }

  @override
  dispose() {
    // Dispose of the controller when the screen is removed
    // notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await notesController.hitGetAllNotesApi(isLimitUse: false);
        notesController.getUnreadNotesCount();
        notesController.getNewAssigneeNotesCount();
        return true; // Allow screen to pop
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: CustomWidgets.noAppBar(),
        body: CustomBackgroundContainer(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CommonToolBar(),
              SizedBox(
                height: 1.5.h,
              ),
              Center(
                  child: CustomText(
                text: "Notes".toUpperCase(),
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 20,
              )),
              SizedBox(
                height: 1.5.h,
              ),
              // // For contractor, show position notes
              // if (_userModel.userRole == "contractor") ...[
              //   Obx(
              //     () => notesController.notesPosition.isEmpty
              //         ? const CustomText(
              //             text: "Position notes not available ",
              //             textColor: whiteColor,
              //             textSize: 10,
              //           )
              //         : Expanded(
              //             child: ListView.builder(
              //               shrinkWrap: true,
              //               itemCount: notesController.notesPosition.length,
              //               controller: notesController.notesScrollController,
              //               itemBuilder: (context, index) {
              //                 final positionNote =
              //                     notesController.notesPosition[index];
              //                 return Column(
              //                   crossAxisAlignment: CrossAxisAlignment.start,
              //                   children: [
              //                     Padding(
              //                       padding: const EdgeInsets.symmetric(
              //                           horizontal: 16, vertical: 8),
              //                       child: CustomText(
              //                         text: DateFormat('MMM d, yyyy')
              //                             .format(DateTime.parse(
              //                                 positionNote.startDate!))
              //                             .toUpperCase(),
              //                         textColor: dimGray,
              //                         textSize: 9,
              //                       ),
              //                     ),
              //                     InkWell(
              //                       onTap: () {
              //                         // Navigate to position detail
              //                         Get.find<ScheduleController>()
              //                             .sessionId
              //                             .value = positionNote.sessionId ?? "";
              //                         Get.find<ScheduleController>()
              //                             .eventId
              //                             .value = positionNote.eventId ?? "";
              //                         Get.find<ScheduleController>()
              //                             .positionId
              //                             .value = positionNote.id ?? "";
              //                         Get.toNamed(
              //                           Routes.scheduleDetailScreen,
              //                           arguments: {
              //                             'eventId': positionNote.eventId,
              //                             'positionId': positionNote.id,
              //                             'isFromNotesNotification': true
              //                           },
              //                         );
              //                       },
              //                       child: Card(
              //                         color: Colors.grey[900],
              //                         margin: const EdgeInsets.symmetric(
              //                             horizontal: 16, vertical: 4),
              //                         child: Padding(
              //                           padding: const EdgeInsets.all(16.0),
              //                           child: Row(
              //                             mainAxisAlignment:
              //                                 MainAxisAlignment.spaceBetween,
              //                             children: [
              //                               Expanded(
              //                                 child: Column(
              //                                   crossAxisAlignment:
              //                                       CrossAxisAlignment.start,
              //                                   children: [
              //                                     Text(
              //                                       positionNote.positionName ??
              //                                           "Position",
              //                                       style: const TextStyle(
              //                                         color: Colors.white,
              //                                         fontSize: 16,
              //                                         fontWeight:
              //                                             FontWeight.bold,
              //                                       ),
              //                                     ),
              //                                     const SizedBox(height: 4),
              //                                     Text(
              //                                       "Last activity: ${CustomWidgets.utcDateAndTimeToLocal(positionNote.lastActivityAt ?? "")}",
              //                                       style: const TextStyle(
              //                                           color: Colors.grey,
              //                                           fontSize: 12),
              //                                     ),
              //                                     const SizedBox(height: 4),
              //                                     Text(
              //                                       "Unread Comments: ${positionNote.unreadMsgCount}",
              //                                       style: const TextStyle(
              //                                           color: Colors.grey,
              //                                           fontSize: 12),
              //                                     ),
              //                                   ],
              //                                 ),
              //                               ),
              //                               if (positionNote
              //                                           .unreadAssignMsgCount !=
              //                                       null &&
              //                                   positionNote
              //                                           .unreadAssignMsgCount! >
              //                                       0)
              //                                 Container(
              //                                   padding:
              //                                       const EdgeInsets.symmetric(
              //                                           horizontal: 12,
              //                                           vertical: 8),
              //                                   decoration: BoxDecoration(
              //                                     color: pinkColor,
              //                                     borderRadius:
              //                                         BorderRadius.circular(12),
              //                                   ),
              //                                   child: Text(
              //                                     "${positionNote.unreadAssignMsgCount} New",
              //                                     style: const TextStyle(
              //                                         color: Colors.white,
              //                                         fontSize: 12),
              //                                   ),
              //                                 ),
              //                             ],
              //                           ),
              //                         ),
              //                       ),
              //                     ),
              //                   ],
              //                 );
              //               },
              //             ),
              //           ),
              //   ),
              // ] else ...[
              // For non-contractors, show regular notes
              Obx(
                () => notesController.notesList.isEmpty
                    ? const CustomText(
                        text: "Notes not available ",
                        textColor: whiteColor,
                        textSize: 10,
                      )
                    : Expanded(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: notesController.notesList.length,
                          controller: notesController.notesScrollController,
                          itemBuilder: (context, index) {
                            final note = notesController.notesList[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: CustomText(
                                    text: CustomWidgets
                                            .formattedStringDateTimeWithFormatIOS(
                                                note.lastActivityAt ?? "",
                                                'MMM d, yyyy')
                                        .toUpperCase(),
                                    textColor: dimGray,
                                    textSize: 9,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    if (_userModel.userRole == "contractor") {
                                      showEventPositionsDialog(context, note);
                                    } else if (_userModel.userRole ==
                                        "client") {
                                      navigateToClientEventScreen(
                                          eventId: note.eventId ?? "",
                                          isApproved: note.approved ?? false,
                                          isEstimateGenerated:
                                              note.isEstimateGenerated ??
                                                  false);
                                    } else if (_userModel.userRole ==
                                        "coordinator") {
                                      navigateToCoordinatorventScreen(
                                          eventId: note.eventId ?? "",
                                          isApproved: note.approved ?? false,
                                          isEstimateGenerated:
                                              note.isEstimateGenerated ??
                                                  false);
                                    } else {
                                      navigateToEventScreen(
                                          eventId: note.eventId ?? "",
                                          isApproved: note.approved ?? false,
                                          isEstimateGenerated:
                                              note.isEstimateGenerated ??
                                                  false);
                                    }
                                  },
                                  child: Card(
                                    color: Colors.grey[900],
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 4),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  note.eventName ?? "",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Last activity: ${CustomWidgets.utcDateAndTimeToLocal(note.lastActivityAt ?? "")}",
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "Total Unread Comments: ${note.unreadMsgCount}",
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (note.newAssigneeNoteCount !=
                                                  null &&
                                              note.newAssigneeNoteCount! > 0)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: pinkColor,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                "${note.newAssigneeNoteCount} New Assigned",
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12),
                                              ),
                                            ),
                                        ],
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
            ],
            // ],
          ),
        ),
      ),
    );
  }

  void navigateToEventScreen({
    required String eventId,
    required bool isEstimateGenerated,
    required bool isApproved,
  }) {
    EventData eventData = EventData(sId: eventId);
    if (isEstimateGenerated && isApproved) {
      // Navigate to approved event details
      Get.toNamed(
        Routes.approvedEventDetailScreen,
        arguments: {"event": eventId},
      );
    } else if (isEstimateGenerated) {
      // Navigate to estimate details
      Get.toNamed(
        Routes.estimateDetailScreen,
        arguments: {"data": eventData},
      );
    } else {
      // Navigate to event details
      Get.toNamed(
        Routes.eventDetailScreen,
        arguments: eventData,
      );
    }
  }

  void navigateToCoordinatorventScreen({
    required String eventId,
    required bool isEstimateGenerated,
    required bool isApproved,
  }) {
    EventData eventData = EventData(sId: eventId);
    if (isEstimateGenerated && isApproved) {
      // Navigate to approved event details
      Get.toNamed(
        Routes.approvedEventDetailScreen,
        arguments: {"event": eventId},
      );
    } else {
      // Navigate to event details
      Get.toNamed(
        Routes.eventDetailScreen,
        arguments: eventData,
      );
    }
  }

  void navigateToClientEventScreen({
    required String eventId,
    required bool isEstimateGenerated,
    required bool isApproved,
  }) {
    EventData eventData = EventData(sId: eventId);
    if (isEstimateGenerated && isApproved) {
      // Navigate to approved event details
      Get.toNamed(
        Routes.clientEventDetailScreen,
        arguments: eventId,
      );
    } else if (isEstimateGenerated) {
      // Navigate to estimate details
      Get.toNamed(
        Routes.actionRequireDetailScreen,
        arguments: eventId,
      );
    } else {
      // Navigate to event details
      Get.put(SubmittedEventsController()).eventId.value = eventData.sId ?? "";
      Get.toNamed(
        Routes.submittedEventDetailScreen,
        arguments: eventData,
      );
    }
  }

  void showEventPositionsDialog(BuildContext context, Notes note) {
    // Format the lastActivityAt date to match "June 06, 2025 - 11:07 PM"
    String formattedLastActivity = 'N/A';
    if (note.lastActivityAt != null) {
      try {
        // final dateTime = DateTime.parse(note.lastActivityAt!);
        formattedLastActivity =
            CustomWidgets.utcDateAndTimeToLocal(note.lastActivityAt ?? "");
      } catch (e) {
        formattedLastActivity = note.lastActivityAt!;
      }
    }

    // Get the positions list from note.positionIds.positions
    // Filter positions for this note's eventId
    final positionsForNote = notesController.notesPosition
        .where((pos) => pos.eventId == note.eventId)
        .toList();
    final positions = positionsForNote;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E), // Dark background
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(
              color: pinkColor, // Pinkish-purple border
              width: 2,
            ),
          ),
          titlePadding:
              const EdgeInsets.fromLTRB(16, 16, 16, 8), // Adjusted padding
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 0, vertical: 8), // Adjusted padding
          title: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.eventName ?? 'Event',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // White title text
                ),
              ),
              Text(
                'Last activity: $formattedLastActivity',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey, // Light gray for "Last activity"
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: positions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'No positions available',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: positions.length,
                    itemBuilder: (context, index) {
                      final position = positions[index];
                      // Format the date to match "May 23, 2025"
                      String formattedDate = position.startDate ?? 'N/A';
                      if (position.startDate != null) {
                        try {
                          final dateTime = DateTime.parse(position.startDate!);
                          formattedDate =
                              DateFormat('MMMM dd, yyyy').format(dateTime);
                        } catch (e) {
                          // If parsing fails, use the raw date
                        }
                      }
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 0),
                        leading: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.visibility,
                            color: Colors.white, // White eye icon
                          ),
                          onPressed: () {
                            Get.back();

                            Get.find<ScheduleController>().sessionId.value =
                                position.sessionId ?? "";
                            Get.find<ScheduleController>().eventId.value =
                                note.eventId ?? "";
                            Get.find<ScheduleController>().positionId.value =
                                position.id ?? "";
                            Get.back();
                            Get.toNamed(
                              Routes.scheduleDetailScreen,
                              arguments: {
                                'eventId': note.eventId,
                                'positionId': position.id,
                                'isFromNotesNotification': true
                              },
                            );
                          },
                        ),
                        title: Text(
                          position.positionName ?? 'Unknown',
                          style: const TextStyle(
                            color: Colors.white, // White position name
                            fontSize: 16,
                          ),
                        ),
                        trailing: Text(
                          formattedDate,
                          style: const TextStyle(
                            color: Colors.white, // White date text
                            fontSize: 14,
                          ),
                        ),
                        onTap: () {
                          Get.back();
                          Get.find<ScheduleController>().sessionId.value =
                              position.sessionId ?? "";
                          Get.find<ScheduleController>().eventId.value =
                              note.eventId ?? "";
                          Get.find<ScheduleController>().positionId.value =
                              position.id ?? "";
                          Get.toNamed(
                            Routes.scheduleDetailScreen,
                            arguments: {
                              'eventId': note.eventId,
                              'positionId': position.id,
                              'isFromNotesNotification': true
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
          actionsPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 8), // Adjusted padding
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Close',
                style:
                    TextStyle(color: Colors.white), // White "Close" button text
              ),
            ),
          ],
        );
      },
    );
  }
}
