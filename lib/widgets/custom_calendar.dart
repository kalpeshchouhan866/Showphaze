import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
/* Example how to use
 void _showCustomDatePicker(BuildContext context, bool isStartDate,
      TextEditingController controller, Function(DateTime?) onDatePicked) {
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isStartDate ? "Select Start Date" : "Select End Date",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: CustomCalendar(
              selectedDate: selectedDate,
              controller: controller,
              onDatePicked: (pickedDate) {
                if (pickedDate != null) {
                  controller.text =
                      "${pickedDate.year}-${pickedDate.month}-${pickedDate.day}";
                } else {
                  controller.clear();
                }
                onDatePicked(pickedDate);
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }
*/

class CustomCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final TextEditingController controller;
  final Function(DateTime?) onDatePicked;

  const CustomCalendar({
    super.key,
    required this.selectedDate,
    required this.controller,
    required this.onDatePicked,
  });

  @override
  _CustomCalendarState createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<CustomCalendar> {
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TableCalendar(
          focusedDay: selectedDate,
          firstDay: DateTime(1900, 1, 1),
          lastDay: DateTime(DateTime.now().year, 12, 31),
          selectedDayPredicate: (day) => isSameDay(selectedDate, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              selectedDate = selectedDay;
            });
          },
          calendarFormat: CalendarFormat.month,
          availableCalendarFormats: const {
            CalendarFormat.month: 'Month',
          },
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {
                widget.controller.clear();
                widget.onDatePicked(null);
              },
              child: const Text("Clear", style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () {
                // widget.controller.text =
                //     "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
                widget.controller.text = DateFormat('MM/dd/yyyy').format(
                    DateFormat('yyyy-MM-dd').parse(selectedDate.toString()));

                widget.onDatePicked(
                    selectedDate); // Pass the selected date properly
              },
              child: const Text("Select"),
            ),
          ],
        ),
      ],
    );
  }
}
