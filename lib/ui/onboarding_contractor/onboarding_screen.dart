import 'dart:ffi';
import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../widgets/image_utility.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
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

  final listRolesController = TextEditingController();
  final whatPreferController = TextEditingController();
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();

  PageController pageController = PageController();

  List<Widget> widgetsList = [];

  OnboardingController onboardingController = Get.put(OnboardingController());

  UserModel userModel = UserModel();

  @override
  void initState() {
    super.initState();
    widgetsList = [
      pageOne(),
      pageTwo(),
      pageThree(),
      pageFourth(),
      pageFifth()
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: Container(
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage(
                "assets/images/ic_loginbg.png",
              ),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7),
                BlendMode.darken,
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Image(
                    image: const AssetImage(
                      "assets/images/ic_splash_logo.png",
                    ),
                    height: 15.h,
                  ),
                ),
                Obx(() {
                  String title = "";
                  String subTitle = "";

                  switch (onboardingController.pageIndex.value) {
                    case 0:
                      title = "Welcome Aboard to showphaze!";
                      subTitle =
                          "Our app is your all-in-one solution for scheduling and staying informed. Use it to share your experience, certifications, goals, former roles, references, and career highlights. Plus, showcase your gear knowledge to shine bright.";
                      break;
                    case 1:
                      title = "Contractor Profile";
                      subTitle =
                          "Let’s build your professional story together. Your expertise deserves recognition!\n\nHere, you have the opportunity to outline the roles you’re familiar with, certifications, references and gear knowledge,";
                      break;
                    case 2:
                      title = "Contractor Profile";
                      subTitle =
                          "Ready to showcase your experience and aspirations?\n\nFill out these sections for career highlights and your goals to craft a comprehensive profile. Your input here will help paint a vivid picture of your professional journey and ambitions.";
                      break;
                    case 3:
                      title = "Contractor Profile";
                      subTitle =
                          "Tell us about your depth of experience and range of capabilities.";
                      break;
                  }

                  return onboardingController.pageIndex.value == 4
                      ? Container()
                      : Column(
                          children: [
                            CustomText(
                              text: title.toUpperCase(),
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: CustomText(
                                text: subTitle,
                                fontWeight: FontWeight.w300,
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          ],
                        );
                }),
                Obx(() {
                  return onboardingController.pageIndex.value == 4
                      ? Container()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_one_selected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 1
                                      ? "assets/images/ic_two_selected.png"
                                      : "assets/images/ic_two_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(onboardingController
                                          .pageIndex.value >=
                                      2
                                  ? "assets/images/ic_three_selected.png"
                                  : "assets/images/ic_three_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 3
                                      ? "assets/images/ic_four_selected.png"
                                      : "assets/images/ic_four_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_five_unselected.png"),
                              height: 2.5.h,
                            ),
                          ],
                        );
                }),
                SizedBox(
                  height: 1.h,
                ),
                SizedBox(
                  height: 100.h,
                  child: PageView(
                      controller: pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        onboardingController.pageIndex.value = index;
                      },
                      children: widgetsList),
                ),
              ],
            ),
          )),
    );
  }

  pageOne() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              SizedBox(
                height: 1.h,
              ),
              CustomText(
                text: "Start shaping your professional profile!",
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
                      hintText: "First Name",
                    ),
                  ),
                  SizedBox(
                    width: 2.h,
                  ),
                  Expanded(
                    child: CustomTextField(
                      heading: "  ",
                      controller: lastNameController,
                      hintText: "Last Name",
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
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: addressController,
                heading: "Mailing Address",
                hintText: "Enter your address to receive mails",
              ),
              SizedBox(
                height: 1.h,
              ),
              Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: CustomDropdownButton(
                        items: const [
                          "City 1",
                          "City 2",
                          "City 3",
                          "City 4",
                        ],
                        onChanged: (value) {
                          onboardingController.city.value = value ?? "";
                        },
                        selectedValue: onboardingController.city.value,
                        heading: "City",
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: CustomDropdownButton(
                        items: const [
                          "State 1",
                          "State 2",
                          "State 3",
                          "State 4",
                        ],
                        onChanged: (value) {
                          onboardingController.state.value = value ?? "";
                        },
                        selectedValue: onboardingController.state.value,
                        heading: "State",
                      ),
                    ),
                  ],
                );
              }),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: postalCodeController,
                heading: "Zip",
                hintText: "Enter your zip code",
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: companyNameController,
                      heading: "Company Name",
                      hintText: "Enter your business name",
                    ),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: einNumberController,
                      heading: "EIN Number ",
                      hintText: "Enter your EIN",
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              Obx(() {
                return Row(
                  children: [
                    Expanded(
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
                            onboardingController.radioOption.value = 0;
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
                                                      .radioOption.value ==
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
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Own Company",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor:
                                    onboardingController.radioOption.value == 0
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
                            onboardingController.radioOption.value = 1;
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
                                                      .radioOption.value ==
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
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Work Individual",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor:
                                    onboardingController.radioOption.value == 1
                                        ? pinkColor
                                        : whiteColor,
                              )
                            ],
                          ),
                        ),
                      ],
                    )),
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
                                        border: Border.all(color: whiteColor),
                                        borderRadius:
                                            BorderRadius.circular(100)),
                                    padding: const EdgeInsets.all(1),
                                    child: Image(
                                      image: FileImage(
                                          onboardingController.imageFile.value),
                                    ),
                                  ))
                                : Center(
                                    child: Container(
                                      width: 7.5.h,
                                      height: 7.5.h,
                                      decoration: BoxDecoration(
                                          border: Border.all(color: whiteColor),
                                          borderRadius:
                                              BorderRadius.circular(100)),
                                      padding: const EdgeInsets.all(18),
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
                          Expanded(
                            child: Column(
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
                          )
                        ],
                      );
                    }))
                  ],
                );
              }),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    // pageController.jumpToPage(1);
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
        SizedBox(
          height: 1.h,
        ),
        InkWell(
          onTap: () {
            Get.back();
          },
          child: CustomText(
            text: "Back To Login",
            textSize: 12,
            underline: true,
            textColor: whiteColor,
          ),
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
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
        "city": onboardingController.city.value,
        "state": onboardingController.state.value,
        "zipCode": postalCodeController.text.trim(),
        "einNumber": einNumberController.text.trim(),
        "companyName": companyNameController.text.trim(),
        "file": Dio.MultipartFile.fromFileSync(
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
        "mobile": numberController.text.trim(),
        "city": onboardingController.city.value,
        "state": onboardingController.state.value,
        "zipCode": postalCodeController.text.trim(),
        "einNumber": einNumberController.text.trim(),
        "companyName": companyNameController.text.trim()
      });
    }

    CustomWidgets.showLoader();
    await DioClient()
        .putMultipart(ApiUrls.personalInfo, formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          userModel = response.data ?? UserModel();
          pageController.jumpToPage(1);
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
    if (lastNameController.text.trim().isEmpty) {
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
    if (onboardingController.city.value == 'Select City') {
      CustomWidgets.errorSnackBar(content: "Please select city");
      return false;
    }
    if (onboardingController.state.value == 'Select State') {
      CustomWidgets.errorSnackBar(content: "Please select state");
      return false;
    }
    if (postalCodeController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter zip code");
      return false;
    }
    if (companyNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
      return false;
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

  pageTwo() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              CustomTextField(
                controller: listRolesController,
                heading: "List roles worked.",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: whatPreferController,
                heading: "What are your preferred pieces of gear?",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: certificateController,
                heading:
                    "List your certifications, accreditations and/or references.",
                hintText: "Enter text here...",
                maxLines: 3,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                  onTap: () {
                    hitAddRoleInformationApi();
                  },
                  color: const Color(0xff6C61B0),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        InkWell(
          onTap: () {
            pageController.jumpToPage(1);
          },
          child: CustomText(
            text: "Go Back",
            textSize: 12,
            underline: true,
            textColor: whiteColor,
          ),
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  hitAddRoleInformationApi() async {
    if (!validateAddRoleInformation()) {
      return;
    }

    var formData = {
      "rolesWorked": listRolesController.text.trim(),
      "preferredPiecesOfGear": whatPreferController.text.trim(),
      "certificatesAccreditations": certificateController.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(ApiUrls.addRoleInformation + (userModel.id ?? ""), formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          pageController.jumpToPage(2);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validateAddRoleInformation() {
    if (listRolesController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter list role worked");
      return false;
    }
    if (whatPreferController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter what are your preferred pieces of gear?");
      return false;
    }
    if (certificateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content:
              "Please enter list your certifications, accreditations and/or references.");
      return false;
    }
    return true;
  }

  pageThree() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              CustomTextField(
                controller: tellUsCareerController,
                heading: "Tell us about your career highlights",
                hintText: "Enter text here...",
                maxLines: 5,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: professtionalGoalController,
                heading: "What are your professional goals",
                hintText: "Enter text here...",
                maxLines: 5,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    hitAddCareerGoalsApi();
                  },
                  color: const Color(0xff0087D1),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        InkWell(
          onTap: () {
            pageController.jumpToPage(2);
          },
          child: CustomText(
            text: "Go Back",
            textSize: 12,
            underline: true,
            textColor: whiteColor,
          ),
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  hitAddCareerGoalsApi() async {
    if (!validateAddCareerGoals()) {
      return;
    }

    var formData = {
      "careerHighlights": tellUsCareerController.text.trim(),
      "professionalGoals": professtionalGoalController.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(ApiUrls.addCareerGoals + (userModel.id ?? ""), formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          pageController.jumpToPage(3);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validateAddCareerGoals() {
    if (tellUsCareerController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter tell us about your career highlights");
      return false;
    }
    if (professtionalGoalController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter what are your professional goals");
      return false;
    }
    return true;
  }

  pageFourth() {
    return Obx(() {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Roles",
                        textColor: const Color(0xff00EEC5),
                        textSize: 12,
                      ),
                    ),
                    CustomText(
                      text: "Years of experience",
                      textColor: const Color(0xff00EEC5),
                      textSize: 12,
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                ListView.builder(
                    shrinkWrap: true,
                    itemCount: onboardingController.positionsList.length,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      Positions model =
                          onboardingController.positionsList[index];

                      return Container(
                        margin: EdgeInsets.only(bottom: 1.h),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 10),
                        decoration: BoxDecoration(
                            border: Border.all(color: whiteColor, width: 1),
                            borderRadius: BorderRadius.circular(5)),
                        child: Row(
                          children: [
                            Expanded(
                                child: CustomText(
                              text: model.positionName ?? "",
                              textColor: whiteColor,
                              textSize: 10,
                            )),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 5),
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: whiteColor, width: 1),
                                  borderRadius: BorderRadius.circular(5)),
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      int experience = (model.experience ?? 0);
                                      if (experience != 0) {
                                        experience--;
                                        model.experience = experience;
                                      }
                                      onboardingController.positionsList
                                          .refresh();
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_minus.png"),
                                      height: 2.5.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10.w,
                                    child: Center(
                                      child: CustomText(
                                        text:
                                            (model.experience ?? 0).toString(),
                                        textColor: whiteColor,
                                        textSize: 11,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      int experience = (model.experience ?? 0);
                                      experience++;
                                      model.experience = experience;
                                      onboardingController.positionsList
                                          .refresh();
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_plus.png"),
                                      height: 2.5.h,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    }),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: CustomButton(
                onTap: () {
                  hitAdRoleExperienceApi();
                },
                color: const Color(0xff0087D1),
                title: "Save and Continue"),
          ),
          SizedBox(
            height: 1.h,
          ),
          InkWell(
            onTap: () {
              pageController.jumpToPage(3);
            },
            child: CustomText(
              text: "Go Back",
              textSize: 12,
              underline: true,
              textColor: whiteColor,
            ),
          ),
          SizedBox(
            height: 2.h,
          ),
        ],
      );
    });
  }

  hitAdRoleExperienceApi() async {
    if (!validateAddCareerGoals()) {
      return;
    }

    List<Map<String, String>> experienceArrayObject = [];

    onboardingController.positionsList.forEach((element) {
      experienceArrayObject.add({
        "role": element.positionName ?? "",
        "experience": element.experience.toString()
      });
    });

    var formData = {"roleExperience": experienceArrayObject};

    CustomWidgets.showLoader();
    await DioClient()
        .put(ApiUrls.addRoleExperience + (userModel.id ?? ""), formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          pageController.jumpToPage(4);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  pageFifth() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: (userModel.profileImageUrl ?? "").isNotEmpty
              ? Image(
                  height: 12.h,
                  width: 12.h,
                  image: NetworkImage(userModel.profileImageUrl ?? ""))
              : Container(
                  height: 12.h,
                  width: 12.h,
                  decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(100)),
                ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: "Hi, ",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            ),
            CustomText(
              text: userModel.name ?? "",
              textColor: const Color(0xff00BFCD),
              fontWeight: FontWeight.w500,
              textSize: 20,
            )
          ],
        ),
        Container(
          width: double.infinity,
          height: 50.h,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText(
                text: "Thanks for applying!".toUpperCase(),
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 18,
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text: "You’ve successfully created your profile.",
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text:
                    "Our team will evaluate this application based on  quality standards. An onboarding information email will be sent to ${userModel.email ?? ""} after evaluation.",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w300,
                textSize: 13,
              )
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: CustomButton(
              onTap: () {
                Get.back();
              },
              color: const Color(0xff0087D1),
              title: "Log out".toUpperCase()),
        ),
        SizedBox(
          height: 1.h,
        ),
      ],
    );
  }
}
