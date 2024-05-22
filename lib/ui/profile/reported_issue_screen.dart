import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/colors.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_widgets.dart';

class ReportedIssueScreen extends StatefulWidget {
  const ReportedIssueScreen({super.key});

  @override
  State<ReportedIssueScreen> createState() => _ReportedIssueScreenState();
}

class _ReportedIssueScreenState extends State<ReportedIssueScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 1.5.h,
              ),
              Center(
                  child: CustomText(
                text: "Reported Issues".toUpperCase(),
                textColor: greenColor,
                fontWeight: FontWeight.w500,
                textSize: 20,
              )),
              SizedBox(
                height: 1.5.h,
              ),
              Expanded(
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 15),
                          margin: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                              border: Border.all(color: whiteColor),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomText(
                                      text: "Event Name",
                                      textColor: whiteColor,
                                      textSize: 13,
                                    ),
                                  ),
                                  Expanded(
                                      child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                            color: whiteColor.withAlpha(30),
                                            borderRadius:
                                                BorderRadius.circular(6)),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 5),
                                        child: CustomText(
                                          text: "Not Responded",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w500,
                                          textSize: 10,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      CustomText(
                                        text: 'Raised 2 months ago',
                                        textColor: whiteColor,
                                        fontWeight: FontWeight.w300,
                                        textSize: 11,
                                      ),
                                    ],
                                  ))
                                ],
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              SizedBox(
                                height: 2.h,
                                child: Center(
                                  child: Flex(
                                    direction: Axis.vertical,
                                    children: [
                                      const MySeparator(color: whiteColor),
                                    ],
                                  ),
                                ),
                              ),
                              CustomText(
                                text: "My Request".toUpperCase(),
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                    color: whiteColor.withAlpha(30),
                                    borderRadius: BorderRadius.circular(6)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 5),
                                child: CustomText(
                                  text:
                                      "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nam volutpat, felis ac ultrices sollicitudin, neque risus sollicitudin dolor, viverra rhoncus mi arcu ac elit.",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                  textSize: 10,
                                ),
                              ),
                            ],
                          ),
                        );
                      }))
            ],
          ),
        ),
      ),
    );
  }
}

class MySeparator extends StatelessWidget {
  const MySeparator({Key? key, this.height = 1, this.color = Colors.black})
      : super(key: key);
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 10.0;
        final dashHeight = height;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
        );
      },
    );
  }
}
