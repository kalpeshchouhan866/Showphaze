import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/resouces_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/resources/controller/resorcues_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ResourceScreen extends StatefulWidget {
  const ResourceScreen({super.key});

  @override
  State<ResourceScreen> createState() => _ResourceScreenState();
}

class _ResourceScreenState extends State<ResourceScreen>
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
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            Center(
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
                    resourcesController.hitGetResourcesApi(search: value ?? "");
                  } else {
                    resourcesController.isSearchEnable.value = false;
                  }
                },
                onChanged: (value) {
                  if ((value ?? "").isNotEmpty) {
                  } else {
                    resourcesController.isSearchEnable.value = false;
                  }
                },
                prefixIcon: "assets/images/ic_search.png"),
            Expanded(
              child: Obx(() {
                List<ResourcesModel> resourcesList =
                    resourcesController.isSearchEnable.value
                        ? resourcesController.resourcesSearchList
                        : resourcesController.resourcesList;
                return ListView.builder(
                    shrinkWrap: true,
                    itemCount: resourcesList.length,
                    scrollDirection: Axis.vertical,
                    itemBuilder: (context, index) {
                      ResourcesModel model = resourcesList[index];
                      return InkWell(
                        onTap: () {
                          resourcesController.resourcesModel.value = model;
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
                                  color: whiteColor.withAlpha(30), width: 1.5),
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: CustomText(
                                text: CustomWidgets.formattedStringDate2(
                                        model.eventStart ?? "") +
                                    " - " +
                                    CustomWidgets.formattedStringDate2(
                                        model.eventEnd ?? ""),
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              )),
                              Expanded(
                                  child: CustomText(
                                text: "${model.eventName ?? ""} (${model.positionName??""})",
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
          ],
        ),
      ),
    );
  }
}
