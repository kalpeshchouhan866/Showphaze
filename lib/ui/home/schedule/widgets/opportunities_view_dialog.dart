import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/pre_book_contractor_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/ui/home/oppertunities/widget/add_hold_down_shift_dialog.dart';

void showOpportunitiesViewAlert(
  BuildContext context,
  List<Map<String, dynamic>> positionsOnDate, {
  Booking? booking,
  String? selectedDate,
}) {
  final scheduleController = Get.put(ScheduleController());

  List<Map<String, dynamic>> allEvents = positionsOnDate;
  final dateTime = DateTime.parse(selectedDate ?? "");
  final headerDate = DateFormat('MMMM d, y').format(dateTime);

  showDialog(
    context: Get.context!,
    builder: (_) => Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      child: Wrap(
        children: [
          Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height / 1.2),
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CustomText(
                      text: headerDate,
                      textColor: whiteColor,
                      textSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (booking?.date != null) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: CustomText(
                        text:
                            "${booking?.holdDownShift == 'preBook' ? 'Pre Booked' : 'Hold Down'} by ${booking?.bookedByDetails?.fullName ?? 'Unknown'} on ${CustomWidgets.formattedStringDateAndTime(booking?.createdAt ?? "", false)}",
                        textColor: greenColor,
                        textSize: 10,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (booking?.comment != null &&
                        booking!.comment!.isNotEmpty)
                      Center(
                        child: CustomText(
                          text: "Message: ${booking.comment}",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                      ),
                    const SizedBox(height: 10),
                  ],
                  if (allEvents.isNotEmpty)
                    const CustomText(
                      text: "Opportunities",
                      textColor: whiteColor,
                      textSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  const SizedBox(height: 10),
                  ...allEvents.map((eventData) {
                    return _buildEventSection(eventData, scheduleController);
                  }),
                  const SizedBox(height: 20),
                  CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                    },
                    title: "Cancel",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void showAddHoldDownAlert(
  BuildContext context, {
  String? selectedDate,
}) {
  final dateTime = DateTime.parse(selectedDate ?? "");
  final headerDate = DateFormat('MMMM d, y').format(dateTime);

  showDialog(
    context: Get.context!,
    builder: (_) => Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      child: Wrap(
        children: [
          Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height / 1.2),
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CustomText(
                      text: headerDate,
                      textColor: whiteColor,
                      textSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const SizedBox(height: 10),
                  const Center(
                    child: CustomText(
                      text: "No Jobs available for the date",
                      textColor: greenColor,
                      textSize: 12,
                      fontWeight: FontWeight.bold,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                      onTap: () {
                        Get.back();

                        showAddHoldDownContDialog();
                      },
                      color: pinkColor,
                      title: "Hold Down Shift"),
                  const SizedBox(height: 10),
                  CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                    },
                    title: "Cancel",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildEventSection(
    Map<String, dynamic> eventData, ScheduleController scheduleController) {
  // Determine background color based on status
  // Color backgroundColor = Colors.transparent;
  // if (eventData['color'] == 'Not Responded') {
  //   backgroundColor = const Color(0xff504c4c);
  // } else if (eventData['color'] == 'Applied') {
  //   backgroundColor = const Color(0xff2196f3);
  // } else if (eventData['color'] == 'Partially Responded') {
  //   backgroundColor = const Color(0xffff9800);
  // } else if (eventData['color'] == 'schedule') {
  //   backgroundColor = const Color(0xff4caf50);
  // }

  return InkWell(
    onTap: () {
      Get.back();
      if (eventData['from'] == "schedule") {
        scheduleController.sessionId.value = eventData["sessionId"] ?? "";
        scheduleController.eventId.value = eventData["eventId"] ?? "";
        scheduleController.positionId.value = eventData["positionId"] ?? "";
        Get.toNamed(Routes.scheduleDetailScreen);
      } else if (eventData['from'] == "opportunities") {
        Get.toNamed(Routes.newOpportunitiesDetailScreen, arguments: {
          "eventId": eventData["eventId"],
          "sessionId": eventData["sessionId"],
          "eventName": eventData["eventName"],
          "eventLocation": eventData["eventLocation"],
          "lat": eventData["lat"],
          "long": eventData["long"],
        });
      }
    },
    child: Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: eventData["eventName"] ?? "Unknown Event",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 5),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: (eventData['positionName'] as List<dynamic>).length,
            itemBuilder: (BuildContext context, int index) {
              String? contResponse;

              if (eventData['from'] == "opportunities") {
                if (eventData['status'] != null &&
                    eventData['status'] is List &&
                    eventData['status'].isNotEmpty) {
                  final status = eventData['status'][index];
                  if (status.applied ?? false) {
                    contResponse = "Applied";
                  } else if (status.declined ?? false) {
                    contResponse = "Declined";
                  } else {
                    contResponse = "Not Responded";
                  }
                } else {
                  contResponse = "Not Responded";
                }
              }

              if (eventData['from'] == "schedule") {
                contResponse = "Scheduled";
              }
              Color backgroundColor = Colors.transparent;
              if (contResponse == 'Not Responded') {
                backgroundColor = const Color(0xff504c4c);
              } else if (contResponse == 'Applied') {
                backgroundColor = const Color(0xff2196f3);
              } else if (contResponse == 'Partially Responded') {
                backgroundColor = const Color(0xffff9800);
              }
              if (eventData['from'] == "schedule") {
                backgroundColor = const Color(0xff4caf50);
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: pinkColor),
                  color: backgroundColor,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  horizontalTitleGap: 0,
                  minTileHeight: 0,
                  dense: true,
                  title: CustomText(
                    text:
                        "${eventData['positionName'][index] ?? 'No Position'}${eventData['positionOrder'] != null && eventData['positionOrder'][index] != null && eventData['positionOrder'][index] != 0 ? " -${eventData['positionOrder'][index]}" : ""}",
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                  subtitle: CustomText(
                    text:
                        "${CustomWidgets.formattedStringTime(eventData['timeIn']?[index] ?? "")} ${CustomWidgets.formattedStringDateMonthDayYear(eventData['positionDate']?[index])}",
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _darkenColor(
                          backgroundColor), // Darkening the background color
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: whiteColor),
                    ),
                    child: CustomText(
                      text: contResponse ?? "",
                      textSize: 9,
                      textColor: whiteColor,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

// child: ListView.builder(
// shrinkWrap: true,
// itemCount: data['positionName'].length,
// itemBuilder: (context, index) {
// final positionName = data['positionName'];
// return Container(
// margin: const EdgeInsets.only( bottom: 8),
// decoration: BoxDecoration(
// borderRadius: BorderRadius.circular(8),
// border: Border.all(color: pinkColor),
// color: backgroundColor),
// child: ListTile(
// horizontalTitleGap: 0,
// dense: true,
// title: CustomText(
// text: positionName,
// textColor: whiteColor,
// textSize: 9,
// ),
// ),
// );
// }
// ),
Color _darkenColor(Color color, [double factor = 0.2]) {
  assert(factor >= 0 && factor <= 1);
  return Color.fromARGB(
    color.alpha,
    (color.red * (1 - factor)).toInt(),
    (color.green * (1 - factor)).toInt(),
    (color.blue * (1 - factor)).toInt(),
  );
}
