import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/repoted_issues_admin_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PositionInfo extends StatelessWidget {
  final ReportedIssueAdminModel? data;
  final EventData? eventData;
  const PositionInfo({super.key, this.data, this.eventData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor, width: 0.3.w),
        borderRadius: BorderRadius.circular(1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoColumn(
                  'Actual Start: ',
                  CustomWidgets.utcToTimezone(
                      data!.actualStart ?? "N/A", eventData!.eventTimeZone!)),
              _buildInfoColumn(
                  'Actual End: ',
                  CustomWidgets.utcToTimezone(
                      data!.actualEnd ?? "N/A", eventData!.eventTimeZone!)),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn(
                  '1st break: ',
                  CustomWidgets.utcToTimezone(
                      data!.firstBreak ?? "N/A", eventData!.eventTimeZone!)),
              _buildInfoColumn(
                  'In: ',
                  CustomWidgets.utcToTimezone(data!.afterFirstBreakIn ?? "N/A",
                      eventData!.eventTimeZone!)),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn(
                  '2nd break: ',
                  CustomWidgets.utcToTimezone(
                      data!.secondBreak ?? "N/A", eventData!.eventTimeZone!)),
              _buildInfoColumn(
                  'Out: ',
                  CustomWidgets.utcToTimezone(data!.afterSecondBreakIn ?? "N/A",
                      eventData!.eventTimeZone!)),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn('Meal Penalty: ', data?.mealPenalty ?? "No"),
              _buildInfoColumn('OT: ', data?.oT ?? 'N/A'),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoColumn('Dt: ', data?.dT ?? 'N/A'),
              _buildInfoColumn('Notes: ', data?.notes ?? 'N/A'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w600,
              fontSize: 9.sp,
            ),
          ),
          SizedBox(width: 0.5.w),
          Flexible(
            child: Text(
              value,
              softWrap: true,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
