import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/controller/home_controller.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_detail_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:swipe_refresh/swipe_refresh.dart';

class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  HomeController homeController = Get.put(HomeController());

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
    bool isMobile = MediaQueryData.fromWindow(WidgetsBinding.instance.window)
            .size
            .shortestSide <
        600;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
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
                      fontSize: isTab() ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      fontFamily: "Kanit"),
                  dividerColor: Colors.transparent,
                  indicator: const BoxDecoration(
                    color: pinkColor,
                  ),
                  labelColor: whiteColor,
                  unselectedLabelColor: whiteColor,
                  controller: tabController,
                  onTap: (index) {
                    homeController.hitGetOpportunitiesApi();
                  },
                  tabs: const [
                    Tab(
                      text: 'Not Responded',
                    ),
                    Tab(
                      text: 'Applied',
                    ),
                  ]),
            ),
            Expanded(
                child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    controller: tabController,
                    children: [
                  Obx(() {
                    return commonList(homeController.notRespondingList);
                  }),
                  Obx(() {
                    return commonList(homeController.appliedList);
                  }),
                ]))
          ],
        ),
      ),
    );
  }

  commonList(List<OpportunitiesModel> list) {
    return list.isEmpty
        ? CustomWidgets.noDataPlaceHolder()
        : ListView.builder(
            shrinkWrap: true,
            itemCount: list.length,
            itemBuilder: (context, index) {
              OpportunitiesModel model = list[index];
              return InkWell(
                onTap: () {
                  homeController.opportunitiesId.value =
                      model.opportunityId ?? "";
                  homeController.sessionId.value = model.sessionId ?? "";
                  homeController.id.value = model.id ?? "";
                  homeController.hitGetOpportunitiesByIdApi();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  margin: const EdgeInsets.only(bottom: 10),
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
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: model.startDate != null
                                ? CustomWidgets
                                    .formattedStringDateTimeWithFormatIOS(
                                        model.startDate ?? "", "MM/dd/yyyy")
                                : "",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          SizedBox(
                            height: 0.5.h,
                          ),
                          CustomText(
                            text: (model.timeIn != null
                                    ? CustomWidgets
                                        .formattedStringDateTimeWithFormatIOS(
                                            model.timeIn ?? "", "hh:mm a")
                                    : "") +
                                " - " +
                                (model.timeEnd != null
                                    ? CustomWidgets
                                        .formattedStringDateTimeWithFormatIOS(
                                            model.timeEnd ?? "", "hh:mm a")
                                    : ""),
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                        ],
                      )),
                      Expanded(
                          child: CustomText(
                        text: model.positionName ?? "",
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      )),
                      Expanded(
                          child: CustomText(
                        text: model.location ?? "",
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
