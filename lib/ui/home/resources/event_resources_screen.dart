import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/resources/controller/resorcues_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class EventResourcesScreen extends StatefulWidget {
  const EventResourcesScreen({super.key});

  @override
  State<EventResourcesScreen> createState() => _EventResourcesScreenState();
}

class _EventResourcesScreenState extends State<EventResourcesScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final searchController = TextEditingController();

  final resourcesController = Get.put(ResourcesController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {});
    resourcesController.hitGetResourcesApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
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
                  children: [
                    const Center(
                        child: CustomText(
                      text: "Resources",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w500,
                      textSize: 20,
                    )),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    CustomTextField(
                        controller: searchController,
                        hintText: 'Search here',
                        textInputAction: TextInputAction.search,
                        onSumbit: (value) {
                          if ((value ?? "").isNotEmpty) {
                            resourcesController.isSearchEnable.value = true;
                            resourcesController.page.value = 1;
                            resourcesController.hitGetResourcesApi(
                                search: value ?? "");
                          } else {
                            resourcesController.isSearchEnable.value = false;
                            resourcesController.page.value = 1;
                            resourcesController.hitGetResourcesApi();
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                          } else {
                            resourcesController.isSearchEnable.value = false;
                          }
                          return null;
                        },
                        prefixIcon: "assets/images/ic_search.png"),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        backgroundColor: pinkColor,
                        color: whiteColor,
                        onRefresh: () async {
                          resourcesController.page.value = 1;
                          await resourcesController.hitGetResourcesApi();
                        },
                        child: Obx(() {
                          List<ResourcesModel> resourcesList =
                              resourcesController.isSearchEnable.value
                                  ? resourcesController.resourcesSearchList
                                  : resourcesController.resourcesList;
                          return ListView.builder(
                              controller: resourcesController.scrollController,
                              shrinkWrap: true,
                              itemCount: resourcesList.length,
                              scrollDirection: Axis.vertical,
                              itemBuilder: (context, index) {
                                ResourcesModel model = resourcesList[index];
                                return InkWell(
                                  onTap: () {
                                    resourcesController.resourcesModel.value =
                                        model;
                                    resourcesController.resourcesId.value =
                                        model.eventId ?? "";
                                    Get.toNamed(Routes.resourceDetailScreen);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 15),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                        color: index.isEven
                                            ? whiteColor.withAlpha(30)
                                            : Colors.transparent,
                                        border: Border.all(
                                            color: whiteColor.withAlpha(30),
                                            width: 1.5),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Row(
                                      children: [
                                        Expanded(
                                            child: CustomText(
                                          text:
                                              "${CustomWidgets.formattedStringDates(model.eventStart ?? "")} - ${CustomWidgets.formattedStringDates(model.eventEnd ?? "")}",
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text:
                                              "${model.eventName ?? ""} (${model.positionName ?? ""})",
                                          textAlign: TextAlign.center,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                          maxlines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        )),
                                        Expanded(
                                            child: CustomText(
                                          text: model.venue ?? "",
                                          textAlign: TextAlign.end,
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          maxlines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textSize: 10,
                                        ))
                                      ],
                                    ),
                                  ),
                                );
                              });
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
