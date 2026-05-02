import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/ui/client_side/event_rate_list/controller/client_event_rate_list_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ClientEventRateListScreen extends StatefulWidget {
  const ClientEventRateListScreen({super.key});

  @override
  State<ClientEventRateListScreen> createState() =>
      _ClientEventRateListScreenState();
}

class _ClientEventRateListScreenState extends State<ClientEventRateListScreen> {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  Timer? _debounce;

  final ClientEventRateListController controller =
      Get.put(ClientEventRateListController());

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      controller.fetchRateListByCityForClientSide();
    });

    // Add scroll listener for pagination
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        if (!controller.isLoadingMore.value &&
            controller.clientEventRateList.length <
                controller.totalCount.value) {
          controller.loadMoreRateLists();
        }
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    scrollController.dispose();
    super.dispose();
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const Center(
                  child: CustomText(
                    text: "Event Rate List",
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
                          _debounce?.cancel();
                          if ((value ?? "").isNotEmpty) {
                            controller.searchRateLists(value!.trim());
                          } else {
                            controller.searchQuery.value = '';
                            controller.fetchRateListByCityForClientSide();
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();

                          _debounce =
                              Timer(const Duration(milliseconds: 500), () {
                            if ((value ?? "").isNotEmpty) {
                              controller.searchRateLists(value!.trim());
                            } else {
                              controller.searchQuery.value = '';
                              controller.fetchRateListByCityForClientSide();
                            }
                          });
                          return null;
                        },
                        maxLines: 1,
                        iscrossbtn: true,
                        hintText: "Search here",
                        prefixIcon: "assets/images/ic_search.png",
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 2.h,
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.clientEventRateList.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  // Show loading indicator at the end
                  if (index == controller.clientEventRateList.length) {
                    return controller.isLoadingMore.value
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : const SizedBox.shrink();
                  }

                  final item = controller.clientEventRateList[index];
                  return InkWell(
                    onTap: () async {
                      await ApiService.downloadRateListPDF(
                          fileName: 'Rate-List-${item.id}',
                          additionalData: {
                            'clientId': item.clientId,
                            'forClient': true,
                            'id': item.id,
                            'isMaster': item.isMaster,
                            'visibility': {
                              'showClientRate': true,
                              'showPayrollCost': false,
                              'showProfit': false,
                              'showTechRate': false,
                            }
                          });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pinkColor),
                        color: blackColor,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: item.client?.companyName ??
                                ("${item.client?.firstName} ${item.client?.lastName}"),
                            textColor: pinkColor,
                            textSize: 13,
                          ),
                          SizedBox(
                            height: 0.5.h,
                          ),
                          Row(
                            children: [
                              CustomText(
                                text: "City:",
                                textColor: whiteColor,
                                textSize: 10,
                              ),
                              SizedBox(width: 1.w),
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: (item.cityId ?? "")
                                      .split(',')
                                      .map((city) => city.trim())
                                      .where((city) => city.isNotEmpty)
                                      .map((city) => Chip(
                                            label: CustomText(
                                              text: city,
                                              textColor: whiteColor,
                                              textSize: 9,
                                            ),
                                            backgroundColor: pinkColor,
                                            padding: EdgeInsets.zero,
                                          ))
                                      .toList(),
                                ),
                              ),
                            ],
                          ),
                          if (item.comment != null && item.comment!.isNotEmpty)
                            SizedBox(
                              height: 0.5.h,
                            ),
                          if (item.comment != null && item.comment!.isNotEmpty)
                            CustomText(
                              text: "Note: ${item.comment ?? ""}",
                              textColor: whiteColor,
                              textSize: 9,
                              maxlines: 2,
                              overflow: TextOverflow.ellipsis,
                            )
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return SizedBox(
                    height: 1.5.h,
                  );
                },
                itemCount: controller.clientEventRateList.length + 1,
              );
            }),
          ),
        ],
      )),
    );
  }
}
