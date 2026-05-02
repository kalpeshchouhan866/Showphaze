import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/billing_contact_profile_chip.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/widgets/custom_widgets.dart';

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
import 'package:showphaze/widgets/custom_background_container.dart';

class EditProfileScreenClient extends StatefulWidget {
  const EditProfileScreenClient({super.key});

  @override
  State<EditProfileScreenClient> createState() =>
      _EditProfileScreenClientState();
}

class _EditProfileScreenClientState extends State<EditProfileScreenClient> {
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyAddressController = TextEditingController();
  final coiAddressController = TextEditingController();

  // final addressController = TextEditingController();
  // final cityController = TextEditingController();
  // final stateController = TextEditingController();
  // final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  bool useSameAddressForCOI = true;

  List<Map<String, String>> estimateProfiles = [];
  List<Map<String, String>> depositInvoiceProfiles = [];
  List<Map<String, String>> invoiceProfiles = [];

  // Form visibility flags
  bool showEstimateForm = false;
  bool showDepositInvoiceForm = false;
  bool showInvoiceForm = false;
  bool showAddToAllForm = false;

  // Text controllers for billing profile forms
  final billingFullNameController = TextEditingController();
  final billingEmailController = TextEditingController();
  final billingPhoneController = TextEditingController();

  // final einNumberController = TextEditingController();

  OnboardingController onboardingController = Get.put(OnboardingController());

  UserModel userModel = UserModel();

  @override
  void initState() {
    super.initState();
    setUiData();
  }

  setUiData() {
    userModel = Get.find<Storage>().restoreUserData();

    nameController.text = (userModel.firstName ?? "");
    lastNameController.text = (userModel.lastName ?? "");
    emailController.text = userModel.email ?? "";
    numberController.text = PhoneNumberFormatter()
        .formatEditUpdate(const TextEditingValue(),
            TextEditingValue(text: userModel.mobile ?? ""))
        .text;
    companyAddressController.text =
        userModel.businessProfileId?.clientDetails?.companyAddress ?? "";
    coiAddressController.text =
        userModel.businessProfileId?.clientDetails?.cOIAddress ?? "";
    // Convert EmailContact objects to Map<String, String> format
    final estimateEmailsList =
        userModel.businessProfileId?.clientDetails?.emails?.estimateEmails ??
            [];
    estimateProfiles.addAll(estimateEmailsList
        .map((contact) => {
              'name': contact.name ?? '',
              'email': contact.estimateEmail ?? '',
              'phone': contact.estimateMobile ?? '',
            })
        .toList());

    final depositInvoiceEmailsList = userModel
            .businessProfileId?.clientDetails?.emails?.depositInvoiceEmails ??
        [];
    depositInvoiceProfiles.addAll(depositInvoiceEmailsList
        .map((contact) => {
              'name': contact.name ?? '',
              'email': contact.depositInvoiceEmail ?? '',
              'phone': contact.depositInvoiceMobile ?? '',
            })
        .toList());

    final invoiceEmailsList =
        userModel.businessProfileId?.clientDetails?.emails?.invoiceEmails ?? [];
    invoiceProfiles.addAll(invoiceEmailsList
        .map((contact) => {
              'name': contact.name ?? '',
              'email': contact.invoiceEmail ?? '',
              'phone': contact.invoiceMobile ?? '',
            })
        .toList());
    // addressController.text = userModel.mailingAddress ?? "";
    // cityController.text = userModel.city ?? "";
    // stateController.text = userModel.state ?? "";
    // postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    // einNumberController.text = (userModel.einNumber ?? 0).toString();
    onboardingController.imageUrl.value = userModel.profileImageUrl ?? "";

    if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusinessProfile = userModel.isBusinessProfile ?? false;
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  const CustomText(
                    text: "Edit shaping your professional profile!",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pinkColor)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Personal Details:",
                          textColor: pinkColor,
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
                                heading: "First Name",
                                hintText: "First Name",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            SizedBox(
                              width: 2.h,
                            ),
                            Expanded(
                              child: CustomTextField(
                                heading: "Last Name",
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
                        CustomTextField(
                          controller: emailController,
                          heading: "Email",
                          hintText: "Enter your email",
                          textInputType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          maxLines: 1,
                          enabled: false,
                          isDisableText: true,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomTextField(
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
                      ],
                    ),
                  ),

                  SizedBox(
                    height: 1.5.h,
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pinkColor)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Company Details:",
                          textColor: pinkColor,
                          textSize: 12,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        CustomTextField(
                          controller: companyNameController,
                          enabled: isBusinessProfile,
                          heading: "Company Name",
                          hintText: "Enter your company name",
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Company Address",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w300,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: .5.h),
                            GooglePlaceAutoCompleteTextField(
                              boxDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),

                              isCrossBtnShown: false,
                              textEditingController: companyAddressController,
                              googleAPIKey: ApiUrls.googleBaseUrl,
                              inputDecoration: InputDecoration(
                                enabled: isBusinessProfile,
                                border: InputBorder.none,
                                hintText: "Type company address",
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                                constraints: const BoxConstraints(
                                    maxHeight: 48), // Example
                              ),
                              containerHorizontalPadding: 15,
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                              ),

                              debounceTime: 800,
                              // default 600 ms,
                              isLatLngRequired: true,

                              getPlaceDetailWithLatLng:
                                  (Prediction prediction) async {
                                if (!isBusinessProfile) return;
                                companyAddressController.text =
                                    prediction.description ?? '';
                              },

                              itemClick: (Prediction prediction) async {
                                if (!isBusinessProfile) return;
                                // final fullAddress = prediction.description ?? "";
                                // final parts = fullAddress.split(',');

                                // // Set Address Line 1 to the first part of the address.
                                // venueAddress1Controller.text =
                                //     parts.isNotEmpty ? parts[0].trim() : "";

                                companyAddressController.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(
                                      offset:
                                          companyAddressController.text.length),
                                );
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Checkbox(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                              value: useSameAddressForCOI,
                              activeColor: pinkColor,
                              side: const BorderSide(color: whiteColor),
                              onChanged: (bool? value) {
                                if (!isBusinessProfile) {
                                  return;
                                }
                                setState(() {
                                  useSameAddressForCOI = value ?? false;
                                });
                              },
                            ),
                            const Expanded(
                              child: CustomText(
                                text:
                                    "Use same address for COI as company Address",
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        if (!useSameAddressForCOI)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "COI Address",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: .5.h),
                              GooglePlaceAutoCompleteTextField(
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: whiteColor),
                                ),
                                isCrossBtnShown: false,
                                textEditingController: coiAddressController,
                                googleAPIKey: ApiUrls.googleBaseUrl,
                                inputDecoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Type COI address",
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTab() ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  constraints: const BoxConstraints(
                                      maxHeight: 48), // Example
                                ),
                                containerHorizontalPadding: 15,
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),

                                debounceTime: 800,
                                // default 600 ms,
                                isLatLngRequired: true,

                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  coiAddressController.text =
                                      prediction.description ?? '';
                                },
                                itemClick: (Prediction prediction) async {
                                  // final fullAddress = prediction.description ?? "";
                                  // final parts = fullAddress.split(',');

                                  // // Set Address Line 1 to the first part of the address.
                                  // venueAddress1Controller.text =
                                  //     parts.isNotEmpty ? parts[0].trim() : "";

                                  coiAddressController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset:
                                            coiAddressController.text.length),
                                  );
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const CustomText(
                              text: "Billing Informations:",
                              textColor: pinkColor,
                              textSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                            if (isBusinessProfile)
                              customAddButton(
                                text: "Add to all",
                                onTap: () {
                                  setState(() {
                                    showAddToAllForm = !showAddToAllForm;
                                    if (showAddToAllForm) {
                                      // Clear form when opening
                                      billingFullNameController.clear();
                                      billingEmailController.clear();
                                      billingPhoneController.clear();
                                    }
                                  });
                                },
                              ),
                          ],
                        ),

                        // Add to all form
                        if (showAddToAllForm) ...[
                          SizedBox(height: 1.h),
                          Column(
                            children: [
                              CustomTextField(
                                controller: billingFullNameController,
                                hintText: "Full Name",
                                heading: "Full Name",
                              ),
                              SizedBox(height: 1.h),
                              CustomTextField(
                                controller: billingEmailController,
                                hintText: "Email",
                                heading: "Email",
                                textInputType: TextInputType.emailAddress,
                              ),
                              SizedBox(height: 1.h),
                              CustomTextField(
                                controller: billingPhoneController,
                                hintText: "Phone number",
                                heading: "Phone number",
                                textInputType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  PhoneNumberFormatter(),
                                ],
                                maxLength: 12,
                              ),
                              SizedBox(height: 1.h),
                              // Confirm button
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      if (billingFullNameController.text
                                          .trim()
                                          .isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content: "Please enter full name");
                                        return;
                                      }
                                      if (billingEmailController.text
                                          .trim()
                                          .isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content: "Please enter email");
                                        return;
                                      }
                                      if (!CustomWidgets.validateEmail(
                                          billingEmailController.text.trim())) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Please enter valid email");
                                        return;
                                      }
                                      if (billingPhoneController.text
                                          .trim()
                                          .isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Please enter phone number");
                                        return;
                                      }

                                      // Add to all sections
                                      Map<String, String> profile = {
                                        'name': billingFullNameController.text
                                            .trim(),
                                        'email': CustomWidgets.sanitizeEmail(
                                            billingEmailController.text),
                                        'phone':
                                            billingPhoneController.text.trim(),
                                      };

                                      setState(() {
                                        estimateProfiles.add(profile);
                                        depositInvoiceProfiles.add(profile);
                                        invoiceProfiles.add(profile);
                                        showAddToAllForm = false;
                                        billingFullNameController.clear();
                                        billingEmailController.clear();
                                        billingPhoneController.clear();
                                      });
                                    },
                                    child: Icon(
                                      Icons.check,
                                      color: whiteColor,
                                      size: 22,
                                    ),
                                  ),
                                  SizedBox(width: 1.w),
                                  // Cancel button
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        showAddToAllForm = false;
                                        billingFullNameController.clear();
                                        billingEmailController.clear();
                                        billingPhoneController.clear();
                                      });
                                    },
                                    child: Icon(
                                      Icons.close,
                                      color: whiteColor,
                                      size: 22,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],

                        SizedBox(
                          height: 2.h,
                        ),
                        billingTextFields(
                            "Estimate Profile",
                            estimateProfiles,
                            () {
                              setState(() {
                                showEstimateForm = !showEstimateForm;
                                if (showEstimateForm) {
                                  billingFullNameController.clear();
                                  billingEmailController.clear();
                                  billingPhoneController.clear();
                                }
                              });
                            },
                            showEstimateForm,
                            (index) {
                              setState(() {
                                estimateProfiles.removeAt(index);
                              });
                            }),
                        SizedBox(
                          height: 1.h,
                        ),
                        billingTextFields(
                            "Deposit Invoice Profile",
                            depositInvoiceProfiles,
                            () {
                              setState(() {
                                showDepositInvoiceForm =
                                    !showDepositInvoiceForm;
                                if (showDepositInvoiceForm) {
                                  billingFullNameController.clear();
                                  billingEmailController.clear();
                                  billingPhoneController.clear();
                                }
                              });
                            },
                            showDepositInvoiceForm,
                            (index) {
                              setState(() {
                                depositInvoiceProfiles.removeAt(index);
                              });
                            }),
                        SizedBox(
                          height: 1.h,
                        ),
                        billingTextFields(
                            "Invoice Profile",
                            invoiceProfiles,
                            () {
                              setState(() {
                                showInvoiceForm = !showInvoiceForm;
                                if (showInvoiceForm) {
                                  billingFullNameController.clear();
                                  billingEmailController.clear();
                                  billingPhoneController.clear();
                                }
                              });
                            },
                            showInvoiceForm,
                            (index) {
                              setState(() {
                                invoiceProfiles.removeAt(index);
                              });
                            }),
                      ],
                    ),
                  ),
                  // CustomTextField(
                  //   controller: addressController,
                  //   heading: "Mailing Address",
                  //   hintText: "Enter your address to receive mails",
                  //   textInputType: TextInputType.text,
                  //   textInputAction: TextInputAction.next,
                  // ),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Row(
                  //   children: [
                  //     Expanded(
                  //       child: CustomTextField(
                  //         controller: cityController,
                  //         heading: "City",
                  //         hintText: "Enter your city",
                  //         textInputType: TextInputType.text,
                  //         textInputAction: TextInputAction.next,
                  //       ),
                  //     ),
                  //     SizedBox(
                  //       width: 1.5.h,
                  //     ),
                  //     Expanded(
                  //         child: CustomTextField(
                  //       controller: stateController,
                  //       heading: "State",
                  //       hintText: "Enter your state",
                  //       textInputType: TextInputType.text,
                  //       textInputAction: TextInputAction.next,
                  //     )),
                  //   ],
                  // ),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // CustomTextField(
                  //   controller: postalCodeController,
                  //   heading: "Zip",
                  //   hintText: "Enter your zip code",
                  //   textInputType: TextInputType.number,
                  //   textInputAction: TextInputAction.next,
                  // ),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Row(
                  //   children: [

                  SizedBox(
                    height: 2.h,
                  ),
                  //     Expanded(
                  //       child: CustomTextField(
                  //         controller: einNumberController,
                  //         heading: "EIN Number ",
                  //         hintText: "Enter your EIN",
                  //         textInputType: TextInputType.number,
                  //         textInputAction: TextInputAction.done,
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // Obx(() {
                  //   return Row(
                  //     children: [
                  //       Expanded(
                  //           child: Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           CustomText(
                  //             text: "Select Option",
                  //             textSize: 12,
                  //             fontWeight: FontWeight.w300,
                  //             textColor: whiteColor,
                  //           ),
                  //           SizedBox(
                  //             height: 1.h,
                  //           ),
                  //           InkWell(
                  //             onTap: () {
                  //               onboardingController.radioOption.value = 0;
                  //             },
                  //             child: Row(
                  //               children: [
                  //                 Container(
                  //                     height: 2.2.h,
                  //                     width: 2.2.h,
                  //                     decoration: BoxDecoration(
                  //                         shape: BoxShape.circle,
                  //                         border: Border.all(
                  //                             color: onboardingController
                  //                                         .radioOption
                  //                                         .value ==
                  //                                     0
                  //                                 ? pinkColor
                  //                                 : whiteColor,
                  //                             width: 1.5)),
                  //                     padding: const EdgeInsets.all(3),
                  //                     child: Container(
                  //                       height: 2.h,
                  //                       width: 2.h,
                  //                       decoration: BoxDecoration(
                  //                           shape: BoxShape.circle,
                  //                           color: onboardingController
                  //                                       .radioOption
                  //                                       .value ==
                  //                                   0
                  //                               ? pinkColor
                  //                               : Colors.transparent),
                  //                     )),
                  //                 CustomText(
                  //                   text: "  Own Company",
                  //                   textSize: 12,
                  //                   fontWeight: FontWeight.w300,
                  //                   textColor: onboardingController
                  //                               .radioOption.value ==
                  //                           0
                  //                       ? pinkColor
                  //                       : whiteColor,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //           SizedBox(
                  //             height: 1.h,
                  //           ),
                  //           InkWell(
                  //             onTap: () {
                  //               onboardingController.radioOption.value = 1;
                  //             },
                  //             child: Row(
                  //               children: [
                  //                 Container(
                  //                     height: 2.2.h,
                  //                     width: 2.2.h,
                  //                     decoration: BoxDecoration(
                  //                         shape: BoxShape.circle,
                  //                         border: Border.all(
                  //                             color: onboardingController
                  //                                         .radioOption
                  //                                         .value ==
                  //                                     1
                  //                                 ? pinkColor
                  //                                 : whiteColor,
                  //                             width: 1.5)),
                  //                     padding: const EdgeInsets.all(3),
                  //                     child: Container(
                  //                       height: 2.h,
                  //                       width: 2.h,
                  //                       decoration: BoxDecoration(
                  //                           shape: BoxShape.circle,
                  //                           color: onboardingController
                  //                                       .radioOption
                  //                                       .value ==
                  //                                   1
                  //                               ? pinkColor
                  //                               : Colors.transparent),
                  //                     )),
                  //                 CustomText(
                  //                   text: "  Work Individual",
                  //                   textSize: 12,
                  //                   fontWeight: FontWeight.w300,
                  //                   textColor: onboardingController
                  //                               .radioOption.value ==
                  //                           1
                  //                       ? pinkColor
                  //                       : whiteColor,
                  //                 )
                  //               ],
                  //             ),
                  //           ),
                  //         ],
                  //       )),
                  Obx(() {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                              : onboardingController.imageUrl.value.isNotEmpty
                                  ? CustomWidgets.cachedNetworkImageCustom(
                                      imageUrl:
                                          onboardingController.imageUrl.value,
                                      width: 7.5.h,
                                      height: 7.5.h,
                                    )
                                  : Center(
                                      child: Container(
                                        width: 7.5.h,
                                        height: 7.5.h,
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: whiteColor),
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
                        Column(
                          children: [
                            const CustomText(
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
                  }),
                  SizedBox(
                    height: 3.h,
                  ),
                  CustomButton(
                      onTap: () {
                        if (!validate()) {
                          return;
                        }
                        hitPersonalInfoApi();
                      },
                      color: pinkColor,
                      title: "Save and Continue"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget billingTextFields(
    String title,
    List<Map<String, String>> profiles,
    VoidCallback onAddTap,
    bool showForm,
    Function(int) onRemove,
  ) {
    // Determine which profile list this is for
    bool isEstimate = title == "Estimate Profile";
    bool isDepositInvoice = title == "Deposit Invoice Profile";
    bool isInvoice = title == "Invoice Profile";
    final isBusinessProfile = userModel.isBusinessProfile ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "$title:",
              textSize: 11,
              textColor: whiteColor,
            ),
            if (isBusinessProfile) customAddButton(text: "Add", onTap: onAddTap)
          ],
        ),
        SizedBox(
          height: 1.h,
        ),

        // Show form if active
        if (showForm) ...[
          Column(
            children: [
              CustomTextField(
                controller: billingFullNameController,
                hintText: "Full Name",
                heading: "Full Name",
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: billingEmailController,
                hintText: "Email",
                heading: "Email",
                textInputType: TextInputType.emailAddress,
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: billingPhoneController,
                hintText: "Phone number",
                heading: "Phone number",
                textInputType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  PhoneNumberFormatter(),
                ],
                maxLength: 12,
              ),
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // InkWell(onTap: onCancel, child: Icon(Icons.close, color: whiteColor, size: 22)),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            setState(() {
                              if (isEstimate) {
                                showEstimateForm = false;
                              } else if (isDepositInvoice) {
                                showDepositInvoiceForm = false;
                              } else if (isInvoice) {
                                showInvoiceForm = false;
                              }
                              billingFullNameController.clear();
                              billingEmailController.clear();
                              billingPhoneController.clear();
                            });
                          },
                          title: "Close")),
                  SizedBox(width: 1.w),
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            if (billingFullNameController.text.trim().isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please enter full name");
                              return;
                            }
                            if (billingEmailController.text.trim().isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please enter email");
                              return;
                            }
                            if (!CustomWidgets.validateEmail(
                                billingEmailController.text.trim())) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please enter valid email");
                              return;
                            }
                            if (billingPhoneController.text.trim().isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please enter phone number");
                              return;
                            }

                            // Add to specific section
                            Map<String, String> profile = {
                              'name': billingFullNameController.text.trim(),
                              'email': CustomWidgets.sanitizeEmail(
                                  billingEmailController.text),
                              'phone': billingPhoneController.text.trim(),
                            };

                            setState(() {
                              if (isEstimate) {
                                estimateProfiles.add(profile);
                                showEstimateForm = false;
                              } else if (isDepositInvoice) {
                                depositInvoiceProfiles.add(profile);
                                showDepositInvoiceForm = false;
                              } else if (isInvoice) {
                                invoiceProfiles.add(profile);
                                showInvoiceForm = false;
                              }
                              billingFullNameController.clear();
                              billingEmailController.clear();
                              billingPhoneController.clear();
                            });
                          },
                          color: pinkColor,
                          title: "Add")),
                  // InkWell(onTap: onConfirm, child: Icon(Icons.check, color: whiteColor, size: 22)),
                ],
              ),
              // Confirm button
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     InkWell(
              //       onTap: () {
              //         if (billingFullNameController.text.trim().isEmpty) {
              //           CustomWidgets.errorSnackBar(
              //               content: "Please enter full name");
              //           return;
              //         }
              //         if (billingEmailController.text.trim().isEmpty) {
              //           CustomWidgets.errorSnackBar(
              //               content: "Please enter email");
              //           return;
              //         }
              //         if (!CustomWidgets.validateEmail(
              //             billingEmailController.text.trim())) {
              //           CustomWidgets.errorSnackBar(
              //               content: "Please enter valid email");
              //           return;
              //         }
              //         if (billingPhoneController.text.trim().isEmpty) {
              //           CustomWidgets.errorSnackBar(
              //               content: "Please enter phone number");
              //           return;
              //         }

              //         // Add to specific section
              //         Map<String, String> profile = {
              //           'name': billingFullNameController.text.trim(),
              //           'email': billingEmailController.text.trim(),
              //           'phone': billingPhoneController.text.trim(),
              //         };

              //         setState(() {
              //           if (isEstimate) {
              //             estimateProfiles.add(profile);
              //             showEstimateForm = false;
              //           } else if (isDepositInvoice) {
              //             depositInvoiceProfiles.add(profile);
              //             showDepositInvoiceForm = false;
              //           } else if (isInvoice) {
              //             invoiceProfiles.add(profile);
              //             showInvoiceForm = false;
              //           }
              //           billingFullNameController.clear();
              //           billingEmailController.clear();
              //           billingPhoneController.clear();
              //         });
              //       },
              //       child: Icon(
              //         Icons.check,
              //         color: whiteColor,
              //         size: 22,
              //       ),
              //     ),
              //     SizedBox(width: 1.w),
              //     // Cancel button
              //     InkWell(
              //       onTap: () {
              //         setState(() {
              //           if (isEstimate) {
              //             showEstimateForm = false;
              //           } else if (isDepositInvoice) {
              //             showDepositInvoiceForm = false;
              //           } else if (isInvoice) {
              //             showInvoiceForm = false;
              //           }
              //           billingFullNameController.clear();
              //           billingEmailController.clear();
              //           billingPhoneController.clear();
              //         });
              //       },
              //       child: Icon(
              //         Icons.close,
              //         color: whiteColor,
              //         size: 22,
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
          SizedBox(height: 1.h),
        ],

        // Display profiles or "No profile added" message
        if (profiles.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: dimGray),
            ),
            child: CustomText(
              text: "No $title Added",
              textColor: whiteColor,
              textSize: 11,
            ),
          )
        else
          BillingContactProfileChip(
            profiles: profiles,
            onRemove: (index) => onRemove(index),
          )
      ],
    );
  }

  Widget customAddButton({required String text, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: pinkColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add,
              color: whiteColor,
              size: 18,
            ),
            CustomText(
              text: text,
              textColor: whiteColor,
              textSize: 12,
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to convert billing profiles to API format
  List<Map<String, dynamic>> _convertToEmailFormat(
    List<Map<String, String>> profiles,
    String emailType,
  ) {
    return profiles.map((profile) {
      final Map<String, dynamic> emailData = {
        'name': profile['name'] ?? '',
      };

      // Add the appropriate email and mobile fields based on type
      if (emailType == 'estimate') {
        emailData['estimateEmail'] =
            CustomWidgets.sanitizeEmail(profile['email'] ?? '');
        emailData['estimateMobile'] =
            profile['phone']?.replaceAll('-', '').trim() ?? '';
      } else if (emailType == 'invoice') {
        emailData['invoiceEmail'] =
            CustomWidgets.sanitizeEmail(profile['email'] ?? '');
        emailData['invoiceMobile'] =
            profile['phone']?.replaceAll('-', '').trim() ?? '';
      } else if (emailType == 'depositInvoice') {
        emailData['depositInvoiceEmail'] =
            CustomWidgets.sanitizeEmail(profile['email'] ?? '');
        emailData['depositInvoiceMobile'] =
            profile['phone']?.replaceAll('-', '').trim() ?? '';
      }

      // Include _id if it exists (for updates)
      if (profile.containsKey('_id') && profile['_id']?.isNotEmpty == true) {
        emailData['_id'] = profile['_id'];
      }

      return emailData;
    }).toList();
  }

  hitPersonalInfoApi() async {
    if (!validate()) {
      return;
    }
    CustomWidgets.showLoader();

    // Handle profile image upload if needed
    String fileUrl = "";
    if (onboardingController.imageFile.value.path.isNotEmpty) {
      final fileFormData = dio.FormData.fromMap({
        "files": [
          await dio.MultipartFile.fromFile(
            onboardingController.imageFile.value.path,
            filename: onboardingController.imageFile.value.path.split('/').last,
          ),
        ],
      });
      await DioClient()
          .patchMultipartApi(ApiUrls.updateProfile, fileFormData)
          .then((value) {
        if (value != null) {
          final Map<String, dynamic> response = value.data;
          if (response["success"] ?? false) {
            fileUrl = response["urls"][0] ?? "";
          } else {
            CustomWidgets.errorSnackBar(
                content: response["message"].toString());
          }
        }
      });
    }

    // Build the comprehensive payload
    final String companyAddr = companyAddressController.text.trim();
    final String coiAddr =
        useSameAddressForCOI ? companyAddr : coiAddressController.text.trim();

    // Convert billing profiles to API format
    final estimateEmailsData =
        _convertToEmailFormat(estimateProfiles, 'estimate');
    final invoiceEmailsData = _convertToEmailFormat(invoiceProfiles, 'invoice');
    final depositInvoiceEmailsData =
        _convertToEmailFormat(depositInvoiceProfiles, 'depositInvoice');

    final Map<String, dynamic> emailsObject = {
      'estimateEmails': estimateEmailsData,
      'invoiceEmails': invoiceEmailsData,
      'depositInvoiceEmails': depositInvoiceEmailsData,
    };

    final Map<String, dynamic> jsonData = {
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "mobile": numberController.text.trim().replaceAll("-", ""),
      "isBusinessProfile": userModel.businessProfileId != null,
      "existingBusinessProfileId": userModel.businessProfileId?.sId,
      "companyName": companyNameController.text.trim(),
      "isSameAddress": useSameAddressForCOI,
      "companyAddress": companyAddr,
      "COIAddress": coiAddr,
      "emails": emailsObject,
      "forceAdd": false,
      "clientDetails": {
        "emails": emailsObject,
        "companyAddress": companyAddr,
        "COIAddress": coiAddr,
      },
      "createdBy": userModel.id,
    };

    // Add profile image URL if uploaded
    if (fileUrl.isNotEmpty) {
      jsonData["files"] = fileUrl;
    }

    await DioClient()
        .putMultipartJson(
            "${ApiUrls.updateClientV4}/${userModel.id ?? ""}", jsonData)
        .then((value) {
      // Get.back();
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );

        if (response.success ?? false) {
          userModel = response.data ?? UserModel();

          // // Update the observable with the new data
          // onboardingController.userModel.value = userModel;
          // onboardingController.userModel.refresh(); // Force UI refresh

          // Get.find<Storage>().storeUserData(userModel);
          onboardingController.updateUserProfile();

          Get.back(result: true); // Pass result to indicate successful update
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
    if (numberController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return false;
    }
    // if (addressController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter mailing address");
    //   return false;
    // }
    // if (cityController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter city");
    //   return false;
    // }
    // if (stateController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter state");
    //   return false;
    // }
    // if (postalCodeController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter zip code");
    //   return false;
    // }
    if (onboardingController.radioOption.value == 0) {
      if (companyNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter company name");
        return false;
      }
    }
    // if (einNumberController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter ein number");
    //   return false;
    // }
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
                    if (value != null) {
                      String imagePath = value.path;
                      onboardingController.imageFile.value = File(imagePath);
                    }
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
                    if (value != null) {
                      String imagePath = value.path;
                      onboardingController.imageFile.value = File(imagePath);
                    }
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
