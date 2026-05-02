import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CommonDropdown<T> extends StatefulWidget {
  final String? heading;
  final String? hintText;
  final List<T> items;
  final T? selectedValue;
  final String? selectedValueText;
  final String Function(T) displayText;
  final ValueChanged<T?> onChanged;
  final bool isDisabled;

  const CommonDropdown({
    super.key,
    this.heading,
    this.hintText,
    required this.items,
    this.selectedValue,
    this.selectedValueText,
    required this.displayText,
    required this.onChanged,
    this.isDisabled = false,
  });

  @override
  State<CommonDropdown<T>> createState() => _CommonDropdownState<T>();
}

class _CommonDropdownState<T> extends State<CommonDropdown<T>> {
  bool isDropdownOpen = false;

  @override
  Widget build(BuildContext context) {
    // Check if selectedValue exists in items
    final bool selectedValueExists = widget.selectedValue != null &&
        widget.items.any((item) => item == widget.selectedValue);

    // Determine what text to show when the dropdown is closed (selected value display)
    String? displaySelectedText;
    if (widget.selectedValue != null) {
      if (widget.selectedValueText != null &&
          widget.selectedValueText!.isNotEmpty) {
        displaySelectedText = widget.selectedValueText;
      } else {
        // Fallback to displayText only if the value is of type T
        displaySelectedText = widget.displayText(widget.selectedValue as T);
      }
    } else {
      displaySelectedText = widget.selectedValueText ?? widget.hintText;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((widget.heading ?? "").isNotEmpty)
          Text(
            widget.heading ?? "",
            style: TextStyle(
              color: whiteColor,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        SizedBox(height: (widget.heading ?? "").isNotEmpty ? 5 : 0),
        Container(
          height: 6.h,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.isDisabled ? Colors.grey : pinkColor,
              width: 0.8,
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: IgnorePointer(
            ignoring: widget.isDisabled,
            child: DropdownButtonHideUnderline(
              child: DropdownButton2<T>(
                isExpanded: true,
                isDense: true,
                dropdownStyleData: DropdownStyleData(
                  padding: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: pinkColor,
                      width: 1,
                    ),
                  ),
                  elevation: 0,
                ),
                hint: Text(
                  displaySelectedText ?? widget.hintText ?? "Select Option",
                  style: TextStyle(
                    fontSize: isTab() ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: displaySelectedText != null
                        ? whiteColor
                        : lightWhiteColor,
                  ),
                ),
                // Only set value if it exists in the current items list
                value: selectedValueExists ? widget.selectedValue : null,
                items: widget.items.map((item) {
                  return DropdownMenuItem<T>(
                    value: item,
                    child: CustomText(
                      text: widget.displayText(item),
                      textSize: isTab() ? 8 : 11,
                      textColor: whiteColor,
                    ),
                  );
                }).toList(),
                onChanged: widget.isDisabled ? null : widget.onChanged,
                style: TextStyle(
                  fontSize: isTab() ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                  color: whiteColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool isTab() {
    return MediaQuery.of(context).size.width > 600;
  }
}
