import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/widgets/airport_selection_inputbox.dart';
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
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:url_launcher/url_launcher.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  final nameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final preferredNameController = TextEditingController();
  final emergencyContactNameController = TextEditingController();
  final emergencyContactNumberController = TextEditingController();
  final ageController = TextEditingController();
  final birthDateController = TextEditingController();
  final workerIdAdpController = TextEditingController();
  final einNumberController = TextEditingController();
  final workBookIdController = TextEditingController();

  OnboardingController onboardingController = Get.put(OnboardingController());
  late TabController tabController;
  List<String> tabList = [
    // '1099 / W2 Contractor',
    // 'Vendor Contractor',
  ];

  UserModel userModel = UserModel();
  bool isFromAdminProfile = false;
  bool isFromFreelanceEC = false;

  // bool get isW2Contractor =>
  //     userModel.userRole == "contractor" &&
  //     (userModel.contractorType == "w2" || userModel.contractorType == "W2");

  @override
  void initState() {
    super.initState();
    if (Get.arguments != null) {
      isFromAdminProfile = Get.arguments?["isFromAdminProfile"] ?? false;
      isFromFreelanceEC = Get.arguments?["isFromFreelanceEC"] ?? false;
    }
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
    onboardingController.selectedPlaces.clear();
    if (Get.arguments != null && Get.arguments['contractor'] != null) {
      onboardingController.getContractorModel = Get.arguments['contractor'];
    }
    if ((userModel.workIndividual ?? false)) {
      tabList = ['1099 / W2 Contractor'];
      tabController = TabController(length: tabList.length, vsync: this);
    } else if ((userModel.ownCompany ?? false)) {
      tabList = ['Vendor Contractor'];
      tabController = TabController(length: tabList.length, vsync: this);
    } else {
      // tabList = ['1099 / W2 Contractor', 'Vendor Contractor'];
      tabController = TabController(length: 0, vsync: this);
    }

    nameController.text = isFromAdminProfile || isFromFreelanceEC
        ? ((userModel.name?.isNotEmpty == true)
            ? "${userModel.name}"
            : (userModel.firstName?.isNotEmpty == true &&
                    userModel.lastName?.isNotEmpty == true)
                ? "${userModel.firstName} ${userModel.lastName}"
                : "")
        : (userModel.firstName ?? '');
    birthDateController.text = userModel.dateOfBirth ?? "";
    if (userModel.age != null) {
      ageController.text = userModel.age.toString();
    }
    workerIdAdpController.text = userModel.profileId ?? "";
    emergencyContactNameController.text = userModel.emergencyContactName ?? "";
    emergencyContactNumberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(
            userModel.emergencyContactNumber ?? "");

    lastNameController.text = (userModel.lastName ?? "");
    middleNameController.text = (userModel.middleName ?? "");
    emailController.text = userModel.email ?? "";
    numberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(userModel.mobile ?? "");
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    preferredNameController.text = userModel.preferredName ?? "";
    einNumberController.text = userModel.einNumber ?? "";
    workBookIdController.text = userModel.workBookId ?? "";
    onboardingController.imageUrl.value = userModel.profileImageUrl ?? "";
    // onboardingController.getContractorModel.value.preferredAirports
    //     ?.forEach((airport) {
    //   onboardingController.selectedPlaces.add({
    //     "name": airport.value ?? "",
    //     "type": airport.type ?? "",
    //   });
    // });
    onboardingController.getContractorModel.value.preferredAirportIds
        ?.forEach((airportId) {
      if (airportId.id is Id) {
        final Id id = airportId.id as Id;
        onboardingController.localAirports.add(
          Airport(
            id: id.id,
            airportName: id.airportName,
            city: id.city,
            state: id.state,
            airportCode: id.airportCode,
            airportLocation: id.airportLocation,
            isDeleted: id.isDeleted,
            status: id.status,
            createdAt: id.createdAt,
            updatedAt: id.updatedAt,
            radius:
                airportId.radius?.toInt() ?? 50, // using radius from AirportId
          ),
        );
      }
    });
    onboardingController.getContractorModel.value.additionalAirportIds
        ?.forEach((airportId) {
      if (airportId.id is Id) {
        final Id id = airportId.id as Id;
        onboardingController.additionalAirports.add(
          Airport(
            id: id.id,
            airportName: id.airportName,
            city: id.city,
            state: id.state,
            airportCode: id.airportCode,
            airportLocation: id.airportLocation,
            isDeleted: id.isDeleted,
            status: id.status,
            createdAt: id.createdAt,
            updatedAt: id.updatedAt,
            radius:
                airportId.radius?.toInt() ?? 50, // using radius from AirportId
          ),
        );
      }
    });

    if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 1;
      onboardingController.isVendor.value = false;
    } else if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 0;
      onboardingController.isVendor.value = true;
    } else if (userModel.contractorType == "V.C.") {
      onboardingController.radioOption.value = 0;
      onboardingController.isVendor.value = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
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
                        // if (!isFromAdminProfile)
                        //   Container(
                        //     height: 5.h,
                        //     decoration: BoxDecoration(
                        //         border: Border.all(color: pinkColor, width: 2),
                        //         borderRadius: BorderRadius.circular(5)),
                        //     child: TabBar(
                        //       indicatorSize: TabBarIndicatorSize.tab,
                        //       labelStyle: TextStyle(
                        //           fontSize: isTab() ? 8.sp : 10.sp,
                        //           fontWeight: FontWeight.w500,
                        //           fontFamily: "Kanit"),
                        //       dividerColor: pinkColor,
                        //       indicator: const BoxDecoration(
                        //         color: pinkColor,
                        //       ),
                        //       onTap: (index) {
                        //         if (index == 0) {
                        //           onboardingController.isVendor.value = false;
                        //         } else {
                        //           onboardingController.isVendor.value = true;
                        //         }
                        //       },
                        //       labelColor: whiteColor,
                        //       unselectedLabelColor: whiteColor,
                        //       controller: tabController,
                        //       tabs:
                        //           tabList.map((tab) => Tab(text: tab)).toList(),
                        //     ),
                        //   ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: nameController,
                                heading: "Legal Name",
                                hintText:
                                    isFromAdminProfile || isFromFreelanceEC
                                        ? "Enter your Legal name"
                                        : "Legal First Name",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            isFromAdminProfile || isFromFreelanceEC
                                ? Container()
                                : SizedBox(
                                    width: 2.h,
                                  ),
                            isFromAdminProfile || isFromFreelanceEC
                                ? Container()
                                : Expanded(
                                    child: CustomTextField(
                                      heading: "  ",
                                      controller: lastNameController,
                                      hintText: "Legal Last Name",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                          ],
                        ),
                        if (userModel.userRole == "contractor")
                          SizedBox(
                            height: 1.h,
                          ),
                        if (userModel.userRole == "contractor")
                          CustomTextField(
                            controller: middleNameController,
                            heading: "Legal Middle Name",
                            hintText: "Enter your legal middle name",
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            showOptional: true,
                          ),
                        if (userModel.userRole == "contractor")
                          SizedBox(
                            height: 1.h,
                          ),
                        if (userModel.userRole == "contractor")
                          CustomTextField(
                            controller: workerIdAdpController,
                            heading: "Contractor ID",
                            hintText: "Contractor ID",
                            enabled: false,
                            isDisableText: true,
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                          ),
                        if (userModel.userRole == "contractor" &&
                            (userModel.contractorType?.toLowerCase() ==
                                    '1099' ||
                                userModel.contractorType?.toLowerCase() ==
                                    'v.c.'))
                          Column(
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: workBookIdController,
                                heading: "WorkMarket Id",
                                hintText: "Enter your WorkMarket Id",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ],
                          ),
                        if (userModel.userRole == "contractor")
                          SizedBox(
                            height: 1.h,
                          ),
                        if (userModel.userRole == "contractor")
                          CustomTextField(
                            controller: preferredNameController,
                            heading: "Preferred Name",
                            hintText: "Enter your preferred name",
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            showOptional: true,
                          ),
                        SizedBox(
                          height: 1.h,
                        ),
                        if (!(isFromAdminProfile || isFromFreelanceEC) &&
                            (userModel.contractorType?.toLowerCase() !=
                                "1099") &&
                            !((userModel.contractorType?.toLowerCase() ==
                                    "w2") &&
                                !(userModel.isGustoApproved ?? false)))
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: companyNameController,
                                    heading: "Company Name",
                                    hintText: "Enter your business name",
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    maxLines: 1,
                                    // showOptional: onboardingController
                                    //     .radioOption.value ==
                                    //     1,
                                  ),
                                ),
                                SizedBox(width: 1.5.h),
                                Expanded(
                                  child: CustomTextField(
                                    controller: einNumberController,
                                    heading: "EIN Number",
                                    hintText: "Enter your EIN",
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.done,
                                    showOptional: true,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        SizedBox(height: 1.h),
                        IntrinsicHeight(
                          child: Row(
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  controller: emailController,
                                  heading: "Email",
                                  hintText: "Enter your email",
                                  textInputType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  maxLines: 1,
                                  enabled: userModel.userRole == "contractor"
                                      ? false
                                      : true,
                                  // isDisableText:
                                  //     userModel.userRole == "contractor"
                                  //         ? true
                                  //         : false,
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
                                  enabled: userModel.userRole == "contractor" &&
                                          (userModel.mobile?.isNotEmpty ??
                                              false)
                                      ? false
                                      : true,
                                  // isDisableText:
                                  //     userModel.userRole == "contractor" &&
                                  //             (userModel.mobile?.isNotEmpty ??
                                  //                 false)
                                  //         ? true
                                  //         : false,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    PhoneNumberFormatter(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        isFromAdminProfile || isFromFreelanceEC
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
                                      // Expanded(
                                      //   child: CustomTextField(
                                      //     controller: cityController,
                                      //     heading: "City",
                                      //     hintText: "Enter your city",
                                      //     textInputType: TextInputType.text,
                                      //     textInputAction: TextInputAction.next,
                                      //   ),
                                      // ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Text(
                                              "City",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w300,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            SizedBox(height: .5.h),
                                            GooglePlaceAutoCompleteTextField(
                                              boxDecoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                border: Border.all(
                                                    color: whiteColor),
                                              ),
                                              isCrossBtnShown: false,
                                              textEditingController:
                                                  cityController,
                                              googleAPIKey:
                                                  ApiUrls.googleBaseUrl,
                                              inputDecoration: InputDecoration(
                                                border: InputBorder.none,
                                                hintText: "Type here...",
                                                hintStyle: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize:
                                                      isTab() ? 8.sp : 12.sp,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                constraints:
                                                    const BoxConstraints(
                                                        maxHeight:
                                                            48), // Example
                                              ),
                                              containerHorizontalPadding: 15,
                                              textStyle: TextStyle(
                                                color: Colors.white,
                                                fontSize:
                                                    isTab() ? 8.sp : 12.sp,
                                                fontWeight: FontWeight.w400,
                                              ),

                                              debounceTime: 800,
                                              // default 600 ms,
                                              isLatLngRequired: true,

                                              getPlaceDetailWithLatLng:
                                                  (Prediction
                                                      prediction) async {
                                                onboardingController.lat.value =
                                                    prediction.lat ?? "";
                                                onboardingController
                                                        .long.value =
                                                    prediction.lng ?? "";
                                                List<Placemark> p =
                                                    await placemarkFromCoordinates(
                                                        double.parse(
                                                            onboardingController
                                                                .lat.value),
                                                        double.parse(
                                                            onboardingController
                                                                .long.value));

                                                if (p.isNotEmpty) {
                                                  Placemark place = p[0];

                                                  if (place.locality
                                                      .toString()
                                                      .isNotEmpty) {
                                                    cityController.text =
                                                        place.locality ?? "";
                                                  } else {
                                                    cityController.text = place
                                                            .administrativeArea ??
                                                        "";
                                                  }
                                                  if (place.country ==
                                                      'Saudi Arabia') {
                                                    cityController.text =
                                                        'Riyadh';
                                                  }
                                                  stateController.text = place
                                                          .administrativeArea ??
                                                      "";
                                                  postalCodeController.text =
                                                      place.postalCode ?? "";
                                                }
                                              },
                                              itemClick: (Prediction
                                                  prediction) async {
                                                // final fullAddress = prediction.description ?? "";
                                                // final parts = fullAddress.split(',');

                                                // // Set Address Line 1 to the first part of the address.
                                                // venueAddress1Controller.text =
                                                //     parts.isNotEmpty ? parts[0].trim() : "";

                                                cityController.selection =
                                                    TextSelection.fromPosition(
                                                  TextPosition(
                                                      offset: cityController
                                                          .text.length),
                                                );
                                              },
                                            ),
                                            SizedBox(
                                              height: 0.5.h,
                                            ),
                                          ],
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
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            CustomWidgets.showCustomDatePicker(
                                              context: Get.context!,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime(2100),
                                              onDateSelected: (date) {
                                                birthDateController.text = date
                                                    .toIso8601String()
                                                    .split('T')[0];
                                                DateTime today = DateTime.now();
                                                int age =
                                                    today.year - date.year;
                                                if (today.month < date.month ||
                                                    (today.month ==
                                                            date.month &&
                                                        today.day < date.day)) {
                                                  age--;
                                                }
                                                ageController.text =
                                                    age.toString();
                                              },
                                            );
                                          },
                                          child: CustomTextField(
                                            enabled: false,
                                            controller: birthDateController,
                                            heading: "Date of Birth",
                                            hintText: "MM/DD/YYYY",
                                            textInputAction:
                                                TextInputAction.next,
                                            // showOptional: !isW2Contractor,
                                          ),
                                        ),
                                      ),
                                      // SizedBox(
                                      //   width: 1.5.h,
                                      // ),
                                      // Expanded(
                                      //     child: CustomTextField(
                                      //   controller: ageController,
                                      //   heading: "Age",
                                      //   hintText: "Age",
                                      //   enabled: false,
                                      //   textInputType: TextInputType.number,
                                      //   // showOptional: !isW2Contractor,
                                      //   textInputAction: TextInputAction.next,
                                      // )),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  CustomTextField(
                                    controller: emergencyContactNameController,
                                    heading: "Emergency Contact Name",
                                    hintText: "Emergency contact name",
                                    textInputAction: TextInputAction.next,
                                    // showOptional: !isW2Contractor,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  CustomTextField(
                                    controller:
                                        emergencyContactNumberController,
                                    heading: "Emergency Contact Number",
                                    textInputType: TextInputType.number,
                                    hintText: "XXX-XXX-XXXX",
                                    textInputAction: TextInputAction.next,
                                    // showOptional: !isW2Contractor,
                                    maxLength: 12,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      PhoneNumberFormatter(),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  // PreferredAirportsInput(
                                  //   googleApiKey:
                                  //       ApiUrls.googleBaseUrl,
                                  //   selectedPlaces:
                                  //       onboardingController.selectedPlaces,
                                  // ),
                                  PreferredAirportsInput(
                                    heading: "Preferred Local Airports",
                                    selectedAirports:
                                        onboardingController.localAirports,
                                  ),
                                  PreferredAirportsInput(
                                    heading: "Additional Airports",
                                    showTooltip: true,
                                    selectedAirports:
                                        onboardingController.additionalAirports,
                                  ),
                                  SizedBox(height: 0.5.h),
                                ],
                              ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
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
                                      const CustomText(
                                        text: "Upload Photo",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: whiteColor,
                                      ),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      Row(
                                        children: [
                                          if (onboardingController
                                                      .getContractorModel
                                                      .value
                                                      .profileImage !=
                                                  null &&
                                              onboardingController
                                                  .getContractorModel
                                                  .value
                                                  .profileImage!
                                                  .isNotEmpty)
                                            SizedBox(
                                                width: 25.w,
                                                height: 4.h,
                                                child: CustomButton(
                                                  onTap: () async {
                                                    final url = Uri.parse(
                                                        onboardingController
                                                            .getContractorModel
                                                            .value
                                                            .profileImage!);
                                                    if (await canLaunchUrl(
                                                        url)) {
                                                      await launchUrl(url,
                                                          mode: LaunchMode
                                                              .externalApplication);
                                                    } else {
                                                      CustomWidgets.errorSnackBar(
                                                          content:
                                                              "Could not open image");
                                                    }
                                                  },
                                                  color: pinkColor,
                                                  title: "VIEW",
                                                  textSize: 9,
                                                )),
                                          if (onboardingController
                                                      .getContractorModel
                                                      .value
                                                      .profileImage !=
                                                  null &&
                                              onboardingController
                                                  .getContractorModel
                                                  .value
                                                  .profileImage!
                                                  .isNotEmpty)
                                            SizedBox(
                                              width: 2.w,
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
                                    ],
                                  ),
                                  /* )*/
                                ],
                              );
                            }))
                          ],
                        ),
                        /*     }),*/
                        if (userModel.userRole == "contractor")
                          SizedBox(
                            height: 2.h,
                          ),
                        if (userModel.userRole == "contractor")
                          Obx(() {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Upload Resume",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: whiteColor,
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 5.h,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: whiteColor),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        alignment: Alignment.centerLeft,
                                        child: CustomText(
                                          text: onboardingController.resumeFile
                                                  .value.path.isNotEmpty
                                              ? onboardingController
                                                  .resumeFile.value.path
                                                  .split('/')
                                                  .last
                                              : (onboardingController
                                                              .getContractorModel
                                                              .value
                                                              .resume !=
                                                          null &&
                                                      onboardingController
                                                          .getContractorModel
                                                          .value
                                                          .resume!
                                                          .isNotEmpty
                                                  ? "Resume Attached"
                                                  : "Upload resume in PDF format only"),
                                          textColor: whiteColor,
                                          maxlines: 1,
                                          textSize: 10,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    if (onboardingController.getContractorModel
                                                .value.resume !=
                                            null &&
                                        onboardingController.getContractorModel
                                            .value.resume!.isNotEmpty)
                                      SizedBox(
                                          width: 25.w,
                                          height: 5.h,
                                          child: CustomButton(
                                            onTap: () async {
                                              final url = Uri.parse(
                                                  onboardingController
                                                      .getContractorModel
                                                      .value
                                                      .resume!);
                                              if (await canLaunchUrl(url)) {
                                                await launchUrl(url,
                                                    mode: LaunchMode
                                                        .externalApplication);
                                              } else {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        "Could not open resume");
                                              }
                                            },
                                            color: pinkColor,
                                            title: "VIEW",
                                            textSize: 9,
                                          )),
                                    if (onboardingController.getContractorModel
                                                .value.resume !=
                                            null &&
                                        onboardingController.getContractorModel
                                            .value.resume!.isNotEmpty)
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                    SizedBox(
                                        width: 25.w,
                                        height: 5.h,
                                        child: CustomButton(
                                          onTap: () {
                                            onboardingController
                                                .pickResumeFile();
                                          },
                                          color: pinkColor,
                                          title: "BROWSE",
                                          textSize: 9,
                                        ))
                                  ],
                                ),
                              ],
                            );
                          }),
                        if (userModel.userRole == "contractor")
                          SizedBox(
                            height: 2.h,
                          ),
                        if (userModel.userRole == "contractor")
                          Obx(() {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Certificate Of Insurance",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: whiteColor,
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 5.h,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: whiteColor),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        alignment: Alignment.centerLeft,
                                        child: CustomText(
                                          text: onboardingController
                                                  .certificateFile
                                                  .value
                                                  .path
                                                  .isNotEmpty
                                              ? onboardingController
                                                  .certificateFile.value.path
                                                  .split('/')
                                                  .last
                                              : (onboardingController
                                                              .getContractorModel
                                                              .value
                                                              .insuranceCertificate !=
                                                          null &&
                                                      onboardingController
                                                          .getContractorModel
                                                          .value
                                                          .insuranceCertificate!
                                                          .isNotEmpty
                                                  ? "Certificate Attached"
                                                  : "Upload certificate in PDF format only"),
                                          textColor: whiteColor,
                                          maxlines: 1,
                                          textSize: 10,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    if (onboardingController.getContractorModel
                                                .value.insuranceCertificate !=
                                            null &&
                                        onboardingController
                                            .getContractorModel
                                            .value
                                            .insuranceCertificate!
                                            .isNotEmpty)
                                      SizedBox(
                                          width: 25.w,
                                          height: 5.h,
                                          child: CustomButton(
                                            onTap: () async {
                                              final url = Uri.parse(
                                                  onboardingController
                                                      .getContractorModel
                                                      .value
                                                      .insuranceCertificate!);
                                              if (await canLaunchUrl(url)) {
                                                await launchUrl(url,
                                                    mode: LaunchMode
                                                        .externalApplication);
                                              } else {
                                                CustomWidgets.errorSnackBar(
                                                    content:
                                                        "Could not open certificate");
                                              }
                                            },
                                            color: pinkColor,
                                            title: "VIEW",
                                            textSize: 9,
                                          )),
                                    if (onboardingController.getContractorModel
                                                .value.insuranceCertificate !=
                                            null &&
                                        onboardingController
                                            .getContractorModel
                                            .value
                                            .insuranceCertificate!
                                            .isNotEmpty)
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                    SizedBox(
                                        width: 25.w,
                                        height: 5.h,
                                        child: CustomButton(
                                          onTap: () {
                                            onboardingController
                                                .pickCertificateFile();
                                          },
                                          color: pinkColor,
                                          title: "BROWSE",
                                          textSize: 9,
                                        ))
                                  ],
                                ),
                              ],
                            );
                          }),

                        SizedBox(
                          height: 2.h,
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
    List<Map<String, dynamic>> preferredAirports =
        onboardingController.localAirports.map((place) {
      return {
        "Id": place.id, // "aiport Id"
        "radius": place.radius, // radius
      };
    }).toList();
    List<Map<String, dynamic>> additionalAirports =
        onboardingController.additionalAirports.map((place) {
      return {
        "Id": place.id, // "aiport Id"
        "radius": place.radius, // radius
      };
    }).toList();
    //admin || coordinator || frelance || superadmin
    if (isFromAdminProfile || isFromFreelanceEC) {
      var map;
      if (isFromFreelanceEC) {
        map = {
          "createdBy": userModel.id,
          "fullName": nameController.text.trim(),
          "mobile": numberController.text.trim().replaceAll("-", ""),
          "email": CustomWidgets.sanitizeEmail(emailController.text),
        };
      } else {
        map = {
          "createdBy": userModel.id,
          "fullName": nameController.text.trim(),
          "mobile": numberController.text.trim().replaceAll("-", ""),
          "email": CustomWidgets.sanitizeEmail(emailController.text),
          "canPositionEdit": false,
        };
      }

      CustomWidgets.showLoader();
      if (userModel.userRole == "coordinator") {
        await DioClient()
            .put("${ApiUrls.updateCoordinator}/${userModel.id ?? ""}", map)
            .then((value) {
          Get.back();
          if (value != null) {
            var response = SingleResponse<UserModel>.fromJson(
              value.data,
              (json) => UserModel.fromJson(json),
            );
            if (response.success ?? false) {
              userModel = response.data ?? UserModel();

              // Update the onboarding controller's user model
              onboardingController.userModel.value = userModel;

              // Clear temporary data
              onboardingController.selectedPlaces.clear();
              onboardingController.imageFile.value = File("");

              // Store updated user data
              Get.find<Storage>().storeUserData(userModel);

              // Force refresh of the user model in onboarding controller
              onboardingController.userModel.refresh();

              Get.back(
                  result: true); // Pass result to indicate successful update
              CustomWidgets.successSnackBar(
                  content: "Profile updated successfully!");
            } else {
              CustomWidgets.errorSnackBar(content: response.message.toString());
            }
          }
        });
      } else if (userModel.userRole == "FreelanceEC") {
        if (onboardingController.imageFile.value.path.isNotEmpty) {
          // formData = Dio.FormData.fromMap
          final fileFormData = Dio.FormData.fromMap({
            "files": [
              await Dio.MultipartFile.fromFile(
                onboardingController.imageFile.value.path,
                filename:
                    onboardingController.imageFile.value.path.split('/').last,
              ),
            ],
          });
          await DioClient()
              .putMultipart(ApiUrls.updateProfileImageFreelanceEc, fileFormData)
              .then((value) {
            if (value != null) {
              final Map<String, dynamic> response = value.data;
              if (response["success"] ?? false) {
                // fileUrl = response["urls"][0] ?? "";
              } else {
                CustomWidgets.errorSnackBar(
                    content: response["message"].toString());
              }
            }
          });
        }
        await DioClient()
            .put("${ApiUrls.updateEcFreelance}?Id=${userModel.id ?? ""}", map)
            .then((value) {
          Get.back();
          if (value != null) {
            var response = SingleResponse<UserModel>.fromJson(
              value.data,
              (json) => UserModel.fromJson(json),
            );
            if (response.success ?? false) {
              userModel = response.data ?? UserModel();

              // Update the onboarding controller's user model
              onboardingController.userModel.value = userModel;

              // Clear temporary data
              onboardingController.selectedPlaces.clear();
              // onboardingController.imageFile.value = File("");

              // Store updated user data
              Get.find<Storage>().storeUserData(userModel);

              // Force refresh of the user model in onboarding controller
              onboardingController.userModel.refresh();

              Get.back(
                  result: true); // Pass result to indicate successful update
              CustomWidgets.successSnackBar(
                  content: "Profile updated successfully!");
            } else {
              CustomWidgets.errorSnackBar(content: response.message.toString());
            }
          }
        });
        await updateUserProfile();
      } else {
        await DioClient()
            .put("${ApiUrls.updateAdminUser}/${userModel.id ?? ""}", map)
            .then((value) {
          Get.back();
          if (value != null) {
            var response = SingleResponse<UserModel>.fromJson(
              value.data,
              (json) => UserModel.fromJson(json),
            );
            if (response.success ?? false) {
              userModel = response.data ?? UserModel();

              // Update the onboarding controller's user model
              onboardingController.userModel.value = userModel;

              // Clear temporary data
              onboardingController.selectedPlaces.clear();
              onboardingController.imageFile.value = File("");

              // Store updated user data
              Get.find<Storage>().storeUserData(userModel);

              // Force refresh of the user model in onboarding controller
              onboardingController.userModel.refresh();

              Get.back(
                  result: true); // Pass result to indicate successful update
              CustomWidgets.successSnackBar(
                  content: "Profile updated successfully!");
            } else {
              CustomWidgets.errorSnackBar(content: response.message.toString());
            }
          }
        });
      }
    } else {
      // contractor
      bool hasImage = onboardingController.imageFile.value.path.isNotEmpty;
      bool hasResume = onboardingController.resumeFile.value.path.isNotEmpty;
      bool hasCertificate =
          onboardingController.certificateFile.value.path.isNotEmpty;

      if (hasImage || hasResume || hasCertificate) {
        CustomWidgets.showLoader();
        Dio.FormData uploadFormData = Dio.FormData.fromMap({
          "userId": userModel.id ?? "",
        });

        if (hasImage) {
          uploadFormData.files.add(MapEntry(
            "profileImage",
            Dio.MultipartFile.fromFileSync(
              onboardingController.imageFile.value.path,
              filename:
                  onboardingController.imageFile.value.path.split('/').last,
            ),
          ));
        }

        if (hasResume) {
          uploadFormData.files.add(MapEntry(
            "resume",
            Dio.MultipartFile.fromFileSync(
              onboardingController.resumeFile.value.path,
              filename:
                  onboardingController.resumeFile.value.path.split('/').last,
            ),
          ));
        }

        if (hasCertificate) {
          uploadFormData.files.add(MapEntry(
            "insuranceCertificate",
            Dio.MultipartFile.fromFileSync(
              onboardingController.certificateFile.value.path,
              filename: onboardingController.certificateFile.value.path
                  .split('/')
                  .last,
            ),
          ));
        }

        await DioClient()
            .patchMultipartApi(
                ApiUrls.uploadProfileImageAndResume, uploadFormData)
            .then((value) {
          CustomWidgets.hideLoader();
          if (value != null && value.statusCode == 200) {
            Get.back();
            // Upload successful
          } else {
            // Handle upload error if needed, but per flow we might continue or return
            CustomWidgets.errorSnackBar(content: "Failed to upload files");
            return;
          }
        });
      }

      Dio.FormData formData = Dio.FormData.fromMap({
        "firstName": nameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "middleName": middleNameController.text.trim(),
        "email": CustomWidgets.sanitizeEmail(emailController.text),
        "mailingAddress": addressController.text.trim(),
        "mobile": numberController.text.trim().replaceAll("-", ""),
        "city": cityController.text.trim(),
        "state": stateController.text.trim(),
        if (userModel.contractorType != null &&
            userModel.contractorType!.isNotEmpty)
          "contractorType": userModel.contractorType,
        "zipCode": postalCodeController.text.trim(),
        "preferredAirportIds": jsonEncode(preferredAirports),
        "additionalAirportIds": jsonEncode(additionalAirports),
        "companyName": companyNameController.text.trim(),
        "einNumber": einNumberController.text.trim(),
        "preferredName": preferredNameController.text.trim(),
        "ownCompany": onboardingController.radioOption.value == 0,
        "workIndividual": onboardingController.radioOption.value == 1,
        "profileId": workerIdAdpController.text.trim(),
        "dateOfBirth": birthDateController.text.trim(),
        "age": ageController.text.trim(),
        "emergencyContactName": emergencyContactNameController.text.trim(),
        "emergencyContactNumber":
            emergencyContactNumberController.text.trim().replaceAll("-", ""),
        "workBookId": workBookIdController.text.trim(),
      });
      log(formData.files.toString());
      CustomWidgets.showLoader();
      await DioClient()
          .putMultipart(
              "${ApiUrls.editPersonalInfo}/${userModel.id ?? ""}", formData)
          .then((value) {
        CustomWidgets.hideLoader();

        if (value != null) {
          var response = SingleResponse<UserModel>.fromJson(
            value.data,
            (json) => UserModel.fromJson(json),
          );
          if (response.success ?? false) {
            userModel = response.data ?? UserModel();
            onboardingController.userModel.value = userModel;
            onboardingController.selectedPlaces.clear();
            onboardingController.imageFile.value = File("");
            onboardingController.resumeFile.value = File("");
            onboardingController.certificateFile.value = File("");
            Get.find<Storage>().storeUserData(userModel);
            Get.put(SubmitContractors())
                .hitGetContractorsById(Id: userModel.id, isFromProfile: true);
            Get.back();
            CustomWidgets.successSnackBar(
                content: "Profile updated successfully!");
          } else {
            CustomWidgets.errorSnackBar(content: response.message.toString());
          }
        }
      });
    }
  }

  Future<void> updateUserProfile() async {
    try {
      String url;
      if ((userModel.userRole ?? "") == "FreelanceEC") {
        url = ApiUrls.getUserProfileFreelanceEc;
      } else {
        url = ApiUrls.getUserProfile;
      }
      final value = await DioClient().get(url);
      if (value != null && value.statusCode == 200) {
        final storage = Get.find<Storage>();
        final existingUser = storage.restoreUserData();
        final newUser = UserModel.fromJson(value.data['data']);

        if (mounted) {
          setState(() {
            userModel = newUser;
          });
        } else {
          userModel = newUser;
        }

        final mergedUser = existingUser.copyWithNonNull(newUser);
        storage.storeUserData(mergedUser);
      }
    } catch (e) {
      // log("Error updating user profile: $e");
    }
  }

  bool validate() {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return false;
    }
    if (lastNameController.text.trim().isEmpty &&
        !isFromAdminProfile &&
        !isFromFreelanceEC) {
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

    // Validate date of birth if provided
    if (birthDateController.text.trim().isNotEmpty) {
      try {
        DateTime birthDate = DateTime.parse(birthDateController.text.trim());
        DateTime today = DateTime.now();
        int age = today.year - birthDate.year;
        if (today.month < birthDate.month ||
            (today.month == birthDate.month && today.day < birthDate.day)) {
          age--;
        }
        if (age < 14) {
          CustomWidgets.errorSnackBar(
              content: "You must be at least 14 years old.");
          return false;
        }
      } catch (e) {
        CustomWidgets.errorSnackBar(content: "Please enter a valid date");
        return false;
      }
    }

    // Validate age if provided
    if (ageController.text.trim().isNotEmpty) {
      int? ageVal = int.tryParse(ageController.text.trim());
      if (ageVal == null || ageVal < 14) {
        CustomWidgets.errorSnackBar(
            content: "You must be at least 14 years old.");
        return false;
      }
    }

    bool isCompanyNameVisible = !(isFromAdminProfile || isFromFreelanceEC) &&
        (userModel.contractorType?.toLowerCase() != "1099") &&
        !((userModel.contractorType?.toLowerCase() == "w2") &&
            !(userModel.isGustoApproved ?? false));
    if (isCompanyNameVisible && companyNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
      return false;
    }
    // if (einNumberController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter ein number");
    //   return false;
    // }
    if (userModel.userRole == "contractor") {
      if (birthDateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter date of birth");
        return false;
      }
      if (ageController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter age");
        return false;
      }
      if (emergencyContactNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(
            content: "Please enter emergency contact name");
        return false;
      }
      if (emergencyContactNumberController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(
            content: "Please enter emergency contact number");
        return false;
      }
      if (emergencyContactNumberController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid emergency contact number");
        return false;
      }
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
