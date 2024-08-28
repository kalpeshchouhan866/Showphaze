import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../storage/get_storage.dart';
import '../../widgets/colors.dart';
import '../../widgets/common_toolbar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/image_utility.dart';
import '../../widgets/phone_formatter.dart';
import '../onboarding_contractor/controller/onboarding_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final einNumberController = TextEditingController();

  OnboardingController onboardingController = Get.put(OnboardingController());

  UserModel userModel = UserModel();
  bool isFromAdminProfile = false;

  @override
  void initState() {
    super.initState();
    setUiData();
  }

  String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10) {
      return '(${phoneNumber.substring(0, 3)}) ${phoneNumber.substring(3, 6)}-${phoneNumber.substring(6)}';
    } else {
      return phoneNumber;
    }
  }

  setUiData() {
    userModel = Get.find<Storage>().restoreUserData();

    nameController.text = isFromAdminProfile
        ? (userModel.name ?? '')
        : (userModel.firstName ?? "");
    lastNameController.text = (userModel.lastName ?? "");
    emailController.text = userModel.email ?? "";
    numberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(userModel.mobile ?? "");
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    einNumberController.text = (userModel.einNumber ?? 0).toString();
    onboardingController.imageUrl.value = userModel.profileImageUrl ?? "";

    if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
      onboardingController.isVendor.value = true;
    } else if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
      onboardingController.isVendor.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    isFromAdminProfile = Get.arguments?["isFromAdminProfile"] ?? false;
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 1.5.h,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomText(
                          text: "Edit shaping your professional profile!",
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: nameController,
                                heading: "Name",
                                hintText: isFromAdminProfile
                                    ? "Enter your name"
                                    : "First Name",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            isFromAdminProfile
                                ? Container()
                                : SizedBox(
                                    width: 2.h,
                                  ),
                            isFromAdminProfile
                                ? Container()
                                : Expanded(
                                    child: CustomTextField(
                                      heading: "  ",
                                      controller: lastNameController,
                                      hintText: "Last Name",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: emailController,
                                heading: "Email",
                                hintText: "Enter your email",
                                textInputType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                maxLines: 1,
                                enabled: false,
                                isDisableText: true,
                              ),
                            ),
                            SizedBox(
                              width: 2.h,
                            ),
                            Expanded(
                              child: CustomTextField(
                                controller: numberController,
                                heading: "Phone",
                                hintText: "Enter phone number",
                                textInputType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                maxLength: 12,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  PhoneNumberFormatter(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        isFromAdminProfile
                            ? Container()
                            : Column(
                                children: [
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  CustomTextField(
                                    controller: addressController,
                                    heading: "Mailing Address",
                                    hintText:
                                        "Enter your address to receive mails",
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CustomTextField(
                                          controller: cityController,
                                          heading: "City",
                                          hintText: "Enter your city",
                                          textInputType: TextInputType.text,
                                          textInputAction: TextInputAction.next,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 1.5.h,
                                      ),
                                      Expanded(
                                          child: CustomTextField(
                                        controller: stateController,
                                        heading: "State",
                                        hintText: "Enter your state",
                                        textInputType: TextInputType.text,
                                        textInputAction: TextInputAction.next,
                                      )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  CustomTextField(
                                    controller: postalCodeController,
                                    heading: "Zip",
                                    hintText: "Enter your zip code",
                                    textInputType: TextInputType.number,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  Row(
                                    children: [
                                      Obx(() => InkWell(
                                            onTap: () {
                                              onboardingController
                                                      .isVendor.value =
                                                  !onboardingController
                                                      .isVendor.value;
                                            },
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                onboardingController
                                                        .isVendor.value
                                                    ? Image(
                                                        image: const AssetImage(
                                                            "assets/images/ic_pink_check_box.png"),
                                                        height: 2.5.h,
                                                      )
                                                    : Container(
                                                        height: 2.5.h,
                                                        width: 2.5.h,
                                                        decoration:
                                                            BoxDecoration(
                                                          border: Border.all(
                                                              color: pinkColor),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(4),
                                                        ),
                                                      ),
                                                SizedBox(width: 2.w),
                                                CustomText(
                                                  text:
                                                      "Are You a Vendor Contractor?",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                  fontWeight: FontWeight.w300,
                                                ),
                                              ],
                                            ),
                                          )),
                                    ],
                                  ),
                                ],
                              ),
                        SizedBox(height: 1.h),
                        isFromAdminProfile
                            ? Container()
                            : Obx(() {
                                return !onboardingController.isVendor.value
                                    ? Container()
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextField(
                                              controller: companyNameController,
                                              heading: "Company Name",
                                              hintText:
                                                  "Enter your business name",
                                              textInputType: TextInputType.text,
                                              textInputAction:
                                                  TextInputAction.next,
                                              showOptional: onboardingController
                                                      .radioOption.value ==
                                                  1,
                                            ),
                                          ),
                                          SizedBox(width: 1.5.h),
                                          Expanded(
                                            child: CustomTextField(
                                              controller: einNumberController,
                                              heading: "EIN Number",
                                              hintText: "Enter your EIN",
                                              textInputType:
                                                  TextInputType.number,
                                              textInputAction:
                                                  TextInputAction.done,
                                            ),
                                          ),
                                        ],
                                      );
                              }),
                        SizedBox(
                          height: 1.h,
                        ),
                        /*  Obx(() {
                          return */
                        Row(
                          children: [
                            /*   Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "Select Option",
                                    textSize: 12,
                                    fontWeight: FontWeight.w300,
                                    textColor: whiteColor,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      onboardingController.radioOption.value =
                                          0;
                                    },
                                    child: Row(
                                      children: [
                                        Container(
                                            height: 2.2.h,
                                            width: 2.2.h,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: onboardingController
                                                                .radioOption
                                                                .value ==
                                                            0
                                                        ? pinkColor
                                                        : whiteColor,
                                                    width: 1.5)),
                                            padding: const EdgeInsets.all(3),
                                            child: Container(
                                              height: 2.h,
                                              width: 2.h,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: onboardingController
                                                              .radioOption
                                                              .value ==
                                                          0
                                                      ? pinkColor
                                                      : Colors.transparent),
                                            )),
                                        CustomText(
                                          text: "  Own Company",
                                          textSize: 12,
                                          fontWeight: FontWeight.w300,
                                          textColor: onboardingController
                                                      .radioOption.value ==
                                                  0
                                              ? pinkColor
                                              : whiteColor,
                                        )
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      onboardingController.radioOption.value =
                                          1;
                                    },
                                    child: Row(
                                      children: [
                                        Container(
                                            height: 2.2.h,
                                            width: 2.2.h,
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: onboardingController
                                                                .radioOption
                                                                .value ==
                                                            1
                                                        ? pinkColor
                                                        : whiteColor,
                                                    width: 1.5)),
                                            padding: const EdgeInsets.all(3),
                                            child: Container(
                                              height: 2.h,
                                              width: 2.h,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: onboardingController
                                                              .radioOption
                                                              .value ==
                                                          1
                                                      ? pinkColor
                                                      : Colors.transparent),
                                            )),
                                        CustomText(
                                          text: "  Work Individual",
                                          textSize: 12,
                                          fontWeight: FontWeight.w300,
                                          textColor: onboardingController
                                                      .radioOption.value ==
                                                  1
                                              ? pinkColor
                                              : whiteColor,
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              )),*/
                            Expanded(child: Obx(() {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(100),
                                    child: onboardingController
                                            .imageFile.value.path.isNotEmpty
                                        ? Center(
                                            child: Container(
                                            width: 7.5.h,
                                            height: 7.5.h,
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: whiteColor),
                                                borderRadius:
                                                    BorderRadius.circular(100)),
                                            padding: const EdgeInsets.all(1),
                                            child: Image(
                                              image: FileImage(
                                                  onboardingController
                                                      .imageFile.value),
                                            ),
                                          ))
                                        : onboardingController
                                                .imageUrl.value.isNotEmpty
                                            ? CustomWidgets
                                                .cachedNetworkImageCustom(
                                                imageUrl: onboardingController
                                                    .imageUrl.value,
                                                width: 7.5.h,
                                                height: 7.5.h,
                                              )
                                            : Center(
                                                child: Container(
                                                  width: 7.5.h,
                                                  height: 7.5.h,
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: whiteColor),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              100)),
                                                  padding:
                                                      const EdgeInsets.all(18),
                                                  child: const Image(
                                                    fit: BoxFit.cover,
                                                    image: AssetImage(
                                                        "assets/images/ic_placeholder.png"),
                                                  ),
                                                ),
                                              ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  /*  Expanded(
                                      child:*/
                                  Column(
                                    children: [
                                      CustomText(
                                        text: "Upload Photo",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: whiteColor,
                                      ),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      SizedBox(
                                          width: 25.w,
                                          height: 4.h,
                                          child: CustomButton(
                                            onTap: () {
                                              _showImagePicker();
                                            },
                                            color: pinkColor,
                                            title: "UPLOAD",
                                            textSize: 9,
                                          ))
                                    ],
                                  ),
                                  /* )*/
                                ],
                              );
                            }))
                          ],
                        ),
                        /*     }),*/
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomButton(
                            onTap: () {
                              if (!validate()) {
                                return;
                              }
                              hitPersonalInfoApi();
                            },
                            color: pinkColor,
                            title: "Save and Continue")
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  hitPersonalInfoApi() async {
    if (!validate()) {
      return;
    }

    Dio.FormData formData;
    if (onboardingController.imageFile.value.path.isNotEmpty) {
      formData = Dio.FormData.fromMap({
        "firstName": nameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "mailingAddress": addressController.text.trim(),
        "mobile": numberController.text.trim(),
        "city": cityController.text.trim(),
        "state": stateController.text.trim(),
        "zipCode": postalCodeController.text.trim(),
        "einNumber": einNumberController.text.trim(),
        "companyName": companyNameController.text.trim(),
        "ownCompany": onboardingController.radioOption.value == 0,
        "workIndividual": onboardingController.radioOption.value == 1,
        "files": Dio.MultipartFile.fromFileSync(
            onboardingController.imageFile.value.path,
            filename:
                onboardingController.imageFile.value.path.split('/').last),
      });
    } else {
      formData = Dio.FormData.fromMap({
        "firstName": nameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "mailingAddress": addressController.text.trim(),
        "mobile": numberController.text.trim().replaceAll("-", ""),
        "city": cityController.text.trim(),
        "state": stateController.text.trim(),
        "zipCode": postalCodeController.text.trim(),
        "einNumber": einNumberController.text.trim(),
        "companyName": companyNameController.text.trim(),
        "ownCompany": onboardingController.isVendor.value,
        "workIndividual": !onboardingController.isVendor.value,
      });
    }
    if (isFromAdminProfile) {
      formData.fields.add(MapEntry("name", nameController.text.trim()));
    }

    CustomWidgets.showLoader();
    await DioClient()
        .putMultipart("${ApiUrls.personalInfo}/${userModel.id ?? ""}", formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          userModel = response.data ?? UserModel();
          onboardingController.userModel.value = userModel;
          Get.find<Storage>().storeUserData(userModel);
          Get.back();
          CustomWidgets.successSnackBar(
              content: "Profile updated successfully!");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validate() {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return false;
    }
    if (lastNameController.text.trim().isEmpty && !isFromAdminProfile) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return false;
    }
    if (emailController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return false;
    }
    if (!CustomWidgets.validateEmail(emailController.text.trim())) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return false;
    }
    if (numberController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return false;
    }
    if (isFromAdminProfile) {
      return true;
    }
    if (numberController.text.length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return false;
    }
    if (addressController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter mailing address");
      return false;
    }
    if (cityController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter city");
      return false;
    }
    if (stateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter state");
      return false;
    }
    if (postalCodeController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter zip code");
      return false;
    }
    if (onboardingController.radioOption.value == 0) {
      if (companyNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter company name");
        return false;
      }
    }
    if (einNumberController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter ein number");
      return false;
    }
    return true;
  }

  void _showImagePicker() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        content: Container(
          margin: const EdgeInsets.symmetric(vertical: 20),
          width: Get.width / 1.3,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          height: 220,
          decoration: BoxDecoration(
              color: whiteColor, borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Center(
                child: Text(
                  'Select File',
                  style: TextStyle(
                    color: blackColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(
                height: 40,
              ),
              InkWell(
                onTap: () async {
                  Get.back();
                  ImagePickerUtility.pickImageFromCamera().then((value) {
                    String imagePath = value.path;
                    onboardingController.imageFile.value = File(imagePath);
                  });
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.camera_alt,
                      color: blackColor,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      'Open camera',
                      style: TextStyle(
                        fontSize: 14,
                        color: blackColor,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 15),
                  width: 200,
                  color: Colors.grey.withOpacity(.40),
                ),
              ),
              InkWell(
                onTap: () async {
                  Get.back();
                  ImagePickerUtility.pickImageFromGallery().then((value) {
                    String imagePath = value.path;
                    onboardingController.imageFile.value = File(imagePath);
                  });
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.photo,
                      color: blackColor,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      'Choose from gallery',
                      style: TextStyle(
                        fontSize: 14,
                        color: blackColor,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 15),
                  width: 200,
                  color: Colors.grey.withOpacity(.40),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
