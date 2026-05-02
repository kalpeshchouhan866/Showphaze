import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

class CustomCalendarDropdown extends StatefulWidget {
  final DateTime initialDate;
  final bool showRange;
  final DateTime sessionStartDate;
  final DateTime sessionEndDate;
  final Function(List<DateTime>) onDatesSelected;
  final Widget? additionalWidget; // Add this line

  const CustomCalendarDropdown(
      {super.key,
      required this.initialDate,
      required this.showRange,
      required this.sessionStartDate,
      required this.sessionEndDate,
      required this.onDatesSelected,
      this.additionalWidget});

  @override
  State<CustomCalendarDropdown> createState() => _CustomCalendarDropdownState();
}

class _CustomCalendarDropdownState extends State<CustomCalendarDropdown> {
  final buildYourEventController = Get.put(BuildYourEventController());

  late DateTime _currentMonth;
  // final List<DateTime> _selectedDates = [];
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  // bool _isCalendarVisible = false;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.initialDate;
    // Automatically select all dates in the range if showRange is true
    // if (widget.showRange) {
    //   _selectAllDatesInSession();
    // }
  }

  // void _selectAllDatesInSession() {
  //   List<DateTime> allDates = [];
  //   DateTime currentDate = widget.sessionStartDate;

  //   while (currentDate.isBefore(widget.sessionEndDate) ||
  //       currentDate.isAtSameMomentAs(widget.sessionEndDate)) {
  //     allDates.add(currentDate);
  //     currentDate = currentDate.add(const Duration(days: 1));
  //   }

  //   // Notify parent widget of the selected dates
  //   widget.onDatesSelected(allDates);
  // }

  List<DateTime> _getCalendarDays() {
    final first = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final dayBefore = (first.weekday - 1) % 7;
    final firstDay = first.subtract(Duration(days: dayBefore));

    return List.generate(35, (i) => firstDay.add(Duration(days: i)));
  }

  void _handleDateTap(DateTime date) {
    if (buildYourEventController.addAllDatesofSession.value) {
      // If "Add positions for each date of the session" is checked, ignore manual selections
      return;
    }
    if (date.isBefore(widget.sessionStartDate) ||
        date.isAfter(widget.sessionEndDate)) {
      return; // Ignore taps outside session range
    }

    if (widget.showRange) {
      buildYourEventController.selectedDates.clear();
      DateTime current = widget.sessionStartDate;
      while (current.isBefore(widget.sessionEndDate) ||
          current == widget.sessionEndDate) {
        buildYourEventController.selectedDates.add(current);
        current = current.add(const Duration(days: 1));
      }
      // widget.onDatesSelected(
      //     buildYourEventController.selectedDates.toSet().toList());
    } else {
      if (buildYourEventController.selectedDates.contains(date)) {
        buildYourEventController.selectedDates.remove(date);
      } else {
        buildYourEventController.selectedDates.add(date);
      }
    }

    widget.onDatesSelected(
        buildYourEventController.selectedDates.toSet().toList());
  }

  @override
  Widget build(BuildContext context) {
    final days = _getCalendarDays();
    return Obx(
      () => Column(
        children: [
          InkWell(
            onTap: () => buildYourEventController.isCalendarVisible.value =
                !buildYourEventController.isCalendarVisible.value,
            child: InputDecorator(
              decoration: const InputDecoration(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: pinkColor, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: pinkColor, width: 1),
                ),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: pinkColor, width: 1),
                ),
                hintText: "Select dates to add position.",
                helperStyle: TextStyle(color: whiteColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: buildYourEventController.selectedDates.isEmpty
                        ? 'Select dates to add position.'
                        : '${buildYourEventController.selectedDates.length} dates selected',
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  IconButton(
                    onPressed: () {
                      buildYourEventController.isCalendarVisible.value =
                          !buildYourEventController.isCalendarVisible.value;
                      // setState(() => _isCalendarVisible = !_isCalendarVisible);
                    },
                    icon: const Icon(
                      Icons.keyboard_arrow_down_outlined,
                      color: whiteColor,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (buildYourEventController.isCalendarVisible.value)
            Material(
              elevation: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCalendarHeader(),
                  _buildCalendarGrid(days),
                  if (buildYourEventController.isCalendarVisible.value)
                    if (buildYourEventController.selectedDates.isNotEmpty)
                      _buildChip()
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChip() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: pinkColor),
        color: blackColor.withOpacity(0.9),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 15),
      child: Column(
        children: [
          widget.additionalWidget!,
        ],
      ), // Add this line,
    );
  }

  Widget _buildCalendarHeader() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: pinkColor),
        color: blackColor.withOpacity(0.9),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: CustomText(
              text: DateFormat('MMMM y').format(_currentMonth),
              textColor: pinkColor,
              textSize: 11,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_outlined,
                    color: whiteColor),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(
                        _currentMonth.year, _currentMonth.month - 1, 1);
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_outlined,
                    color: whiteColor),
                onPressed: () {
                  setState(() {
                    _currentMonth = DateTime(
                        _currentMonth.year, _currentMonth.month + 1, 1);
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(List<DateTime> days) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: pinkColor),
        color: blackColor.withOpacity(0.9),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate dimensions based on available space
          final cellWidth = (constraints.maxWidth) / 7;
          final cellHeight =
              cellWidth * (20 / 22); // Maintain SVG's aspect ratio (22:25)

          return Table(
            columnWidths: {
              for (int i = 0; i <= 7; i++) i: FixedColumnWidth(cellWidth),
            },
            children: [
              TableRow(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((d) => Center(
                          child: CustomText(
                            text: d,
                            textColor: pinkColor,
                            textSize: 12, // Responsive text size
                          ),
                        ))
                    .toList(),
              ),
              ...List.generate(
                5,
                (row) => TableRow(
                  children: List.generate(
                    7,
                    (col) {
                      final date = days[row * 7 + col];

                      final isWithinRange = date.isAfter(widget.sessionStartDate
                              .subtract(const Duration(days: 1))) &&
                          date.isBefore(widget.sessionEndDate
                              .add(const Duration(days: 1)));

                      return GestureDetector(
                        onTap: () => _handleDateTap(date),
                        child: Obx(
                          () => Container(
                            margin: const EdgeInsets.all(2),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: buildYourEventController.selectedDates
                                        .contains(date)
                                    ? whiteColor
                                    : null,
                                // shape: BoxShape.circle,
                                borderRadius: BorderRadius.circular(
                                    cellWidth / 2), // Maintain SVG's rx ratio
                              ),
                              child: SizedBox(
                                width: cellWidth,
                                height: cellHeight,
                                child: Center(
                                  child: CustomText(
                                    text: date.day.toString(),
                                    textColor: isWithinRange
                                        ? pinkColor
                                        : pinkColor.withOpacity(0.4),
                                    textSize: 13, // Responsive text size
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
