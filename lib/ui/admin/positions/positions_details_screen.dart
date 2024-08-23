import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/ui/admin/positions/positions_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PositionsDetailsScreen extends StatefulWidget {
  const PositionsDetailsScreen({super.key});

  @override
  State<PositionsDetailsScreen> createState() => _PositionsDetailsScreenState();
}

class _PositionsDetailsScreenState extends State<PositionsDetailsScreen> {
  Position model = Position();
  final submittedPositionsController = Get.put(SubmitPositions());
  @override
  void initState() {
    model = Get.arguments;
    submittedPositionsController.hitGetPositionsById(id: model.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Position positions =
            submittedPositionsController.getAllPositionsModel.value;
        return Container(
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: positions.positionName ?? "",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 12.sp,
                              maxlines: 1,
                            ),
                            // Added on
                            CustomText(
                              text:
                                  "Added on: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                positions.createdAt ?? "",
                                "MM/dd/yyyy",
                              )}",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: 11,
                              maxlines: 1,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                showEditDialog(positions);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 4.25.h,
                              ),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            InkWell(
                              onTap: () {
                                submittedPositionsController
                                    .hitDeletePositionsInfoApi(
                                        id: positions.id);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 4.2.h,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Default Rate: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        "\$${positions.defaultRate?.toStringAsFixed(2)}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Contractor Rate: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        "\$${positions.contractorRate?.toStringAsFixed(2)}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        CustomText(
                          text: "Equipment Provided:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        ((positions.tag?.isEmpty ?? true) ||
                                (positions.tag?.first == ""))
                            ? CustomText(
                                text: "No Equipment Provided",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(roles: positions.equipmentRequired),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Short Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionBrief ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Tags: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        ((positions.tag?.isEmpty ?? true) ||
                                (positions.tag?.first == ""))
                            ? CustomText(
                                text: "No Tags",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(roles: positions.tag),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Contractor Count: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  CustomText(
                                    text:
                                        positions.contractorCount?.toString() ??
                                            "",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Active: ",
                                    textColor: pinkColor,
                                    textSize: 11,
                                  ),
                                  Transform.scale(
                                    scale: 0.70,
                                    child: Switch(
                                      value: positions.isActive ?? false,
                                      onChanged: (value) {
                                        submittedPositionsController
                                            .hitupdateIsActiveStatus(
                                                id: positions.id,
                                                isActive: (positions.isActive ??
                                                        false)
                                                    ? false
                                                    : true);
                                      },
                                      activeColor: pinkColor,
                                      activeTrackColor: whiteColor,
                                      inactiveThumbColor: Colors.grey,
                                      inactiveTrackColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "Description:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: positions.positionDescription ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitUpdateContractorsIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/${model.id}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(id: model.id);
    });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) {
      Get.back();
      submittedPositionsController.hitGetPositionsById(id: model.id);
    });
  }

  showEditDialog(Position positions) {
    TextEditingController positionNameController = TextEditingController();
    TextEditingController defaultRateController = TextEditingController();
    TextEditingController contractorsRateController = TextEditingController();
    TextEditingController equipmentController = TextEditingController();
    TextEditingController shortDescriptionController = TextEditingController();
    TextEditingController tagsController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    defaultRateController.text = positions.defaultRate.toString();
    contractorsRateController.text = positions.contractorRate.toString();
    positionNameController.text = positions.positionName ?? "";
    equipmentController.text = positions.equipmentRequired?.join(";") ?? "";
    shortDescriptionController.text = positions.positionBrief ?? "";
    tagsController.text = positions.tag?.join(";") ?? "";
    descriptionController.text = positions.positionDescription ?? "";

    validator() {
      // Position Name, Default Rate, Contractors Rate, Short Description
      if (positionNameController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter position name");
        return false;
      } else if (defaultRateController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter default rate");
        return false;
      } else if (contractorsRateController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter contractors rate");
        return false;
      } else if (shortDescriptionController.text.trim() == '') {
        CustomWidgets.errorSnackBar(content: "Please enter short description");
        return false;
      } // Default rate must be higher than or equal to contractor rate
      else if (double.parse(defaultRateController.text.trim()) <
          double.parse(contractorsRateController.text.trim())) {
        CustomWidgets.errorSnackBar(
            content:
                "Default rate must be higher than or equal to contractor rate");
        return false;
      } else {
        return true;
      }
    }

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.maxFinite,
          height: 75.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                text: "Add Position",
                textColor: whiteColor,
                textSize: 16,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: positionNameController,
                        hintText: "Enter Name",
                        heading: "Position Name",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: defaultRateController,
                        hintText: "\$0.00",
                        heading: "Default Rate (per hour)",
                        textInputType: TextInputType.number,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: contractorsRateController,
                        hintText: "\$0.00",
                        heading: "Contractors Rate (per hour)",
                        textInputType: TextInputType.number,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: equipmentController,
                        hintText: "Type Equipment with ; separated",
                        heading: "Equipment Provided",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: shortDescriptionController,
                        hintText: "Enter Short Description",
                        heading: "Short Description",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: tagsController,
                        hintText: "Type Tags with ; separated",
                        heading: "Tags",
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: descriptionController,
                        hintText: "Type Description",
                        heading: "Description",
                        isMultiline: true,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                onTap: () async {
                  if (validator()) {
                    Map map = {
                      "id": model.id,
                      "positionName": positionNameController.text.trim(),
                      "defaultRate": defaultRateController.text.trim(),
                      "contractorRate": contractorsRateController.text.trim(),
                      "equipmentRequired":
                          equipmentController.text.trim().split(";"),
                      "positionBrief": shortDescriptionController.text.trim(),
                      "tag": tagsController.text.trim().split(";"),
                      "positionDescription": descriptionController.text.trim(),
                    };
                    await submittedPositionsController.hitUpdatePositionApi(
                        model: map);
                    Get.back();
                  } else {
                    return;
                  }
                },
                color: pinkColor,
                title: "Update",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RolesChips extends StatelessWidget {
  final List<String>? roles;

  RolesChips({this.roles});

  @override
  Widget build(BuildContext context) {
    // Ensure roles is not null, and if it is, default to an empty list
    List<String> roleList = roles ?? [];

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: roleList
          .map((role) => Chip(
                label: Text(
                  role,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}
