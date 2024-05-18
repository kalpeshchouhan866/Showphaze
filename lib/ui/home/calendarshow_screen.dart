import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MonthlyTab extends StatefulWidget {
  @override
  _MonthlyTabState createState() => _MonthlyTabState();
}

class _MonthlyTabState extends State<MonthlyTab> {
   DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Monthly Schedule'),
      ),
      body: Column(
        children: [
          _buildCalendar(),
          if (_selectedDate != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Selected Date: ${DateFormat.yMMMMd().format(_selectedDate!)}',
                style: TextStyle(fontSize: 18),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final DateTime now = DateTime.now();
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final int startingWeekday = firstDayOfMonth.weekday;

    List<Widget> dayWidgets = [];
    for (int i = 0; i < startingWeekday - 1; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = DateTime(now.year, now.month, day);
            });
            // You can add a function here to show the schedule for the selected date
          },
          child: Container(
            margin: EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blueAccent),
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    day.toString(),
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Icon(
                    Icons.remove_red_eye,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: GridView.count(
        crossAxisCount: 7,
        children: dayWidgets,
      ),
    );
  }
}
