import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';
import 'package:showphaze/app_flavor.dart';
import 'package:showphaze/network/model/client_event_rate_list_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_event_rate_list_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/custom_three_option_menu.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminEventRateListScreen extends StatefulWidget {
  const AdminEventRateListScreen({super.key});

  @override
  State<AdminEventRateListScreen> createState() =>
      _AdminEventRateListScreenState();
}

class _AdminEventRateListScreenState extends State<AdminEventRateListScreen> {
  final TextEditingController searchController = TextEditingController();
  final AdminEventRateListController controller =
      Get.put(AdminEventRateListController());
  Timer? _debounceTimer;

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      controller.getRateListByCity();
      controller.getTierCityData();
    });
    super.initState();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchController.dispose();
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      CustomTextField(
                        controller: searchController,
                        onSumbit: (value) {
                          return null;
                        },
                        onChanged: (value) {
                          _debounceTimer?.cancel();
                          _debounceTimer =
                              Timer(const Duration(milliseconds: 500), () {
                            controller.filterRateList(value ?? "");
                          });
                        },
                        hintText: "Search here",
                        prefixIcon: "assets/images/ic_search.png",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      buildTierCityWidget(),
                      SizedBox(
                        height: 1.h,
                      ),
                      buildEventRateListTile(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTierCityWidget() {
    final model = controller.tierCityData;
    return Obx(
      () => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: blackColor,
          border: Border.all(color: pinkColor),
        ),
        padding: const EdgeInsets.all(12),
        child: controller.isLoading.value
            ? Center(
                child: CircularProgressIndicator(
                  color: pinkColor,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Markets By Tier",
                    textSize: 12,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CustomText(
                        text: "Tier 1: ",
                        textSize: 11,
                        textColor: whiteColor,
                      ),
                      ...model.value.tier1?.cities
                              ?.map((e) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: pinkColor,
                                    ),
                                    child: CustomText(
                                      text: e,
                                      textSize: 9,
                                      textColor: whiteColor,
                                    ),
                                  ))
                              .toList() ??
                          [],
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CustomText(
                        text: "Tier 2: ",
                        textSize: 11,
                        textColor: whiteColor,
                      ),
                      ...model.value.tier2?.cities
                              ?.map((e) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: pinkColor,
                                    ),
                                    child: CustomText(
                                      text: e,
                                      textSize: 9,
                                      textColor: whiteColor,
                                    ),
                                  ))
                              .toList() ??
                          [],
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CustomText(
                        text: "Tier 3: ",
                        textSize: 11,
                        textColor: whiteColor,
                      ),
                      ...model.value.tier3?.cities
                              ?.map((e) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: pinkColor,
                                    ),
                                    child: CustomText(
                                      text: e,
                                      textSize: 9,
                                      textColor: whiteColor,
                                    ),
                                  ))
                              .toList() ??
                          [],
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget buildEventRateListTile() {
    return Obx(
      () => ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final model = controller.filteredClientRateList[index];
            return InkWell(
              onTap: () {
                Get.toNamed(Routes.adminEventRateListDetailScreen, arguments: {
                  "isMaster": model.isMaster,
                  "clientId": model.clientId,
                  "id": model.id,
                  "forClient": false,
                  "visibility": {
                    "showClientRate": true,
                    "showProfit": true,
                    "showPayrollCost": true,
                    "showTechRate": true,
                    "showAbvr": true,
                    "showIntegrationRate": true,
                    "showDescription": true,
                    "showOnlyAppliedRate": model.clientVisibility
                  },
                  // "visibility": {
                  //   "showAbvr": true,
                  //   "showOnlyAppliedRate": model.clientVisibility,
                  //   "showClientRate": true,
                  //   "showTechRate": true,
                  //   "showProfit": true,
                  //   "showPayrollCost": true
                  // },
                  "fileName":
                      model.name ?? model.client?.companyName ?? "Rate-List",
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: model.isActive == true
                      ? blackColor
                      : blackColor.withOpacity(0.6),
                  border: Border.all(color: pinkColor),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: model.name ??
                              (model.isMaster == true
                                  ? "Master Rate List"
                                  : ((model.client?.companyName?.isNotEmpty ??
                                          false)
                                      ? "${model.client?.companyName}'s rate list"
                                      : "${model.client?.firstName ?? ""} ${model.client?.lastName ?? ""}'s rate list"
                                          .trim())),
                          textSize: 12,
                          textColor: model.isActive == true
                              ? pinkColor
                              : pinkColor.withOpacity(0.7),
                          fontWeight: FontWeight.w500,
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () async {
                                final firstRateList = model;
                                final userModel =
                                    Get.find<Storage>().restoreUserData();

                                // Build the payload
                                final payload = {
                                  "data": {
                                    "_id": firstRateList.id,
                                    "tiers": firstRateList.tiers?.toJson(),
                                    "clientId": firstRateList.clientId,
                                    "isMaster": firstRateList.isMaster,
                                    "isActive": firstRateList.isActive,
                                    "comment": firstRateList.comment ?? "",
                                    "name": firstRateList.name,
                                    "clientVisibility":
                                        firstRateList.clientVisibility,
                                    "client": firstRateList.clientInfo != null
                                        ? {
                                            "_id": firstRateList.clientInfo!.id,
                                            "firstName": firstRateList
                                                .clientInfo?.firstName,
                                            "lastName": firstRateList
                                                .clientInfo?.lastName,
                                            "companyName": firstRateList
                                                .clientInfo?.companyName,
                                            "mobile": firstRateList
                                                .clientInfo?.mobile,
                                            "email":
                                                firstRateList.clientInfo?.email,
                                          }
                                        : null,
                                  }
                                };

                                // Convert payload to JSON string and then to base64
                                final jsonString = jsonEncode(payload);
                                final base64Data =
                                    base64Encode(utf8.encode(jsonString));

                                // Build URL
                                String baseUrl =
                                    AppFlavor.appFlavor == Flavor.prod
                                        ? "https://app.showphaze.com"
                                        : "https://dev-app.showphaze.com";

                                // Construct the hash URL with encoded data
                                final hashUrl =
                                    "$baseUrl/?email=true&redirect='/configuration/event-rates'&userId=${userModel.id}&data=$base64Data";

                                // Launch URL in browser
                                final uri = Uri.parse(hashUrl);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } else {
                                  CustomWidgets.errorSnackBar(
                                    content: "Could not open browser",
                                  );
                                }
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 3.h,
                              ),
                            ),
                            if (model.isMaster == false)
                              SizedBox(
                                width: 1.w,
                              ),
                            // if (model.isMaster == false)
                            InkWell(
                              onTapDown: (details) {
                                showMenu(
                                  context: context,
                                  position: RelativeRect.fromLTRB(
                                      details.globalPosition.dx,
                                      details.globalPosition.dy,
                                      details.globalPosition.dx,
                                      details.globalPosition.dy),
                                  items: [
                                    PopupMenuItem(
                                      onTap: () {
                                        CustomAlertDialog.showAlertDialog(
                                            onTap: () {
                                              Get.back();
                                              controller.disableRateList(
                                                  model.id ?? "");
                                            },
                                            title: "Warning",
                                            subTitle:
                                                "Are you sure, you wish to ${model.isActive ?? false ? "disable" : "enable"} this rate list?",
                                            btnText: model.isActive ?? false
                                                ? "Disable"
                                                : "Enable");
                                      },
                                      child: ListTile(
                                        horizontalTitleGap: 0,
                                        minTileHeight: 0,
                                        title: CustomText(
                                          text:
                                              "${model.isActive ?? false ? "Disable" : "Enable"} Rate List",
                                          textSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                              child: Icon(
                                Icons.more_vert_rounded,
                                color: model.isActive == true
                                    ? whiteColor
                                    : whiteColor.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    InkWell(
                      onTap: () {
                        showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                backgroundColor: blackColor,
                                contentPadding: EdgeInsets.zero,
                                // insetPadding: EdgeInsets.zero,
                                content: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        MarkdownBody(
                                          data: model.comment ?? "",
                                          softLineBreak: true,
                                          styleSheet: MarkdownStyleSheet(
                                            p: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            strong: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            em: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            code: TextStyle(
                                              color: pinkColor,
                                              fontSize: 10.sp,
                                              backgroundColor: blackColor,
                                            ),
                                            a: TextStyle(
                                              color: pinkColor,
                                              fontSize: 11.sp,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                            h1: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            h2: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            h3: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            h4: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            h5: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            h6: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            blockquote: TextStyle(
                                              color: whiteColor,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        CustomButton(
                                            onTap: () {
                                              Get.back();
                                            },
                                            color: pinkColor,
                                            title: "Close")
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            });
                      },
                      child: CustomText(
                        text: model.comment ?? "",
                        textSize: 11,
                        underline: true,
                        textColor: model.isActive == true
                            ? whiteColor
                            : whiteColor.withOpacity(0.6),
                        maxlines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    // if (model.isMaster == false)
                    Row(
                      children: [
                        CustomText(
                          text: "Client Visibility:",
                          textSize: 10,
                          textColor: model.isActive == true
                              ? whiteColor
                              : whiteColor.withOpacity(0.6),
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        CustomSwitch(
                            isActive: model.clientVisibility ?? false,
                            onChanged: (e) {
                              CustomAlertDialog.showAlertDialog(
                                  onTap: () {
                                    Get.back();
                                    controller
                                        .toggleClientVisibility(model.id ?? "");
                                  },
                                  title: "Warning",
                                  btnText: model.clientVisibility ?? false
                                      ? "Disable"
                                      : "Enable",
                                  subTitle:
                                      "Are you sure, you wish to ${model.clientVisibility ?? false ? "disable" : "enable"} client visibility for this rate list.");
                            }),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(
              height: 1.h,
            );
          },
          itemCount: controller.filteredClientRateList.length),
    );
  }
}
