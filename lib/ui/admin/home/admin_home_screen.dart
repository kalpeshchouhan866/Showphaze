import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/new_request/event_deatil_screen.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          CommonHeading(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: TabBar(
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: TextStyle(
                            fontSize: isTab() ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Kanit"),
                        dividerColor: Colors.transparent,
                        indicator: const BoxDecoration(
                          color: pinkColor,
                        ),
                        labelColor: whiteColor,
                        unselectedLabelColor: whiteColor,
                        controller: tabController,
                        tabs: const [
                          Tab(
                            text: 'New Requests',
                          ),
                          Tab(
                            text: 'Estimate ',
                          ),
                          Tab(
                            text: 'Events',
                          ),
                        ]),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        Column(
                          children: [
                            CustomText(
                              text: "New Requests",
                              textColor: whiteColor,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Container(
                                  height: 5.5.h,
                                  width: 5.5.h,
                                  margin: const EdgeInsets.only(bottom: 5),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF00FF),
                                          Color(0xFF8F00FF),
                                        ],
                                        begin: FractionalOffset(0.0, 0.0),
                                        end: FractionalOffset(1.0, 0.0),
                                        stops: [0.0, 1.0],
                                        tileMode: TileMode.clamp),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(color: whiteColor),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.add,
                                      color: whiteColor,
                                      size: 25,
                                    ),
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            commonList(0),
                          ],
                        ),
                        Column(
                          children: [
                            CustomText(
                              text: "Estimate",
                              textColor: whiteColor,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Container(
                                  height: 5.5.h,
                                  width: 5.5.h,
                                  margin: const EdgeInsets.only(bottom: 5),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF00FF),
                                          Color(0xFF8F00FF),
                                        ],
                                        begin: FractionalOffset(0.0, 0.0),
                                        end: FractionalOffset(1.0, 0.0),
                                        stops: [0.0, 1.0],
                                        tileMode: TileMode.clamp),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(color: whiteColor),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.add,
                                      color: whiteColor,
                                      size: 25,
                                    ),
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child:  commonList(1))
                          ],
                        ),
                            Column(
                              children: [
                                CustomText(
                                  text: "Events",
                                  textColor: whiteColor,
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        controller: TextEditingController(),
                                        hintText: "Search here",
                                        prefixIcon: "assets/images/ic_search.png",
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Container(
                                      height: 5.5.h,
                                      width: 5.5.h,
                                      margin: const EdgeInsets.only(bottom: 5),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFFF00FF),
                                              Color(0xFF8F00FF),
                                            ],
                                            begin: FractionalOffset(0.0, 0.0),
                                            end: FractionalOffset(1.0, 0.0),
                                            stops: [0.0, 1.0],
                                            tileMode: TileMode.clamp),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(color: whiteColor),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.add,
                                          color: whiteColor,
                                          size: 25,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                commonList(0),
                              ],
                            ),
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  commonList(int tabIndex) {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 5,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              if (tabIndex == 0) {
                Get.toNamed(Routes.eventDetailScreen);
              } else if (tabIndex == 1) {
                Get.toNamed(Routes.estimateDetailScreen);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isEven
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  Expanded(
                      child: CustomText(
                    text: "4.29.24 - 5.5.24",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  )),
                  Expanded(
                      child: CustomText(
                    text: "Kentucky Derby\nLighting Assist",
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  )),
                  Expanded(
                      child: CustomText(
                    text: tabIndex==1?"Estimate: \$2,000.00\nProfit: \$100.00":"Louisville, KY\nChurchill Downs",
                    textAlign: TextAlign.end,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  ))
                ],
              ),
            ),
          );
        });
  }
}
