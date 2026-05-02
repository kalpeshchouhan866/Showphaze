import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/home/controller/update_position_dialog.dart';
import 'package:sizer/sizer.dart';

class AdminPositionEditDeleteWidget extends StatelessWidget {
  final PositionsDetails positionsDetails;
  final EventData event;
  final int index;
  final SessionData data;
  final BuildContext context;
  final Function setState;
  final RxBool isOverNightShift;
  final RxBool isEmailSentContClient;
  final String? id;
  final Function?
      refreshPositions; // New callback function to refresh positions

  const AdminPositionEditDeleteWidget(
      {super.key,
      required this.positionsDetails,
      required this.event,
      required this.index,
      required this.data,
      required this.context,
      required this.setState,
      required this.isOverNightShift,
      required this.isEmailSentContClient,
      this.id,
      this.refreshPositions});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          onTap: () {
            UpdatePosition().showUpdatePositionDialog(
                model: positionsDetails,
                event: event,
                data: data,
                context: context,
                index: index,
                isOverNightShift: isOverNightShift,
                setState: setState,
                isEmailSentContClient: isEmailSentContClient,
                refreshPositions: refreshPositions); // Pass the callback
          },
          child: Image(
            image: const AssetImage("assets/images/ic_edit_admin.png"),
            height: 3.h,
          ),
        ),
        SizedBox(
          width: 2.w,
        ),
        InkWell(
          onTap: () {
            UpdatePosition().showDeletePositionDialog(
                model: positionsDetails,
                index: index,
                data: data,
                id: id ?? "",
                eventId: event.sId,
                refreshPositions: refreshPositions); // Pass the callback
          },
          child: Image(
            image: const AssetImage("assets/images/ic_delete_admin.png"),
            height: 3.h,
          ),
        ),
      ],
    );
  }
}
