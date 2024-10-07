import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/positions/positions_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PositionsScreen extends StatefulWidget {
  const PositionsScreen({super.key});

  @override
  State<PositionsScreen> createState() => _PositionsScreenState();
}

class _PositionsScreenState extends State<PositionsScreen> {
  final submittedPositionsController = Get.put(SubmitPositions());

  @override
  void initState() {
    submittedPositionsController.hitGetAllPositionsApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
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
                    CustomText(
                      text: "Positions",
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
                            onSumbit: (value) {
                              if ((value ?? "").isNotEmpty) {
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
                                    .value = true;
                                submittedPositionsController
                                    .hitGetAllPositionsApi(search: value ?? "");
                              } else {
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                submittedPositionsController
                                    .getAllPositionsListSearchEnable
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
                            showAddPositionDialog();
                          },
                          child: Container(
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
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    commonList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  showAddPositionDialog() {
    TextEditingController positionNameController = TextEditingController();
    TextEditingController defaultRateController = TextEditingController();
    TextEditingController contractorsRateController = TextEditingController();
    TextEditingController equipmentController = TextEditingController();
    TextEditingController shortDescriptionController = TextEditingController();
    TextEditingController tagsController = TextEditingController();
    TextEditingController descriptionController = TextEditingController();
    defaultRateController.text = "0.00";
    contractorsRateController.text = "0.00";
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
      }
      // Default rate must be higher than or equal to contractor rate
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
                      "positionName": positionNameController.text.trim(),
                      "defaultRate": defaultRateController.text.trim(),
                      "contractorRate": contractorsRateController.text.trim(),
                      "equipmentRequired":
                          equipmentController.text.trim().split(";"),
                      "positionBrief": shortDescriptionController.text.trim(),
                      "tag": tagsController.text.trim().split(";"),
                      "positionDescription": descriptionController.text.trim(),
                    };
                    await submittedPositionsController.hitAddPositionApi(
                        model: map);
                    Get.back();
                  } else {
                    return;
                  }
                },
                color: pinkColor,
                title: "Add Position",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Admin Common List
  commonList() {
    return Expanded(child: Obx(() {
      List<Position> getAllAdminUserData =
          submittedPositionsController.getAllPositionsListSearchEnable.value
              ? submittedPositionsController.getAllPositionsSearchList
              : submittedPositionsController.getAllPositionsList;
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await submittedPositionsController.hitGetAllPositionsApi();
        },
        child: ListView.builder(
            shrinkWrap: true,
            itemCount: getAllAdminUserData.length,
            itemBuilder: (context, index) {
              Position model = getAllAdminUserData[index];
              return InkWell(
                onTap: () {
                  Get.toNamed(Routes.adminPositionsDetailsScreen,
                      arguments: model);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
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
                            text: "${model.positionName}",
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                            maxlines: 1,
                          ),
                          // CustomText(
                          //   text: "Default Rate: \$${model.defaultRate}",
                          //   textAlign: TextAlign.center,
                          //   textColor: whiteColor,
                          //   fontWeight: FontWeight.w300,
                          //   textSize: 9,
                          //   maxlines: 1,
                          // )
                        ],
                      )),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Contractors: ${model.contractorCount}",
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                            maxlines: 1,
                          ),
                        ],
                      )),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Status row
                            Row(
                              children: [
                                CustomText(
                                  text: "Status:",
                                  textAlign: TextAlign.end,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                ),
                                SizedBox(width: 1.w),
                                // Spacer between label and value
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: whiteColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w300,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: model.isActive ?? false
                                              ? "Active"
                                              : "Inactive",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Added row
                            // Row(
                            //   children: [
                            //     CustomText(
                            //       text: "Added: ",
                            //       textAlign: TextAlign.end,
                            //       textColor: whiteColor,
                            //       fontWeight: FontWeight.w300,
                            //       textSize: 9,
                            //     ),
                            //     SizedBox(width: 1.w),
                            // Spacer between label and value
                            // Expanded(
                            //   child: RichText(
                            //     text: TextSpan(
                            //       style: const TextStyle(
                            //         color: whiteColor,
                            //         fontSize: 9,
                            //         fontWeight: FontWeight.w300,
                            //       ),
                            //       children: [
                            //         TextSpan(
                            //           text: CustomWidgets
                            //               .formattedStringDateTimeWithFormatIOS(
                            //             model.createdAt ?? "",
                            //             "MM/dd/yyyy",
                            //           ),
                            //           style: const TextStyle(
                            //             fontSize: 12,
                            //             fontWeight: FontWeight.bold,
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            // ],
                            // ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            }),
      );
    }));
  }
}
