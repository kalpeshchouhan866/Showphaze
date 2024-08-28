import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class ClientsDetailsScreen extends StatefulWidget {
  const ClientsDetailsScreen({super.key});

  @override
  State<ClientsDetailsScreen> createState() => _ClientsDetailsScreenState();
}

class _ClientsDetailsScreenState extends State<ClientsDetailsScreen> {
  final submittedUserAdminController = Get.put(SubmitUserAdmin());

  UserData model = UserData();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyController = TextEditingController();

  @override
  void initState() {
    model = Get.arguments;
    submittedUserAdminController.hitGetAdminUser(Id: model.sId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        UserData userData =
            submittedUserAdminController.getAllAdminUsersModel.value;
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
                          text: (userData.firstName == '')
                              ? (userData.companyName == '')
                                  ? "N/A"
                                  : "${userData.companyName}"
                              : "${userData.firstName} ${userData.lastName}",
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12.sp,
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              _showEditDialog(userData);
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
                              hitDeleteUserInfoApi();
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Email: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: userData.email ?? "N/A",
                                  textColor: whiteColor,
                                  textSize: 9,
                                  overflow: TextOverflow
                                      .visible, // Ensure text is visible
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Phone: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: CustomWidgets.formatMobileNumber(
                                      userData.mobile ?? ""),
                                  textColor: whiteColor,
                                  textSize: 9,
                                  overflow: TextOverflow
                                      .visible, // Ensure text is visible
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Date Added: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: CustomWidgets
                                      .formattedStringDateTimeWithFormatIOS(
                                    userData.createdAt ?? "",
                                    "MM/dd/yyyy",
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
                                CustomText(
                                  text: "Status: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: userData.isActive ?? false
                                      ? "Active"
                                      : "Inactive",
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                                Transform.scale(
                                  scale: 0.70,
                                  child: Switch(
                                    value: userData.isActive ?? false,
                                    onChanged: (value) {
                                      setState(() {
                                        var value = userData.isActive == false
                                            ? true
                                            : false;
                                        hitUpdateAdminUserIsActiveApi(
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
                          ),
                        ],
                      )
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
    firstNameController.text = model.firstName ?? "";
    lastNameController.text = model.lastName ?? "";
    emailController.text = model.email ?? "";
    phoneController.text = model.mobile ?? "";
    companyController.text = model.companyName ?? "";
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 55.h,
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
                    text: "Edit Client",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: firstNameController,
                  heading: "First Name",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: lastNameController,
                  heading: "Last Name",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: phoneController,
                  heading: "Phone Number",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                  maxLength: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                // CustomTextField(
                //   controller: emailController,
                //   heading: "Email",
                //   hintText: "abc@xyz.com",
                //   textInputType: TextInputType.emailAddress,
                //   textInputAction: TextInputAction.next,
                // ),
                // SizedBox(
                //   height: 1.h,
                // ),
                CustomTextField(
                  controller: companyController,
                  hintText: "Type here",
                  heading: "Company Name",
                ),
                SizedBox(
                  height: 2.h,
                ),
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
    );
  }

  hitUpdateUserInfoApi(UserData model) async {
    if (firstNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter full name");
      return;
    }
    if (lastNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return;
    }
    if (companyController.text.trim().isEmpty &&
        (firstNameController.text.trim().isEmpty ||
            lastNameController.text.trim().isEmpty)) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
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

    UserModel userModel = Get.find<Storage>().restoreUserData();

    var map = {
      "createdBy": userModel.id,
      "firstName": firstNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "mobile": phoneController.text.trim(),
      "email": emailController.text.trim(),
      "companyName": companyController.text.trim(),
    };
    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateClient}/${model.sId}", map)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          submittedUserAdminController.hitGetAdminUser(
              Id: model.sId.toString());
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitDeleteUserInfoApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.deleteAdminUser}/${model.sId}",
      {},
    ).then((value) {
      Get.back();
      Get.back(result: 'hit api');
    });
  }

  hitUpdateAdminUserIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateAdminIsActive}/${model.sId}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedUserAdminController.hitGetAdminUser(Id: model.sId.toString());
    });
  }
}
