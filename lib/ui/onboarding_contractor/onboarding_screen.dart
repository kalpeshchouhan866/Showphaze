import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart' as Dio;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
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
import '../../network/notifications_services.dart';
import '../../routes/constants_keys.dart';
import '../../widgets/image_utility.dart';
import '../../widgets/phone_formatter.dart';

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

  OnboardingController onboardingController = Get.put(OnboardingController());

  UserModel userModel = UserModel();

  ScrollController controller = ScrollController();

  int jumpToPage = 0;

  bool isFromLogin = false;

  @override
  void initState() {
    super.initState();
    onboardingController.hitGetPositionsApi();
    onboardingController.imageFile.value = File("");
    onboardingController.isDisableEmail.value = false;

    isFromLogin = Get.arguments["isFromLogin"] ?? false;
    jumpToPage = Get.arguments["page"] ?? 0;

    if (isFromLogin) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        onboardingController.pageController.value.jumpToPage(jumpToPage);
        onboardingController.pageIndex.value = jumpToPage;

        setUiData();
      });
    } else {
      onboardingController.pageIndex.value = 0;
    }
  }

  setUiData() {
    userModel = Get.find<Storage>().restoreUserData();

    nameController.text = (userModel.name ?? "").split(" ")[0];
    lastNameController.text = (userModel.name ?? "").split(" ")[1];
    emailController.text = userModel.email ?? "";
    numberController.text = userModel.mobile ?? "";
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    einNumberController.text = (userModel.einNumber ?? 0).toString();

    if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }

    listRolesController.text = userModel.rolesWorked ?? "";
    whatPreferController.text = userModel.preferredPiecesOfGear ?? "";
    certificateController.text = userModel.certificatesAccreditations ?? "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";
    (userModel.roleExperience ?? []).forEach((element2) {
      onboardingController.positionsList.forEach((element) {
        if (element.positionName == element2.role) {
          element.experience = element2.experience;
          onboardingController.positionsList.refresh();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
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
          child: SafeArea(
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: SingleChildScrollView(
                controller: controller,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (jumpToPage == 8 && isFromLogin == false)
                      Column(
                        children: [
                          CommonToolBar(),
                          SizedBox(
                            height: 1.h,
                          ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Image(
                          image: const AssetImage(
                            "assets/images/ic_splash_logo.png",
                          ),
                          height: 15.h,
                        ),
                      ),
                    jumpToPage == 8
                        ? CustomText(
                            text: "Add new Contractor".toUpperCase(),
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          )
                        : Obx(() {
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
                    jumpToPage == 8
                        ? SizedBox(
                            height: 2.h,
                          )
                        : const SizedBox.shrink(),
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
                                  image: AssetImage(onboardingController
                                              .pageIndex.value >=
                                          1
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
                                  image: AssetImage(onboardingController
                                              .pageIndex.value >=
                                          3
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
                                // Reset Button
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTap: () {
                                    // clear data
                                    clearAllFields();
                                    onboardingController.pageController.value
                                        .jumpToPage(0);
                                  },
                                  child: CustomText(
                                    text: "Reset",
                                    textSize: 12,
                                    textColor: whiteColor,
                                    underline: true,
                                  ),
                                ),
                              ],
                            );
                    }),
                    SizedBox(
                      height: 1.h,
                    ),
                    Obx(() {
                      return SizedBox(
                        height: onboardingController.pageIndex.value == 0
                            ? isTab()
                                ? 120.h
                                : 100.h
                            : onboardingController.pageIndex.value == 1
                                ? isTab()
                                    ? 80.h
                                    : 70.h
                                : onboardingController.pageIndex.value == 2
                                    ? isTab()
                                        ? 75.h
                                        : 65.h
                                    : onboardingController.pageIndex.value == 3
                                        ? isTab()
                                            ? 90.h
                                            : 80.h
                                        : isTab()
                                            ? 100.h
                                            : 90.h,
                        child: PageView(
                            controller:
                                onboardingController.pageController.value,
                            physics: const NeverScrollableScrollPhysics(),
                            onPageChanged: (index) {
                              onboardingController.pageIndex.value = index;
                            },
                            children: [
                              pageOne(),
                              pageTwo(),
                              pageThree(),
                              pageFourth(),
                              pageFifth()
                            ]),
                      );
                    }),
                  ],
                ),
              ),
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
                text: jumpToPage == 8
                    ? "Enter contractor Information"
                    : "Start shaping your professional profile!",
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
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLength: 30,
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
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLength: 30,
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
                    child: Obx(() {
                      return CustomTextField(
                        controller: emailController,
                        heading: "Email",
                        hintText: "Enter your email",
                        textInputType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        maxLines: 1,
                        maxLength: 30,
                        enabled: !onboardingController.isDisableEmail.value,
                        isDisableText:
                            onboardingController.isDisableEmail.value,
                      );
                    }),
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
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: addressController,
                heading: "Mailing Address",
                hintText: "Enter your address to receive mails",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLength: 100,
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
                      maxLength: 30,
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
                    maxLength: 30,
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
                textInputType: TextInputType.text,
                maxLength: 30,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      onboardingController.isVendor.value =
                          !onboardingController.isVendor.value;
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        onboardingController.isVendor.value
                            ? Image(
                                image: const AssetImage(
                                    "assets/images/ic_pink_check_box.png"),
                                height: 2.5.h,
                              )
                            : Container(
                                height: 2.5.h,
                                width: 2.5.h,
                                decoration: BoxDecoration(
                                    border: Border.all(color: pinkColor),
                                    borderRadius: BorderRadius.circular(4)),
                              ),
                        SizedBox(
                          width: 2.w,
                        ),
                        CustomText(
                          text: "Are You a Vendor Contractor?",
                          textColor: whiteColor,
                          textSize: 12,
                          fontWeight: FontWeight.w300,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              !onboardingController.isVendor.value
                  ? Container()
                  : Row(
                      children: [
                        Expanded(
                          child: Obx(() {
                            return CustomTextField(
                              controller: companyNameController,
                              heading: "Company Name",
                              hintText: "Enter your business name",
                              textInputType: TextInputType.text,
                              maxLength: 30,
                              textInputAction: TextInputAction.next,
                              showOptional:
                                  !onboardingController.isVendor.value,
                            );
                          }),
                        ),
                        SizedBox(
                          width: 1.5.h,
                        ),
                        Expanded(
                          child: CustomTextField(
                            controller: einNumberController,
                            heading: "EIN Number ",
                            hintText: "Enter your EIN",
                            textInputType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            maxLength: 30,
                          ),
                        ),
                      ],
                    ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  // Expanded(
                  //     child: Column(
                  //   crossAxisAlignment: CrossAxisAlignment.start,
                  //   children: [
                  //     CustomText(
                  //       text: "Select Option",
                  //       textSize: 12,
                  //       fontWeight: FontWeight.w300,
                  //       textColor: whiteColor,
                  //     ),
                  //     SizedBox(
                  //       height: 1.h,
                  //     ),
                  //     InkWell(
                  //       onTap: () {
                  //         onboardingController.radioOption.value = 0;
                  //       },
                  //       child: Row(
                  //         children: [
                  //           Container(
                  //               height: 2.2.h,
                  //               width: 2.2.h,
                  //               decoration: BoxDecoration(
                  //                   shape: BoxShape.circle,
                  //                   border: Border.all(
                  //                       color: onboardingController
                  //                                   .radioOption.value ==
                  //                               0
                  //                           ? pinkColor
                  //                           : whiteColor,
                  //                       width: 1.5)),
                  //               padding: const EdgeInsets.all(3),
                  //               child: Container(
                  //                 height: 2.h,
                  //                 width: 2.h,
                  //                 decoration: BoxDecoration(
                  //                     shape: BoxShape.circle,
                  //                     color: onboardingController
                  //                                 .radioOption.value ==
                  //                             0
                  //                         ? pinkColor
                  //                         : Colors.transparent),
                  //               )),
                  //           CustomText(
                  //             text: "  Own Company",
                  //             textSize: 12,
                  //             fontWeight: FontWeight.w300,
                  //             textColor:
                  //                 onboardingController.radioOption.value == 0
                  //                     ? pinkColor
                  //                     : whiteColor,
                  //           )
                  //         ],
                  //       ),
                  //     ),
                  //     SizedBox(
                  //       height: 1.h,
                  //     ),
                  //     InkWell(
                  //       onTap: () {
                  //         onboardingController.radioOption.value = 1;
                  //       },
                  //       child: Row(
                  //         children: [
                  //           Container(
                  //               height: 2.2.h,
                  //               width: 2.2.h,
                  //               decoration: BoxDecoration(
                  //                   shape: BoxShape.circle,
                  //                   border: Border.all(
                  //                       color: onboardingController
                  //                                   .radioOption.value ==
                  //                               1
                  //                           ? pinkColor
                  //                           : whiteColor,
                  //                       width: 1.5)),
                  //               padding: const EdgeInsets.all(3),
                  //               child: Container(
                  //                 height: 2.h,
                  //                 width: 2.h,
                  //                 decoration: BoxDecoration(
                  //                     shape: BoxShape.circle,
                  //                     color: onboardingController
                  //                                 .radioOption.value ==
                  //                             1
                  //                         ? pinkColor
                  //                         : Colors.transparent),
                  //               )),
                  //           CustomText(
                  //             text: "  Work Individual",
                  //             textSize: 12,
                  //             fontWeight: FontWeight.w300,
                  //             textColor:
                  //                 onboardingController.radioOption.value == 1
                  //                     ? pinkColor
                  //                     : whiteColor,
                  //           )
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // )),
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
                                      borderRadius: BorderRadius.circular(100)),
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
                          width: 4.w,
                        ),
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
                        )
                      ],
                    );
                  }))
                ],
              ),
              // Terms and Conditions
              SizedBox(
                height: 2.h,
              ),
              SizedBox(
                width: 90.w,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        onboardingController.isTerms.value =
                            !onboardingController.isTerms.value;
                      },
                      child: onboardingController.isTerms.value
                          ? Image(
                              image: const AssetImage(
                                  "assets/images/ic_pink_check_box.png"),
                              height: 2.5.h,
                            )
                          : Container(
                              height: 2.5.h,
                              width: 2.5.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Expanded(
                      child: CustomText(
                        text:
                            "I accept the Terms and Conditions and Privacy Policy",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                  onTap: () {
                    // onboardingController.pageController.value.jumpToPage(1);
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
            text: jumpToPage == 8 ? "Go Back" : "Back To Login",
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

    String deviceToken = await NotificationServices().getDeviceToken();

    Dio.FormData formData;
    if (onboardingController.imageFile.value.path.isNotEmpty) {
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
        "deviceToken": deviceToken,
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
        "deviceToken": deviceToken
      });
    }

    CustomWidgets.showLoader();
    if (onboardingController.isDisableEmail.value) {
      await DioClient()
          .putMultipart(
              "${ApiUrls.personalInfo}/${userModel.id ?? ""}", formData)
          .then((value) {
        Get.back();
        if (value != null) {
          var response = SingleResponse<UserModel>.fromJson(
            value.data,
            (json) => UserModel.fromJson(json),
          );
          if (response.success ?? false) {
            userModel = response.data ?? UserModel();
            onboardingController.pageController.value.jumpToPage(1);
            controller.jumpTo(controller.position.minScrollExtent);
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    } else {
      await DioClient()
          .postMultipartApi(ApiUrls.personalInfo, formData)
          .then((value) {
        Get.back();
        if (value != null) {
          var response = SingleResponse<UserModel>.fromJson(
            value.data,
            (json) => UserModel.fromJson(json),
          );
          if (response.success ?? false) {
            userModel = response.data ?? UserModel();
            onboardingController.pageController.value.jumpToPage(1);
            onboardingController.isDisableEmail.value = true;
            controller.jumpTo(controller.position.minScrollExtent);
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    }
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
    if (onboardingController.isVendor.value) {
      if (companyNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter company name");
        return false;
      }
      if (einNumberController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter ein number");
        return false;
      }
    }
    if (!onboardingController.isTerms.value) {
      CustomWidgets.errorSnackBar(
          content: "Please accept terms and conditions and privacy policy");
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
              jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomText(
                text: jumpToPage == 8
                    ? "Contractor Professional Information"
                    : "",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 12,
              ),
              jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomTextField(
                controller: listRolesController,
                heading: "List roles worked.",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: whatPreferController,
                heading: "What are your preferred pieces of gear?",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: certificateController,
                heading:
                    "List your certifications, accreditations and/or references.",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.done,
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
            onboardingController.pageController.value.jumpToPage(0);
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
          UserModel userModel = Get.find<Storage>().restoreUserData();
          userModel.isRoleInformationAdded = true;
          userModel.rolesWorked = listRolesController.text.trim();
          userModel.preferredPiecesOfGear = whatPreferController.text.trim();
          userModel.certificatesAccreditations =
              certificateController.text.trim();
          Get.find<Storage>().storeUserData(userModel);
          onboardingController.pageController.value.jumpToPage(2);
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
              jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomText(
                text: jumpToPage == 8 ? "Career & Goals" : "",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 12,
              ),
              jumpToPage == 8
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomTextField(
                controller: tellUsCareerController,
                heading: "Tell us about your career highlights",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: professtionalGoalController,
                heading: "What are your professional goals",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.done,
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
            onboardingController.pageController.value.jumpToPage(1);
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
          UserModel userModel = Get.find<Storage>().restoreUserData();
          userModel.isCareerGoalsAdded = true;
          userModel.careerHighlights = tellUsCareerController.text.trim();
          userModel.professionalGoals = professtionalGoalController.text.trim();
          Get.find<Storage>().storeUserData(userModel);
          onboardingController.pageController.value.jumpToPage(3);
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
            padding: const EdgeInsets.symmetric(horizontal: 15),
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                jumpToPage == 8
                    ? SizedBox(
                        height: 1.h,
                      )
                    : const SizedBox.shrink(),
                CustomText(
                  text: jumpToPage == 8 ? "Experience" : "",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                jumpToPage == 8
                    ? SizedBox(
                        height: 1.h,
                      )
                    : const SizedBox.shrink(),
                SizedBox(
                  height: 2.h,
                ),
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
                SizedBox(
                  height: isTab() ? 30.h : 50.h,
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: onboardingController.positionsList.length,
                      physics: onboardingController.positionsList.length > 5
                          ? BouncingScrollPhysics()
                          : NeverScrollableScrollPhysics(),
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
                                        int experience =
                                            (model.experience ?? 0);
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
                                          text: (model.experience ?? 0)
                                              .toString(),
                                          textColor: whiteColor,
                                          textSize: 11,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        int experience =
                                            (model.experience ?? 0);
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
                ),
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
              onboardingController.pageController.value.jumpToPage(2);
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

    for (var element in onboardingController.positionsList) {
      experienceArrayObject.add({
        "role": element.positionName ?? "",
        "experience": (element.experience ?? 0).toString()
      });
    }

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
          UserModel userModel = Get.find<Storage>().restoreUserData();
          List<RoleExperience> roleExperience = [];
          int index = 0;
          onboardingController.positionsList.forEach((element) {
            roleExperience.add(RoleExperience(
                role: onboardingController.positionsList[index].positionName,
                experience:
                    onboardingController.positionsList[index].experience));
            index++;
          });
          userModel.roleExperience = roleExperience;
          Get.find<Storage>().storeUserData(userModel);
          if (jumpToPage == 8 && !isFromLogin) {
            _showConformationDialog(
                "${nameController.text} ${lastNameController.text}");
            return;
          } else {
            onboardingController.pageController.value.jumpToPage(4);
            setState(() {});
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void _showConformationDialog(String name) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xff2D2F41),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image(
              //   image: const AssetImage("assets/images/ic_success.png"),
              //   height: 10.h,
              // ),
              // SizedBox(
              //   height: 2.h,
              // ),
              CustomText(
                text:
                    "Contactor $name has been added. Please follow up with $name for Gusto profile completion.",
                textColor: whiteColor,
                textSize: 14,
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                onTap: () {
                  Get.back();
                  Get.back();
                },
                color: pinkColor,
                title: "Okay",
              ),
            ],
          ),
        );
      },
    );
  }

  pageFifth() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: (userModel.profileImageUrl ?? "").isNotEmpty
              ? CustomWidgets.cachedNetworkImageCustom(
                  imageUrl: (userModel.profileImageUrl ?? ""),
                  height: 12.h,
                  width: 12.h,
                )
              : Container(
                  height: 12.h,
                  width: 12.h,
                  decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(100)),
                  child: const Image(
                    image: AssetImage("assets/images/ic_user_placeholder.png"),
                  ),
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
              text:
                  "${nameController.text ?? ""} ${lastNameController.text ?? ""}",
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
                if (isFromLogin) {
                  Get.find<Storage>().storeValue(
                      ConstantKeys.loginTimeStamps, DateTime.now().toString());
                  Get.toNamed(Routes.homeScreen);
                } else {
                  Get.back();
                }
              },
              color: const Color(0xff0087D1),
              title: isFromLogin
                  ? "Continue".toUpperCase()
                  : jumpToPage == 8
                      ? "Save and Continue"
                      : "Log out".toUpperCase()),
        ),
        SizedBox(
          height: 1.h,
        ),
      ],
    );
  }

  clearAllFields() {
    nameController.clear();
    lastNameController.clear();
    emailController.clear();
    numberController.clear();
    addressController.clear();
    cityController.clear();
    stateController.clear();
    postalCodeController.clear();
    companyNameController.clear();
    einNumberController.clear();
    listRolesController.clear();
    whatPreferController.clear();
    certificateController.clear();
    tellUsCareerController.clear();
    professtionalGoalController.clear();
    onboardingController.positionsList.clear();
    onboardingController.isDisableEmail.value = false;
  }
}
