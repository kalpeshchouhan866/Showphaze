import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/positions/positions_details_screen.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class CoordinatorsDetailsScreen extends StatefulWidget {
  const CoordinatorsDetailsScreen({super.key});

  @override
  State<CoordinatorsDetailsScreen> createState() => _CoordinatorsScreenState();
}

class _CoordinatorsScreenState extends State<CoordinatorsDetailsScreen> {
  final submittedUserAdminController = Get.put(SubmitUserAdmin());
  UserData model = UserData();
  UserModel? userModel;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  bool? canPositionEdit;

  @override
  void initState() {
    model = Get.arguments;
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    submittedUserAdminController.hitGetCoordinatorsUser(Id: model.sId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        UserData coordinatorsData =
            submittedUserAdminController.getAllCoordinatorsModel.value;
        return CustomBackgroundContainer(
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
                      Expanded(
                        child: CustomText(
                          text: coordinatorsData.fullName ?? "N/A",
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: isTab() ? 5.sp : 12.sp,
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      if (userModel!.userRole != "coordinator")
                        if (userModel!.userRole != "admin")
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  _showEditDialog(coordinatorsData);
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
                                  CustomAlertDialog.showAlertDialog(
                                      onTap: () {
                                        Get.back();
                                        hitDeleteUserInfoApi();
                                      },
                                      title: "Delete Coordinator",
                                      subTitle:
                                          "Are you sure you want to delete this coordinator?");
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
                      Wrap(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CustomText(
                                      text: "Email: ",
                                      textColor: pinkColor,
                                      textSize: 9,
                                    ),
                                    CustomText(
                                      text: coordinatorsData.email ?? "N/A",
                                      textColor: whiteColor,
                                      textSize: 9,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CustomText(
                                      text: "Phone: ",
                                      textColor: pinkColor,
                                      textSize: 9,
                                    ),
                                    CustomText(
                                      text: CustomWidgets.formatMobileNumber(
                                          coordinatorsData.mobile ?? ""),
                                      textColor: whiteColor,
                                      textSize: 9,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(
                        color: pinkColor,
                        height: 20,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Date Added: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: CustomWidgets
                                      .formattedStringDateTimeWithFormatIOS(
                                    coordinatorsData.createdAt ?? "",
                                    "E MM/dd/yyyy",
                                  ),
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Status: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: coordinatorsData.isActive ?? false
                                      ? "Active"
                                      : "Inactive",
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                                if (userModel!.userRole != "coordinator")
                                  if (userModel!.userRole != "admin")
                                    Transform.scale(
                                      scale: 0.70,
                                      child: Switch(
                                        value:
                                            coordinatorsData.isActive ?? false,
                                        onChanged: (value) {
                                          setState(() {
                                            var value =
                                                coordinatorsData.isActive ==
                                                        false
                                                    ? true
                                                    : false;
                                            hitUpdateCoordinatorIsActiveApi(
                                                value: value);
                                          });
                                        },
                                        activeColor: pinkColor,
                                        activeTrackColor: whiteColor,
                                        inactiveThumbColor: Colors.grey,
                                        inactiveTrackColor: Colors.white,
                                      ),
                                    ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const Divider(
                        color: pinkColor,
                        height: 20,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Event: ",
                            textColor: pinkColor,
                            textSize: 9,
                          ),
                          (coordinatorsData.eventNames?.isEmpty ?? true)
                              ? const CustomText(
                                  text: "N/A",
                                  textColor: whiteColor,
                                  textSize: 9,
                                )
                              : RolesChips(
                                  roles: coordinatorsData.eventNames ?? [],
                                ),
                          // SizedBox(width: 3.w),
                          // Image(
                          //   image: const AssetImage(
                          //       "assets/images/ic_green_eye.png"),
                          //   height: 2.5.h,
                          // )
                        ],
                      ),
                      Row(
                        children: [
                          Transform.scale(
                            scale: 0.70,
                            child: Switch(
                              value: coordinatorsData.canPositionEdit ?? false,
                              onChanged: (value) {
                                // setState(() {
                                //   var value =
                                //       userData.isActive == false ? true : false;
                                //   hitUpdateAdminUserIsActiveApi(value: value);
                                // });
                              },
                              activeColor: pinkColor,
                              activeTrackColor: whiteColor,
                              inactiveThumbColor: Colors.grey,
                              inactiveTrackColor: Colors.white,
                            ),
                          ),
                          SizedBox(
                            width: 1.w,
                          ),
                          const CustomText(
                            text: "Ability to manage Positions Data",
                            textColor: whiteColor,
                            textSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _showEditDialog(UserData model) {
    nameController.text = model.fullName ?? "";
    emailController.text = model.email ?? "";
    phoneController.text = model.mobile ?? "";
    canPositionEdit = model.canPositionEdit ?? false;

    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Container(
            width: double.infinity,
            // height: 35.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CustomText(
                      text: "Edit ${model.fullName}",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: nameController,
                    hintText: "Type here",
                    heading: "Full Name",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: phoneController,
                    heading: "Phone Number",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                    textInputType: TextInputType.phone,
                    maxLength: 12,
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.70,
                        child: Switch(
                          value: canPositionEdit ?? false,
                          onChanged: (value) {
                            setState(() {
                              canPositionEdit = value;
                            });
                            // setState(() {
                            //   var value =
                            //       userData.isActive == false ? true : false;
                            //   hitUpdateAdminUserIsActiveApi(value: value);
                            // });
                          },
                          activeColor: pinkColor,
                          activeTrackColor: whiteColor,
                          inactiveThumbColor: Colors.grey,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 1.w,
                      ),
                      const CustomText(
                        text: "Ability to manage Positions Data",
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                    ],
                  ),
                  // CustomTextField(
                  //   controller: emailController,
                  //   heading: "Email",
                  //   hintText: "abc@xyz.com",
                  //   textInputType: TextInputType.emailAddress,
                  //   textInputAction: TextInputAction.next,
                  // ),
                  // SizedBox(
                  //   height: 2.h,
                  // ),
                  SizedBox(
                    height: 5.h,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              hitUpdateUserInfoApi(model);
                            },
                            color: pinkColor,
                            title: 'Edit',
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: 'Cancel',
                        ))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  hitUpdateUserInfoApi(UserData model) async {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter full name");
      return;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }
    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    var map = {
      "createdBy": userModel.id,
      "fullName": nameController.text.trim(),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "canPositionEdit": canPositionEdit,
    };
    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateCoordinator}/${model.sId}", map)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          submittedUserAdminController.hitGetCoordinatorsUser(Id: model.sId);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitDeleteUserInfoApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.deleteCoordinator}/${model.sId}",
      {},
    ).then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );
        if (response.success ?? false) {
          Get.back();

          CustomWidgets.successSnackBar(content: response.message.toString());
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            submittedUserAdminController.hitGetAllCoordinatorsApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: value!.statusMessage!);
      }
    });
  }

  hitUpdateCoordinatorIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateCoordinatorIsActive}/${model.sId}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedUserAdminController.hitGetCoordinatorsUser(Id: model.sId);
    });
  }
}
