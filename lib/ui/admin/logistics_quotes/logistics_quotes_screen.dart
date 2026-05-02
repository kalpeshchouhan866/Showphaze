import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/logistics_quotes_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/logistics_quotes/controller/logistics_quotes_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class LogisticsQuotesScreen extends StatefulWidget {
  const LogisticsQuotesScreen({super.key});

  @override
  State<LogisticsQuotesScreen> createState() => _LogisticsQuotesScreenState();
}

class _LogisticsQuotesScreenState extends State<LogisticsQuotesScreen> {
  TextEditingController searchController = TextEditingController();
  final logisticsController = Get.put(LogisticsQuotesController());
  bool isLoading = true;
  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      logisticsController.hitGetAllLogisticsQuotesApi();
      // Add a small delay to ensure the API call has started
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 1.h,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Logistics Quotes",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: searchController,
                            onSumbit: (value) {
                              if ((value ?? "").isNotEmpty) {
                                logisticsController
                                    .getAllLogisticsQuotesSearchEnable
                                    .value = true;

                                logisticsController.page.value = 1;
                                logisticsController.hitGetAllLogisticsQuotesApi(
                                  search: value ?? "",
                                );
                              } else {
                                logisticsController
                                    .getAllLogisticsQuotesSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                logisticsController
                                    .getAllLogisticsQuotesSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        // if (!isFromContractor!)
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    commonList()
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  commonList() {
    return Expanded(
      child: isLoading // Add this condition
          ? CustomWidgets.cupertino()
          : Obx(() {
              List<LogisticsQuotesModel> getAllLogisticsData =
                  logisticsController.getAllLogisticsQuotesSearchEnable.value
                      ? logisticsController.getAllLogisticsQuotesSearchList
                      : logisticsController.getAllLogisticsQuotesList;

              return RefreshIndicator(
                backgroundColor: pinkColor,
                color: whiteColor,
                onRefresh: () async {
                  logisticsController.hitGetAllLogisticsQuotesApi();
                },
                child: ListView.builder(
                  shrinkWrap: true,
                  controller: logisticsController.scrollController,
                  itemCount: getAllLogisticsData.length,
                  itemBuilder: (context, index) {
                    LogisticsQuotesModel model = getAllLogisticsData[index];

                    return InkWell(
                      onTap: () {
                        Get.toNamed(Routes.logisticsQuotesDetailScreen,
                            arguments: {"logisticsQuotes": model});
                        // Handle navigation
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: index.isEven
                              ? whiteColor.withOpacity(0.05)
                              : whiteColor.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: whiteColor.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            CustomText(
                              text:
                                  "Client Name: ${model.contactInformation?.firstName ?? ''} ${model.contactInformation?.lastName ?? ''}",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            SizedBox(height: 0.8.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                customTitleWidget(
                                    title: "Pick-up Date: ",
                                    value: CustomWidgets.formattedStringDates(
                                        model.origin?.pickUpDate ?? "")),
                                customTitleWidget(
                                    isEnd: true,
                                    title: "Requested Date: ",
                                    value: CustomWidgets.formattedStringDates(
                                            model.destination?.pickUpDate ??
                                                "") ??
                                        ""),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: customTitleWidget(
                                      title: "Pick-up Location: ",
                                      value:
                                          model.origin?.pickUpLocation ?? ""),
                                ),
                                Expanded(
                                  child: customTitleWidget(
                                      isEnd: true,
                                      title: "Delivery Location: ",
                                      value:
                                          model.destination?.pickUpLocation ??
                                              ""),
                                ),
                              ],
                            ),
                            // Locations
                            // Row(
                            //   crossAxisAlignment: CrossAxisAlignment.start,
                            //   children: [
                            //     const Icon(Icons.location_on,
                            //         size: 16, color: whiteColor),
                            //     const SizedBox(width: 6),
                            //     Expanded(
                            //       child: Row(
                            //         crossAxisAlignment: CrossAxisAlignment.start,
                            //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            //         children: [
                            //           Expanded(
                            //             child: CustomText(
                            //               text:
                            //                   "Pickup: ${model.origin?.pickUpLocation ?? 'N/A'}",
                            //               textColor: whiteColor,
                            //               textSize: 10,
                            //             ),
                            //           ),
                            //           SizedBox(
                            //             width: 2.w,
                            //           ),
                            //           Expanded(
                            //             child: CustomText(
                            //               textAlign: TextAlign.end,
                            //               text:
                            //                   "Delivery: ${model.destination?.pickUpLocation ?? 'N/A'}",
                            //               textColor: whiteColor,
                            //               textSize: 10,
                            //             ),
                            //           ),
                            //         ],
                            //       ),
                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
    );
  }

  Widget customTitleWidget(
      {required String title, required String value, bool isEnd = false}) {
    return Column(
      crossAxisAlignment:
          isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          textColor: whiteColor,
          textSize: 10,
        ),
        CustomText(
          maxlines: 2,
          overflow: TextOverflow.ellipsis,
          text: value,
          textColor: whiteColor,
          textSize: 10,
        ),
      ],
    );
  }
}
