import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/home/pre_book_contractors/controller/pre_book_contractors_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class CustomCalendarWithRange extends StatefulWidget {
  final DateTime initialDate;
  final DateTime startDate;
  final DateTime endDate;
  final Function(List<DateTime>) onDatesSelected;
  final DateTime? externalRangeStart;
  final DateTime? externalRangeEnd;
  final Widget? additionalWidget;
  final bool isEnabled;

  const CustomCalendarWithRange(
      {super.key,
      required this.initialDate,
      required this.startDate,
      required this.endDate,
      required this.onDatesSelected,
      this.externalRangeStart,
      this.externalRangeEnd,
      this.additionalWidget,
      this.isEnabled = true});

  @override
  State<CustomCalendarWithRange> createState() =>
      _CustomCalendarWithRangeState();
}

class _CustomCalendarWithRangeState extends State<CustomCalendarWithRange> {
  late DateTime _currentMonth;
  final preBookContractorsController = Get.find<PreBookContractorsController>();

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.initialDate;
    _handleExternalRange();
  }

  @override
  void didUpdateWidget(CustomCalendarWithRange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.externalRangeStart != widget.externalRangeStart ||
        oldWidget.externalRangeEnd != widget.externalRangeEnd) {
      _handleExternalRange();
    }
  }

  void _handleExternalRange() {
    if (widget.externalRangeStart != null && widget.externalRangeEnd != null) {
      final newRange = _generateDateRange(
        widget.externalRangeStart!,
        widget.externalRangeEnd!,
      );

      // Only update if the range has actually changed
      if (!_areDateListsEqual(
          preBookContractorsController.externalRangeDates, newRange)) {
        preBookContractorsController.externalRangeDates.value = newRange;
        _updateSelectedDates();
      }
    } else {
      preBookContractorsController.externalRangeDates.value = [];
      _updateSelectedDates();
    }
  }

  bool _areDateListsEqual(List<DateTime> a, List<DateTime> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!isSameDay(a[i], b[i])) return false;
    }
    return true;
  }

  List<DateTime> _generateDateRange(DateTime start, DateTime end) {
    List<DateTime> dates = [];
    DateTime current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  void _updateSelectedDates() {
    final combined = {
      ...preBookContractorsController.selectedDates,
      ...preBookContractorsController.externalRangeDates
    }.toList();

    combined.sort((a, b) => a.compareTo(b));
    preBookContractorsController.selectedDates.value = combined;
    widget.onDatesSelected(combined);
  }

  List<DateTime> _getCalendarDays() {
    final first = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final dayBefore = (first.weekday - 1) % 7;
    final firstDay = first.subtract(Duration(days: dayBefore));
    return List.generate(35, (i) => firstDay.add(Duration(days: i)));
  }

  void _handleDateTap(DateTime date) {
    if (!widget.isEnabled || !_isDateSelectable(date)) return;

    setState(() {
      final dates =
          List<DateTime>.from(preBookContractorsController.selectedDates);
      final existingIndex = dates.indexWhere((d) => isSameDay(d, date));

      if (existingIndex != -1) {
        dates.removeAt(existingIndex);
      } else {
        dates.add(date);
      }

      preBookContractorsController.selectedDates.value = dates;
      widget.onDatesSelected(dates);
    });
  }

  bool _isDateSelectable(DateTime date) {
    return date.isAfter(widget.startDate.subtract(const Duration(days: 1))) &&
        date.isBefore(widget.endDate.add(const Duration(days: 1)));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final days = _getCalendarDays();
      final selectedDates = preBookContractorsController.selectedDates;
      final externalDates = preBookContractorsController.externalRangeDates;

      return Column(
        children: [
          Material(
            elevation: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCalendarHeader(),
                _buildCalendarGrid(days, selectedDates, externalDates),
                if (selectedDates.isNotEmpty)
                  _buildSelectedDatesChips(selectedDates),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSelectedDatesChips(List<DateTime> selectedDates) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: pinkColor),
        color: blackColor,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children:
                selectedDates.map((date) => _buildDateChip(date)).toList(),
          ),
          if (widget.additionalWidget != null) widget.additionalWidget!,
        ],
      ),
    );
  }

  Widget _buildDateChip(DateTime date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: widget.isEnabled ? blackColor : pinkColor,
        border: Border.all(color: whiteColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(
            text: DateFormat('E MM/dd/yyyy').format(date),
            textSize: 10,
            textColor: whiteColor,
          ),
          if (widget.isEnabled) const SizedBox(width: 8),
          if (widget.isEnabled)
            InkWell(
              onTap: widget.isEnabled ? () => _removeDate(date) : null,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: whiteColor),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(
                  Icons.close_sharp,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _removeDate(DateTime date) {
    setState(() {
      final dates =
          List<DateTime>.from(preBookContractorsController.selectedDates);
      dates.removeWhere((d) => isSameDay(d, date));
      preBookContractorsController.selectedDates.value = dates;
      widget.onDatesSelected(dates);
    });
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
            child: Text(
              DateFormat('MMMM y').format(_currentMonth),
              style: const TextStyle(color: pinkColor, fontSize: 11),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_outlined,
                    color: whiteColor),
                onPressed: () => setState(() {
                  _currentMonth =
                      DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
                }),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_outlined,
                    color: whiteColor),
                onPressed: () => setState(() {
                  _currentMonth =
                      DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(
    List<DateTime> days,
    List<DateTime> selectedDates,
    List<DateTime> externalDates,
  ) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: pinkColor),
        color: blackColor.withOpacity(0.9),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cellWidth = constraints.maxWidth / 7;
          final cellHeight = cellWidth * (20 / 22);

          return Table(
            columnWidths: {
              for (int i = 0; i < 7; i++) i: FixedColumnWidth(cellWidth)
            },
            children: [
              TableRow(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((d) => Center(
                          child: Text(
                            d,
                            style:
                                const TextStyle(color: pinkColor, fontSize: 12),
                          ),
                        ))
                    .toList(),
              ),
              ...List.generate(
                5,
                (row) => TableRow(
                  children: List.generate(
                    7,
                    (col) => _buildCalendarCell(
                      days[row * 7 + col],
                      cellWidth,
                      cellHeight,
                      selectedDates,
                      externalDates,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalendarCell(
    DateTime date,
    double cellWidth,
    double cellHeight,
    List<DateTime> selectedDates,
    List<DateTime> externalDates,
  ) {
    final isSelectable = _isDateSelectable(date);
    final isSelected = selectedDates.any((d) => isSameDay(d, date));
    final isExternal = externalDates.any((d) => isSameDay(d, date));

    return GestureDetector(
      onTap: () => _handleDateTap(date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? whiteColor
              : isExternal
                  ? pinkColor.withOpacity(0.3)
                  : null,
          borderRadius: BorderRadius.circular(cellWidth / 2),
        ),
        child: SizedBox(
          width: cellWidth,
          height: cellHeight,
          child: Center(
            child: Text(
              date.day.toString(),
              style: TextStyle(
                color: (isSelectable && widget.isEnabled)
                    ? pinkColor
                    : pinkColor.withOpacity(0.4),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
