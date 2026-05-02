import 'dart:math';

import 'package:flutter/material.dart';

class CustomTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const CustomTimePicker({
    super.key,
    required this.initialTime,
    required this.onTimeChanged,
  });

  @override
  _CustomTimePickerState createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late int selectedHour;
  late int selectedMinute;
  bool isAm = true;

  @override
  void initState() {
    super.initState();
    selectedHour =
        widget.initialTime.hourOfPeriod; // Converts to 12-hour format
    selectedMinute = widget.initialTime.minute >= 30 ? 30 : 0;
    isAm = widget.initialTime.hour < 12;
  }

  void _onHourChanged(int hour) {
    setState(() {
      selectedHour = hour;
    });
    _updateTime();
  }

  void _onMinuteChanged(int minute) {
    setState(() {
      selectedMinute = minute;
    });
    _updateTime();
  }

  void _toggleAmPm() {
    setState(() {
      isAm = !isAm;
    });
    _updateTime();
  }

  void _updateTime() {
    final hour = isAm ? selectedHour : selectedHour + 12;
    widget.onTimeChanged(TimeOfDay(hour: hour % 24, minute: selectedMinute));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Select Time"),
      content: SizedBox(
        width: 300,
        height: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Time Display
            Text(
              "${selectedHour.toString().padLeft(2, '0')} : ${selectedMinute.toString().padLeft(2, '0')}",
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 10),
            // AM/PM Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _toggleAmPm(),
                  child: Text(
                    "AM",
                    style: TextStyle(
                      fontSize: 18,
                      color: isAm ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _toggleAmPm(),
                  child: Text(
                    "PM",
                    style: TextStyle(
                      fontSize: 18,
                      color: !isAm ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Circular Clock Face
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Clock Face
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey, width: 2),
                    ),
                  ),
                  // Hour Numbers
                  ..._buildClockNumbers(),
                  // Hour Selection
                  Positioned(
                    top: 100 - 80 * (selectedHour - 1) / 11,
                    left: 100 - 80 * (selectedHour - 1) / 11,
                    child: GestureDetector(
                      onTap: () => _onHourChanged(selectedHour),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            selectedHour.toString(),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 18),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Minute Selection (00 and 30)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _onMinuteChanged(0),
                  child: Text(
                    "00",
                    style: TextStyle(
                      fontSize: 18,
                      color: selectedMinute == 0 ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _onMinuteChanged(30),
                  child: Text(
                    "30",
                    style: TextStyle(
                      fontSize: 18,
                      color: selectedMinute == 30 ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () {
            _updateTime();
            Navigator.pop(context);
          },
          child: const Text("OK"),
        ),
      ],
    );
  }

  List<Widget> _buildClockNumbers() {
    const numbers = [11, 12, 1, 10, 2, 9, 3, 8, 4, 7, 6, 5];
    return numbers.map((number) {
      final angle = (numbers.indexOf(number) * 30 - 90) * (3.1415926535 / 180);
      final x = 100 + 80 * cos(angle);
      final y = 100 + 80 * sin(angle);
      return Positioned(
        left: x - 10,
        top: y - 10,
        child: GestureDetector(
          onTap: () => _onHourChanged(number),
          child: Text(
            number.toString(),
            style: TextStyle(
              fontSize: 18,
              color: number == selectedHour ? Colors.blue : Colors.black,
            ),
          ),
        ),
      );
    }).toList();
  }
}
