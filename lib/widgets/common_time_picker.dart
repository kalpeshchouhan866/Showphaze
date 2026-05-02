import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';

/// Snaps a [TimeOfDay]'s minute to the nearest interval (0 or 30).
TimeOfDay _snapToInterval(TimeOfDay time, int interval) {
  final snappedMinute = (time.minute / interval).round() * interval % 60;
  return TimeOfDay(hour: time.hour, minute: snappedMinute);
}

Future<TimeOfDay?> timePickerDialog({
  required TimeOfDay initialTime,
}) async {
  final TimeOfDay snappedInitialTime = _snapToInterval(initialTime, 30);
  final TimeOfDay? pickedTime = await showIntervalTimePicker(
    context: Get.context!,
    initialTime: snappedInitialTime,
    interval: 30,
    // visibleStep: VisibleStep.thirtieths,
    // visibleStep: VisibleStep.thirtieths,
    builder: (BuildContext? context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      );
    },
  );
  return pickedTime;
}
