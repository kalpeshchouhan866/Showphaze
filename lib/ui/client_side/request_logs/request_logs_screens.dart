import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_widgets.dart';

class RequestLogsScreen extends StatefulWidget {
  const RequestLogsScreen({super.key});

  @override
  State<RequestLogsScreen> createState() => _RequestLogsScreenState();
}

class _RequestLogsScreenState extends State<RequestLogsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Column(
        children: [
          CommonHeading(),
          SizedBox(
            height: 1.h,
          ),
          CustomDropdownButton(
            items: [],
            onChanged: (value) {},
            selectedValue: "Event Name (Venue)",
          ),
          SizedBox(
            height: 2.h,
          ),
          // CustomTextField(
          //   controller: TextEditingController(),
          //   hintText: "Type here to search any log...",
          //   prefixIcon: "assets/images/ic_search.png",
          // ),
          // SizedBox(
          //   height: 1.h,
          // ),
          Expanded(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: 8,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {},
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          color: index.isEven
                              ? whiteColor.withAlpha(30)
                              : Colors.transparent,
                          border: Border.all(
                              color: whiteColor.withAlpha(30), width: 1.5),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: 'Log Title Here',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          CustomText(
                            text:
                                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: 'Activity Time:  ',
                                textColor: whiteColor.withAlpha(90),
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                              ),
                              CustomText(
                                text: '10:12 am jan 20, 2024',
                                textAlign: TextAlign.end,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 9,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                }),
          )
        ],
      ),
    );
  }
}
