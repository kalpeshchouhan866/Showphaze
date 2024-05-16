import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:sizer/sizer.dart';

class CustomDropdownButton extends StatelessWidget {
  final List<String> items;
  final String? selectedValue;
  final String? heading;
  final ValueChanged<String?> onChanged;

  const CustomDropdownButton({
    Key? key,
    required this.items,
    this.selectedValue,
    required this.onChanged, this.heading,
  }) : super(key: key);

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
              color:  Colors.white ,
              fontWeight: FontWeight.w300,
              fontSize: 12.sp,
            ),
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            Container(
              height: 5.h, // or adjust it according to your needs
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
                  iconEnabledColor: Colors.transparent,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  hint: Text(
                    selectedValue ?? "Select City",
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  items: items.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 13,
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
                  padding: EdgeInsets.only(right: 15),
                  child: Icon(Icons.keyboard_arrow_down_sharp,color: Colors.white,),
                ),
              ),
            )
          ],
        ),
      ],
    );
  }
}
