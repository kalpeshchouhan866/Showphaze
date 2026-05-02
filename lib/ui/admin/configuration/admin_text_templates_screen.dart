import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_text_templates_model.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_configuration_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class AdminTextTemplatesScreen extends StatefulWidget {
  const AdminTextTemplatesScreen({super.key});

  @override
  State<AdminTextTemplatesScreen> createState() =>
      _AdminTextTemplatesScreenState();
}

class _AdminTextTemplatesScreenState extends State<AdminTextTemplatesScreen> {
  final configurationController = Get.put(AdminConfigurationController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      configurationController.hitGetAllMessageTemplateApi();
    });
    super.initState();
  }

  final TextEditingController addMessageTemplateController =
      TextEditingController();
  TextEditingController searchController = TextEditingController();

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Text Templates",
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
                                configurationController
                                    .getAllMessageTemplateSearchEnable
                                    .value = true;

                                configurationController.page.value = 1;
                                configurationController
                                    .hitGetAllMessageTemplateApi(
                                  search: value ?? "",
                                );
                              } else {
                                configurationController
                                    .getAllMessageTemplateSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                configurationController
                                    .getAllMessageTemplateSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        InkWell(
                          onTap: () {
                            addMessageTemplateController.text = "";
                            _showTextMessageAddAndEditTemplate(
                                isFromEdit: false);
                          },
                          child: Container(
                            height: 48, // Fixed height in logical pixels
                            width: 48,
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
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    messageTemplateTile()
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget messageTemplateTile() {
    return Expanded(
      child: Obx(() {
        List<AdminTextTemplatesModel> getAllMessageTemplateData =
            configurationController.getAllMessageTemplateSearchEnable.value
                ? configurationController.getAllMessageTemplatesSearchList
                : configurationController.getAllMessageTemplatesList;

        return RefreshIndicator(
          backgroundColor: pinkColor,
          color: whiteColor,
          onRefresh: () async {
            configurationController.page.value = 1;
            configurationController.hitGetAllMessageTemplateApi();
          },
          child: ListView.builder(
              controller: configurationController.contractorsScroll,
              shrinkWrap: true,
              itemCount: getAllMessageTemplateData.length,
              itemBuilder: (BuildContext context, int index) {
                if (index == getAllMessageTemplateData.length) {
                  // Show loading indicator at the end of the list
                  return configurationController.isLoadingMore.value
                      ? const Center(child: CircularProgressIndicator())
                      : const SizedBox.shrink();
                }
                final messages = getAllMessageTemplateData[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: ListTile(
                      minTileHeight: isTab() ? 5.5.h : 0,
                      title: CustomText(
                        text: messages.message ?? "",
                        textColor: whiteColor,
                        textSize: 11,
                      ),
                      trailing: ThreeDotsButton(onTapDown: (tapDownDetails) {
                        showThreeOptionsDialog(
                            tapDownDetails.globalPosition, messages);
                      })),
                );
              }),
        );
      }),
    );
  }

  showThreeOptionsDialog(dynamic offset, AdminTextTemplatesModel model) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              addMessageTemplateController.text = model.message ?? "";
              _showTextMessageAddAndEditTemplate(
                  isFromEdit: true, messageId: model.id);
            },
            child: Row(
              children: [
                Icon(
                  Icons.edit,
                  color: pinkColor,
                  size: isTab() ? 30 : 24,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Edit",
                  textColor: pinkColor,
                  textSize: isTab() ? 4.sp : 8.sp,
                ),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () async {
              CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    Get.back();
                    configurationController.hitDeleteMessageTemplateApi(
                        messageId: model.id ?? "");
                  },
                  title: "Delete Message",
                  subTitle: "Are you sure you want to delete this message?");
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.delete,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                    text: "Delete",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp),
              ],
            ),
          ),
        ]);
  }

  void _showTextMessageAddAndEditTemplate(
      {required bool isFromEdit, String? messageId}) {
    showDialog(
        context: Get.context!,
        builder: (_) => AlertDialog(
              contentPadding: EdgeInsets.zero,
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.black,
              content: Wrap(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: pinkColor, width: 1)),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        const CustomText(
                          text: "Custom Message",
                          textSize: 14,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(
                          height: 3.h,
                        ),
                        CustomTextField(
                          controller: addMessageTemplateController,
                          maxLines: 4,
                          hintText: "Write here...",
                        ),
                        SizedBox(
                          height: 3.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                                child: CustomStrokeBtn(
                                    onTap: () {
                                      Get.back();
                                    },
                                    title: "Back")),
                            SizedBox(
                              width: 4.w,
                            ),
                            Expanded(
                                child: CustomButton(
                                    color: pinkColor,
                                    onTap: () {
                                      Get.back();
                                      if (addMessageTemplateController
                                          .text.isNotEmpty) {
                                        configurationController
                                            .hitAddAndUpdateMessageApi(
                                                isFromEdit: isFromEdit,
                                                textMessage:
                                                    addMessageTemplateController
                                                        .text,
                                                messageId: messageId);
                                        if (!isFromEdit) {
                                          addMessageTemplateController.clear();
                                        }
                                      }
                                    },
                                    title: "Save")),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ));
  }
}
