import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/controller/home_controller.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_detail_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  HomeController homeController= Get.put(HomeController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    homeController.hitGetOpportunitiesApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            Center(
                child: CustomText(
              text: "Opportunities".toUpperCase(),
              textColor: greenColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            )),
            SizedBox(
              height: 1.5.h,
            ),
            Container(
              height: 5.5.h,
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(5)),
              child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(
                      fontSize: 12.sp,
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
                      text: 'Not Responded',
                    ),
                    Tab(
                      text: 'Applied',
                    ),
                  ]),
            ),
            SizedBox(
              height: 2.h,
            ),
            Expanded(
                child: TabBarView(
                    physics: NeverScrollableScrollPhysics(),
                    controller: tabController, children: [
                  Obx(
                    () {
                      return ListView.builder(
                          shrinkWrap: true,
                          itemCount: homeController.notRespondingList.length,
                          itemBuilder: (context, index) {
                            OpportunitiesModel model =homeController.notRespondingList[index];
                            return InkWell(
                              onTap: (){
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => OpportunitiesDetailScreen()),
                                );
                                // Get.toNamed(Routes.opportunitiesDetailScreen);
                              },
                              child: Container(
                                padding:
                                EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                                margin: EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    color: index.isEven
                                        ? whiteColor.withAlpha(30)
                                        : Colors.transparent,
                                    border: Border.all(
                                        color: whiteColor.withAlpha(30), width: 1.5),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    Expanded(
                                        child: CustomText(
                                          text: '4.29.24 - 5.5.24',
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )),
                                    Expanded(
                                        child: CustomText(
                                          text: 'Kentucky Derby Lighting Assist',
                                          textAlign: TextAlign.center,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )),
                                    Expanded(
                                        child: CustomText(
                                          text: 'Louisville, KY Churchill Downs',
                                          textAlign: TextAlign.end,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        ))
                                  ],
                                ),
                              ),
                            );
                          });
                    }
                  ),
                      commonList()
            ]))
          ],
        ),
      ),
    );
  }

  commonList(){
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 8,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: (){
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OpportunitiesDetailScreen()),
              );
              // Get.toNamed(Routes.opportunitiesDetailScreen);
            },
            child: Container(
              padding:
              EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isEven
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border: Border.all(
                      color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  Expanded(
                      child: CustomText(
                        text: '4.29.24 - 5.5.24',
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )),
                  Expanded(
                      child: CustomText(
                        text: 'Kentucky Derby Lighting Assist',
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )),
                  Expanded(
                      child: CustomText(
                        text: 'Louisville, KY Churchill Downs',
                        textAlign: TextAlign.end,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      ))
                ],
              ),
            ),
          );
        });
  }
}
