import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class CustomDropdownButton extends StatelessWidget {
  final List<String> items;
  final String? selectedValue;
  final String? heading;
  final String? suggestion;
  final ValueChanged<String?> onChanged;

  const CustomDropdownButton({
    super.key,
    required this.items,
    this.selectedValue,
    required this.onChanged,
    this.heading,
    this.suggestion,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Text(
            heading ?? "",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              height: 6.h,
              // or adjust it according to your needs
              width: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.width
                  : MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 0.8),
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: Colors.transparent),
                  // Add this line
                  iconEnabledColor: Colors.transparent,
                  // This is no longer necessary

                  isExpanded: true,
                  isDense: true,
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  hint: Text(
                    ((selectedValue ?? '') == '')
                        ? (suggestion ?? '')
                        : (selectedValue ?? ''),
                    style: TextStyle(
                        fontSize: isTab() ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: ((selectedValue ?? '') == '')
                            ? lightWhiteColor
                            : whiteColor),
                  ),
                  items: items.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: isTab() ? 8.sp : 11.sp,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onChanged,
                ),
              ),
            ),
            const Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.keyboard_arrow_down_sharp,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
