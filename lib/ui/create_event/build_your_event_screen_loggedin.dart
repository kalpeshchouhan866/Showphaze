import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/contact_info_model.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/position_info_data_model.dart';
import '../../network/model/position_info_model.dart';
import '../../widgets/common_heading_client_login.dart';
import '../../widgets/custom_model_dropdown.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/phone_formatter.dart';
import 'dart:math' as math;

class BuildYourEventScreenLoggedin extends StatefulWidget {
  final void Function() onBackTap;
  const BuildYourEventScreenLoggedin({super.key, required this.onBackTap});

  @override
  State<BuildYourEventScreenLoggedin> createState() =>
      _BuildYourEventScreenLoggedinState();
}

class _BuildYourEventScreenLoggedinState
    extends State<BuildYourEventScreenLoggedin> {
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyController = TextEditingController();

  final eventNameController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final venueController = TextEditingController();
  final poNumberController = TextEditingController();
  final venueAddress1Controller = TextEditingController();
  final venueAddress2Controller = TextEditingController();
  final venueCityController = TextEditingController();
  final venueStateController = TextEditingController();
  final venueZipCodeController = TextEditingController();

  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();

  final sessionNameEditController = TextEditingController();
  final sessionStartDateEditController = TextEditingController();
  final sessionEndDateEditController = TextEditingController();
  final sessionPointOfContactEditController = TextEditingController();
  final sessionContactPhoneEditController = TextEditingController();
  final sessionCheckInLocationEditController = TextEditingController();

  final positionStartDateController = TextEditingController();
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final quantityController = TextEditingController();
  final attireController = TextEditingController();
  final additionalCommentController = TextEditingController();

  final positionStartDateEditController = TextEditingController();
  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();

  final pageController = PageController();

  final buildYourEventController = Get.put(BuildYourEventController());

  final onboardingController = Get.put(OnboardingController());

  final bool isCreatingEvent = false;
  final contactInfo = Get.find<Storage>().restoreContactInfo();
  final eventInfo = Get.find<Storage>().restoreEventInfo();
  final sessionInfo = Get.find<Storage>().restoreSessionInfo();
  final positionInfo = Get.find<Storage>().restorePositionInfo();

  @override
  void initState() {
    super.initState();

    nameController.text = contactInfo?.firstName ?? "";
    lastNameController.text = contactInfo?.lastName ?? "";
    emailController.text = contactInfo?.email ?? "";
    numberController.text = contactInfo?.mobile ?? "";
    companyController.text = contactInfo?.company ?? "";

    eventNameController.text = eventInfo?.eventName ?? "";
    startDateController.text =
        CustomWidgets.formattedStringDated(eventInfo?.eventStart ?? "");
    endDateController.text =
        CustomWidgets.formattedStringDated(eventInfo?.eventEnd ?? "");
    venueController.text = eventInfo?.venue ?? "";
    poNumberController.text = eventInfo?.poNumber ?? "";
    venueAddress1Controller.text = eventInfo?.venueAddressLine1 ?? "";
    venueAddress2Controller.text = eventInfo?.venueAddressLine2 ?? "";
    venueCityController.text = eventInfo?.venueCity ?? "";
    venueStateController.text = eventInfo?.venueState ?? "";
    venueZipCodeController.text = eventInfo?.venueZipCode ?? "";

    sessionNameController.text = sessionInfo?.sessionName ?? "";
    sessionStartDateController.text =
        CustomWidgets.formattedStringDated(sessionInfo?.sessionStart ?? "");
    sessionEndDateController.text =
        CustomWidgets.formattedStringDated(sessionInfo?.sessionEnd ?? "");
    sessionPointOfContact.text = sessionInfo?.sessionContactPoint ?? "";
    sessionContactPhoneController.text = sessionInfo?.mobile ?? "";
    sessionCheckInLocation.text = sessionInfo?.sessionLocation ?? "";

    positionStartDateController.text = CustomWidgets.formattedStringDateYy(
        positionInfo?.positionData?.first.startDate ?? "");
    timeInController.text = CustomWidgets.formattedStringTime(
        positionInfo?.positionData?.first.timeIn ?? "");
    timeEndController.text = CustomWidgets.formattedStringTime(
        positionInfo?.positionData?.first.timeOut ?? "");
    quantityController.text =
        positionInfo?.positionData?.first.quantity.toString() ?? "";
    attireController.text = positionInfo?.positionData?.first.attire ?? "";
    additionalCommentController.text =
        positionInfo?.positionData?.first.additionalComments ?? "";

    buildYourEventController.sessionsList.clear();
    buildYourEventController.positionDataList.clear();
    buildYourEventController.sessionIndex.value = 0;
    buildYourEventController.pageIndex.value = 0;
    onboardingController.hitGetPositionsApi();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isSessionInfoFilled()) {
        print('Navigating to page 2');
        if (_isPositionInfoFilled()) {
          print('Navigating to page 3');
          buildYourEventController.hitGetSessionsApi(hideLoader: true);
          buildYourEventController.sessionIndex.value = 1;
          pageController.jumpToPage(2);
        } else {
          buildYourEventController.sessionIndex.value = 2;
          pageController.jumpToPage(2);
        }
      } else if (_isEventInfoFilled()) {
        print('Navigating to page 2');
        pageController.jumpToPage(2);
      } else if (_isContactInfoFilled()) {
        print('Navigating to page 1');
        pageController.jumpToPage(1);
      } else {
        print('Navigating to page 0');
        pageController.jumpToPage(0);
      }
    });
  }

  bool _isContactInfoFilled() {
    // Retrieve contact info from storage

    bool isFilled = contactInfo != null &&
        contactInfo?.firstName != null &&
        contactInfo?.email != null;
    print('Is Contact Info Filled: $isFilled');
    return isFilled;
  }

  bool _isEventInfoFilled() {
    // Retrieve event info from storage
    bool isFilled = eventInfo != null &&
        eventInfo?.eventName != null &&
        eventInfo?.eventStart != null &&
        eventInfo?.eventEnd != null;
    print('Is Event Info Filled: $isFilled');
    return isFilled;
  }

  bool _isSessionInfoFilled() {
    // Retrieve session info from storage
    bool isFilled = sessionInfo != null &&
        sessionInfo?.sessionName != null &&
        sessionInfo?.sessionStart != null;
    print('Is Session Info Filled: $isFilled');
    return isFilled;
  }

  bool _isPositionInfoFilled() {
    // Retrieve session info from storage
    bool isFilled = positionInfo != null &&
        positionInfo?.positionData?.first.positionName != null &&
        positionInfo?.positionData?.first.startDate != null;
    print('Is Session Info Filled: $isFilled');
    return isFilled;
  }

  bool _isAllSessionHasPosition() {
    // Retrieve session info from storage
    bool isFilled = buildYourEventController.sessionsList
        .every((element) => (element.positionsCount ?? 0) > 0);
    log('Is All Session Has Position: $isFilled');
    return isFilled;
  }

  Future<bool> _onWillPop() async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Are you sure?'),
            content: const Text(
                'You can lose your entered data if you click on back.'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Get.find<Storage>().clearCreateEventInfo();
                  Navigator.of(context).pop(true);
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        )) ??
        false;
  }

  ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
          // appBar: CustomWidgets.noAppBar(),
          body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bg_login_options.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTab() ? 40 : 10),
                  child: Column(children: [
                    CommonToolBar(onBackClick: () {
                      widget.onBackTap();
                    }),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 10),
                        decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xffD175B6)),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          children: [
                            StepBar(),
                            SizedBox(
                              height: 1.h,
                            ),
                            // Reset Button
                            InkWell(
                              onTap: () {
                                // clear all data
                                hitReset();
                              },
                              child: Container(
                                alignment: Alignment.centerRight,
                                child: CustomText(
                                  text: "Reset",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        )),
                    SizedBox(
                      height: 2.h,
                    ),
                    Expanded(
                      child: PageView(
                          controller: pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          onPageChanged: (index) {
                            buildYourEventController.pageIndex.value = index;
                          },
                          children: [page1(), page2(), page3(), page4()]),
                    ),
                  ])),
            )),
      )),
    );
  }

  void hitReset() {
    // clear all data
    Get.find<Storage>().clearCreateEventInfo();
    // set page index to 0
    buildYourEventController.pageIndex.value = 0;
    // set session index to 0
    buildYourEventController.sessionIndex.value = 0;
    pageController.jumpToPage(0);
    // clear fields
    nameController.clear();
    lastNameController.clear();
    emailController.clear();
    numberController.clear();
    companyController.clear();
  }

  page1() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                SizedBox(
                  height: 1.h,
                ),
                CustomText(
                  text: "Contact Information",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: nameController,
                  heading: "First Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  heading: "Last Name  ",
                  controller: lastNameController,
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: numberController,
                  heading: "Phone Number",
                  hintText: "(XXX) XXX XXXX",
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLength: 12,
                  maxLines: 1,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    PhoneNumberFormatter(),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: emailController,
                  heading: "Email",
                  hintText: "abc@xyz.com",
                  textInputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: companyController,
                  heading: "Company Name",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 5.h,
          ),
          Padding(
            padding: isCreatingEvent
                ? const EdgeInsets.symmetric(horizontal: 0)
                : const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                isCreatingEvent
                    ? const SizedBox.shrink()
                    : Expanded(
                        child: CustomButton(
                          onTap: () {
                            widget.onBackTap();
                          },
                          color: whiteColor,
                          title: 'Back',
                          textColor: pinkColor,
                        ),
                      ),
                SizedBox(
                  width: isCreatingEvent ? 0.w : 4.w,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      hitAddContactInfoApi();
                    },
                    child: SizedBox(
                        height: 5.5.h,
                        child: Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: Center(
                            child: CustomText(
                              text: "Next",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
        ],
      ),
    );
  }

  hitAddContactInfoApi() async {
    if (nameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return;
    }
    if (lastNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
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
    if (numberController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }
    if (numberController.text.length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return false;
    }
    if (companyController.text.trim().isEmpty &&
        (nameController.text.trim().isEmpty ||
            lastNameController.text.trim().isEmpty)) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
      return false;
    }
    var map = {
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "mobile": numberController.text.trim(),
      "email": emailController.text.trim(),
      "company": companyController.text.trim()
    };
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addContactInformation, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<ContactInfoModel>.fromJson(
          value.data,
          (json) => ContactInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          ContactInfoModel contactInfoModel =
              response.data ?? ContactInfoModel();
          buildYourEventController.contactInfoModel.value = contactInfoModel;
          // Store data in GetStorage
          Get.find<Storage>().storeContactInfo(contactInfoModel);
          pageController.jumpToPage(1);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  page2() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 0.5.h,
                ),
                Center(
                  child: CustomText(
                    text: "Event Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                CustomTextField(
                  controller: eventNameController,
                  heading: "Event Name",
                  hintText: "Type here...",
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
                          _selectDate(context, true);
                        },
                        child: CustomTextField(
                          heading: "Event Start  ",
                          controller: startDateController,
                          hintText: "Type here...",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          _selectDate(context, false);
                        },
                        child: CustomTextField(
                          heading: "Event End ",
                          controller: endDateController,
                          hintText: "Type here...",
                          suffixIcon: 'assets/images/ic_calender.png',
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: venueController,
                  heading: "Venue",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: poNumberController,
                  heading: "PO Number",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Text(
                  "Venue Address Line 1",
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
                  textEditingController: venueAddress1Controller,
                  googleAPIKey: "AIzaSyAPQhuPckap8IecTrmVKovVLvOU_KIEU2I",
                  inputDecoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Type here...",
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: isTab() ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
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
                  getPlaceDetailWithLatLng: (Prediction prediction) async {
                    print("placeDetails$prediction");
                    buildYourEventController.lat.value = prediction.lat ?? "";
                    buildYourEventController.long.value = prediction.lng ?? "";
                    List<Placemark> p = await placemarkFromCoordinates(
                        double.parse(buildYourEventController.lat.value),
                        double.parse(buildYourEventController.long.value));

                    if (p.isNotEmpty) {
                      Placemark place = p[0];
                      venueCityController.text =
                          place.locality ?? place.administrativeArea ?? "";
                      if (place.country == 'Saudi Arabia') {
                        venueCityController.text = 'Riyadh';
                      }
                      venueStateController.text =
                          place.administrativeArea ?? "";
                      venueZipCodeController.text = place.postalCode ?? "";
                    }
                  },
                  itemClick: (Prediction prediction) async {
                    venueAddress1Controller.text = prediction.description ?? "";
                    venueAddress1Controller.selection =
                        TextSelection.fromPosition(TextPosition(
                            offset: (prediction.description ?? "").length));
                  },
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: venueAddress2Controller,
                  heading: "Venue Address Line 2",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: venueCityController,
                  heading: "Venue City",
                  hintText: "Type here...",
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
                        heading: "Venue State ",
                        controller: venueStateController,
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    Expanded(
                      child: CustomTextField(
                        heading: "Venue Zip Code",
                        controller: venueZipCodeController,
                        hintText: "Type here...",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.done,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 3.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      pageController.jumpToPage(0);
                    },
                    color: whiteColor,
                    title: 'Back',
                    textColor: pinkColor,
                  ),
                ),
                SizedBox(
                  width: 4.w,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      hitAddEventApi();
                    },
                    child: SizedBox(
                      height: 5.5.h,
                      child: Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image:
                                AssetImage("assets/images/ic_gredient_btn.png"),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: Center(
                          child: CustomText(
                            text: "Next",
                            textColor: whiteColor,
                            textSize: 12,
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 2.h,
          ),
        ],
      ),
    );
  }

  DateTime selectedDate = DateTime.now();
  DateTime endDate = DateTime.now();

  Future<void> _selectDate(BuildContext context, bool fromDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(3000));
    if (picked != null && picked != selectedDate) {
      setState(() {
        if (fromDate) {
          selectedDate = picked;
          startDateController.text =
              CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
        } else {
          endDate = picked;
          endDateController.text =
              CustomWidgets.formattedStringDate(endDate.toIso8601String());
        }
      });
    }
  }

  hitAddEventApi() async {
    if (eventNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter event name");
      return;
    }
    if (startDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (endDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (venueController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue");
      return;
    }
    if (venueAddress1Controller.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
      return;
    }
    if (venueCityController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue city");
      return;
    }
    if (venueStateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue state");
      return;
    }
    if (venueZipCodeController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(startDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd')
        .format(DateFormat('MM/dd/yyyy').parse(endDateController.text.trim()));

    final contactInfo = Get.find<Storage>().restoreContactInfo();

    var map = {
      "contactInformationId":
          buildYourEventController.contactInfoModel.value.sId ??
              contactInfo?.sId ??
              "",
      "eventName": eventNameController.text.trim(),
      "eventStart": startDate,
      "eventEnd": endDate,
      "venue": venueController.text.trim(),
      "venueAddressLine1": venueAddress1Controller.text.trim(),
      "venueCity": venueCityController.text.trim(),
      "venueState": venueStateController.text.trim(),
      "venueZipCode": venueZipCodeController.text.trim(),
      "location": {
        "latitude": buildYourEventController.lat.value,
        "longitude": buildYourEventController.long.value
      }
    };

    if ((userModel.id ?? "").isNotEmpty) {
      map["userId"] = userModel.id ?? "";
    }
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }
    if (venueAddress2Controller.text.trim().isNotEmpty) {
      map["venueAddressLine2"] = venueAddress2Controller.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addEvent, map).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventInfoModel eventInfoModel = response.data ?? EventInfoModel();
          buildYourEventController.eventInfoModel.value = eventInfoModel;
          Get.find<Storage>().storeEventInfo(eventInfoModel);
          pageController.jumpToPage(2);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  page3() {
    return Obx(() {
      return SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: [
            buildYourEventController.sessionIndex.value == 0
                ? addSessionWidget()
                : buildYourEventController.sessionIndex.value == 1
                    ? viewAllSessionWidget()
                    : buildYourEventController.sessionIndex.value == 2
                        ? addPositionWidget()
                        : buildYourEventController.sessionIndex.value == 3
                            ? viewAllPositionsWidget()
                            : buildYourEventController.sessionIndex.value == 4
                                ? viewAllPositionsForSessionWidget()
                                : Container(),
            SizedBox(
              height: 1.h,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        pageController.jumpToPage(1);
                      },
                      color: whiteColor,
                      title: 'Back',
                      textColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (buildYourEventController.sessionsList.isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please add session first to continue");
                          return;
                        }
                        pageController.jumpToPage(3);
                      },
                      child: SizedBox(
                        height: 5.5.h,
                        child: Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: Center(
                            child: CustomText(
                              text: "Next",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            )
          ],
        ),
      );
    });
  }

  addSessionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              CustomText(
                text: "Sessions",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Row(
                children: [
                  buildYourEventController.sessionsList.isEmpty
                      ? Container()
                      : Expanded(
                          child: CustomButton(
                          onTap: () async {
                            await buildYourEventController.hitGetSessionsApi();
                            buildYourEventController.sessionIndex.value = 1;
                          },
                          color: pinkColor,
                          textSize: 10,
                          title: 'View All Sessions',
                        )),
                  SizedBox(
                    width:
                        buildYourEventController.sessionsList.isEmpty ? 0 : 3.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                    onTap: () {
                      hitSkipSessionApi();
                    },
                    textSize: 10,
                    title: 'Skip Sessions',
                  ))
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: sessionNameController,
                heading: "Session name",
                hintText: "Type here...",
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
                        _selectDateSession(context, true);
                      },
                      child: CustomTextField(
                        heading: "Session Start  ",
                        controller: sessionStartDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        _selectDateSession(context, false);
                      },
                      child: CustomTextField(
                        heading: "Session End ",
                        controller: sessionEndDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionPointOfContact,
                heading: "Session Point Of Contact",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLines: 1,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionContactPhoneController,
                heading: "Contact Phone",
                hintText: "Optional",
                textInputType: TextInputType.number,
                textInputAction: TextInputAction.next,
                maxLength: 12,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  PhoneNumberFormatter(),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionCheckInLocation,
                heading: "Session Check-In Location",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 2.h,
              ),
              SizedBox(
                width: 50.w,
                child: Center(
                  child: CustomButton(
                    onTap: () {
                      hitAddSessionApi();
                    },
                    color: pinkColor,
                    title: 'Continue',
                    textColor: whiteColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 4.h,
        ),
        SizedBox(
          height: 1.h,
        )
      ],
    );
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();

  Future<void> _selectDateSession(BuildContext context, bool fromDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate.isBefore(DateTime.now())
            ? DateTime.now()
            : selectedDate,
        firstDate: selectedDate,
        lastDate: endDate);
    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          sessionStartDateController.text = CustomWidgets.formattedStringDate(
              selectedDateSession.toIso8601String());
        } else {
          selectedDateSessionEnd = picked;
          sessionEndDateController.text = CustomWidgets.formattedStringDate(
              selectedDateSessionEnd.toIso8601String());
        }
      });
    }
  }

  hitAddSessionApi() async {
    if (sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneController.text.trim().isNotEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please enter contact phone");
      //   return;
      // }
      if (sessionContactPhoneController.text.length < 10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionEndDateController.text.trim()));

    var map = {
      "eventId": buildYourEventController.eventInfoModel.value.sId ??
          eventInfo?.sId ??
          "",
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim(),
      "sessionLocation": sessionCheckInLocation.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          buildYourEventController.hitGetSessionsApi();
          SessionInfoModel sessionInfoModel =
              response.data ?? SessionInfoModel();
          Get.find<Storage>().storeSessionInfo(sessionInfoModel);
          buildYourEventController.sessionInfoModel.value = sessionInfoModel;
          buildYourEventController.sessionIndex.value = 2;
          scrollController.jumpTo(scrollController.position.minScrollExtent);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitSkipSessionApi() async {
    var map = {
      "eventId": buildYourEventController.eventInfoModel.value.sId ??
          eventInfo?.sId ??
          "",
      "eventName":
          buildYourEventController.eventInfoModel.value.eventName ?? "",
      "eventStart":
          buildYourEventController.eventInfoModel.value.eventStart ?? "",
      "eventEnd": buildYourEventController.eventInfoModel.value.eventEnd ?? "",
      "venue": buildYourEventController.eventInfoModel.value.venue ?? "",
      "firstName":
          buildYourEventController.contactInfoModel.value.firstName ?? "",
      "lastName":
          buildYourEventController.contactInfoModel.value.lastName ?? "",
      "mobile": buildYourEventController.contactInfoModel.value.mobile ?? "",
    };

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSkippedSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          buildYourEventController.hitGetSessionsApi();
          SessionInfoModel sessionInfoModel =
              response.data ?? SessionInfoModel();
          Get.find<Storage>().storeSessionInfo(sessionInfoModel);
          buildYourEventController.sessionInfoModel.value = sessionInfoModel;
          buildYourEventController.sessionIndex.value = 2;
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  viewAllSessionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  Center(
                    child: CustomText(
                      text: "Sessions",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 0;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                height: 52.h,
                child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: buildYourEventController.sessionsList.length,
                    itemBuilder: (context, index) {
                      SessionInfoModel model =
                          buildYourEventController.sessionsList[index];
                      int positionCount = 0;

                      for (SessionPosition position in model.position ?? []) {
                        positionCount += (position.positionData ?? []).length;
                      }

                      return InkWell(
                        onTap: () {
                          buildYourEventController.sessionInfoModel.value =
                              model;
                          buildYourEventController.positionDataList.clear();
                          for (SessionPosition position
                              in model.position ?? []) {
                            buildYourEventController.positionDataList
                                .addAll(position.positionData ?? []);
                          }
                          buildYourEventController.sessionIndex.value = 4;
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: CustomText(
                                      text: model.sessionName ?? "",
                                      textColor: whiteColor,
                                      textSize: 13,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_star.png"),
                                      height: 2.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  CustomText(
                                    text: "$positionCount Positions",
                                    textColor: pinkColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomText(
                                text:
                                    "Start from ${model.sessionStart ?? ""} - Ends at ${model.sessionEnd ?? ""}",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      _showEditSessionDialog(model);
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
                                      _showDeleteSessionDialog(model, index);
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
                      );
                    }),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Center(
                child: SizedBox(
                  width: 50.w,
                  child: CustomButton(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 0;
                      sessionNameController.text = "";
                      sessionStartDateController.text = "";
                      sessionEndDateController.text = "";
                      sessionPointOfContact.text = "";
                      sessionContactPhoneController.text = "";
                      sessionCheckInLocation.text = "";
                    },
                    color: pinkColor,
                    title: 'Add New Session',
                    textColor: whiteColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 4.h,
        ),
      ],
    );
  }

  void _showEditSessionDialog(SessionInfoModel model) {
    sessionNameEditController.text =
        model.sessionName ?? sessionInfo?.sessionName ?? "";
    sessionStartDateEditController.text = CustomWidgets.formattedStringDateYy(
        model.sessionStart ?? sessionInfo?.sessionStart ?? "");
    sessionEndDateEditController.text = CustomWidgets.formattedStringDateYy(
        model.sessionEnd ?? sessionInfo?.sessionEnd ?? "");
    sessionPointOfContactEditController.text =
        model.sessionContactPoint ?? sessionInfo?.sessionContactPoint ?? "";
    sessionContactPhoneEditController.text =
        model.mobile ?? sessionInfo?.mobile ?? "";
    sessionCheckInLocationEditController.text =
        model.sessionLocation ?? sessionInfo?.sessionLocation ?? "";

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 66.h,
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
                    text: "Edit Session",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                CustomTextField(
                  controller: sessionNameEditController,
                  hintText: "Type here",
                  heading: "Session name",
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: InkWell(
                      onTap: () {
                        _selectDateEditSession(context, true);
                      },
                      child: CustomTextField(
                          enabled: false,
                          controller: sessionStartDateEditController,
                          heading: "Session Start",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png"),
                    )),
                    SizedBox(
                      width: 3.w,
                    ),
                    Expanded(
                        child: InkWell(
                      onTap: () {
                        _selectDateEditSession(context, false);
                      },
                      child: CustomTextField(
                          enabled: false,
                          controller: sessionEndDateEditController,
                          heading: "Session End",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png"),
                    )),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionPointOfContactEditController,
                  heading: "Session Point Of Contact",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionContactPhoneEditController,
                  heading: "Contact Phone",
                  hintText: "Type here",
                  textInputAction: TextInputAction.next,
                  maxLength: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                CustomTextField(
                  controller: sessionCheckInLocationEditController,
                  heading: "Session Check-In Location",
                  hintText: "Type here",
                  textInputAction: TextInputAction.done,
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
                            hitUpdateSessionApi(model);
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

  void _showDeleteSessionDialog(SessionInfoModel model, int index) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 23.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this session?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            Get.back();
                            // CustomWidgets.showLoader();
                            // await DioClient().patch(
                            //     "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                            //     {}).then((value) async {
                            //   Get.back();
                            //   if (value != null) {
                            //     if (value.statusCode == 200) {
                            //       buildYourEventController.sessionsList
                            //           .removeAt(index);
                            //       buildYourEventController.sessionsList
                            //           .refresh();
                            //       buildYourEventController.hitGetSessionsApi(
                            //           hideLoader: true);
                            //     }
                            //   }
                            // });
                            // ask for password
                            _showPasswordDialog(model, index);
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdatePositionDialog(PositionInfoDataModel model, int index) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");
    timeInEditController.text =
        CustomWidgets.formattedStringTime(model.timeIn ?? "");
    timeEndEditController.text =
        CustomWidgets.formattedStringTime(model.timeOut ?? "");
    quantityEditController.text = (model.quantity ?? 0).toString();
    buildYourEventController.complexityEdit.value = model.complexity ?? "";

    print(model.selectOption ?? "");

    if ((model.selectOption ?? "").contains("lunch") ||
        (model.selectOption ?? "").contains("Lunch")) {
      buildYourEventController.radioOptionEdit.value = 0;
    } else {
      buildYourEventController.radioOptionEdit.value = 1;
    }
    buildYourEventController.attireEdit.value = model.attire ?? "";
    additionalEditCommentController.text = model.additionalComments ?? "";

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Obx(() {
          return Container(
            width: double.infinity,
            height: 80.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Center(
                      child: CustomText(
                        text: "Update Position",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: AbsorbPointer(
                        absorbing: true,
                        child: CustomSearchableDropdown(
                          items: onboardingController.positionsList,
                          selectedPositionModel:
                              Positions(positionName: model.positionName ?? ""),
                          onChanged: (value) {
                            buildYourEventController.positionData.value = value;
                          },
                          isDisableText: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    InkWell(
                      onTap: () {
                        _selectDatePositionEdit(context, true);
                      },
                      child: CustomTextField(
                        heading: "Start Date  ",
                        controller: positionStartDateEditController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, true);
                          },
                          child: CustomTextField(
                              controller: timeInEditController,
                              enabled: false,
                              heading: "Time In ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, false);
                          },
                          child: CustomTextField(
                              controller: timeEndEditController,
                              heading: "Time End ",
                              enabled: false,
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: CustomTextField(
                          controller: quantityEditController,
                          heading: "Quantity",
                          textInputType: TextInputType.number,
                          hintText: "0",
                          enabled: false,
                          isDisableText: true,
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: CustomDropdownButton(
                          items: const ["None", "Low", "Medium", "High"],
                          onChanged: (value) {
                            buildYourEventController.complexityEdit.value =
                                value ?? "";
                          },
                          heading: "Complexity",
                          selectedValue:
                              buildYourEventController.complexityEdit.value,
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomText(
                      text: "Select An Option",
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
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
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
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  0
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  Lunch Provided",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          0
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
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
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  1
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  1 Hour Walkaway",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          1
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomDropdownButton(
                      items: const [
                        "Blacks (Shorts OK)",
                        "Tech Blacks",
                        "Dress Blacks",
                        "Show Blacks"
                      ],
                      onChanged: (value) {
                        buildYourEventController.attireEdit.value = value ?? "";
                      },
                      heading: "Attire",
                      selectedValue: buildYourEventController.attireEdit.value,
                      suggestion: 'Select Attire',
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: additionalEditCommentController,
                      heading: "Additional Comment",
                      hintText: "Type here...",
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                              onTap: () {
                                Get.back();
                                hitUpdatePositionApi(model, model.sId ?? "",
                                    model.positionName ?? "", index);
                              },
                              color: pinkColor,
                              title: "Update Position"),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                              },
                              title: "Cancel"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  hitUpdatePositionApi(PositionInfoDataModel model, String positionId,
      String positionName, int index) async {
    /// On Update Time this should be not required.
    /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      print("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }*/
    if (positionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (timeInEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time in");
      return;
    }
    if (timeEndEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time end");
      return;
    }
    if (quantityEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter quantity");
      return;
    }
    // if (additionalEditCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }

    String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(positionStartDateEditController.text.trim()));
    String timeIn = CustomWidgets.combineDateAndTime(
        startDate, timeInEditController.text.toString());
    String timeOut = CustomWidgets.combineDateAndTime(
        startDate, timeEndEditController.text.toString());

    var map = {
      "id": model.sId ?? "",
      "positionId": model.positionId ?? "",
      "positionName": model.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityEditController.text.trim()),
      "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOptionEdit.value == 0
          ? "lunch provided"
          : "1 hour walk away",
      "additionalComments": additionalEditCommentController.text.trim(),
      "attire": buildYourEventController.attireEdit.value
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updatePosition}/${buildYourEventController.sessionInfoModel.value.sId}",
            map)
        .then((value) async {
      Get.back();
      if (value != null) {
        CustomWidgets.successSnackBar(content: "Position updated");
        model.positionName = model.positionName;
        model.startDate = positionStartDateEditController.text.trim();
        model.timeIn = timeInEditController.text.trim();
        model.timeOut = timeEndEditController.text.trim();
        model.quantity = int.parse(quantityEditController.text.trim());
        model.complexity = buildYourEventController.complexityEdit.value;
        model.selectOption = buildYourEventController.radioOptionEdit.value == 0
            ? "Lunch Provided"
            : "1 Hour Walkaway";
        model.additionalComments = additionalEditCommentController.text.trim();
        model.attire = buildYourEventController.attireEdit.value;
        buildYourEventController.positionDataList[index] = model;
        buildYourEventController.positionDataList.refresh();
        buildYourEventController.attireEdit.value = "";
        buildYourEventController.hitGetSessionsApi(hideLoader: true);
      }
    });
  }

  void _showDeletePositionDialog(PositionInfoDataModel model, int index) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this position?",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                textSize: 12,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            Get.back();
                            CustomWidgets.showLoader();
                            await DioClient().patch(
                                "${ApiUrls.deletePosition}?sessionId=${buildYourEventController.sessionInfoModel.value.sId}&id=${model.sId ?? ""}",
                                {}).then((value) async {
                              Get.back();
                              if (value != null) {
                                buildYourEventController.positionDataList
                                    .removeAt(index);
                                buildYourEventController.positionDataList
                                    .refresh();
                                buildYourEventController.hitGetSessionsApi(
                                    hideLoader: true);
                              }
                            });
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  DateTime selectedDateEditSession = DateTime.now();

  Future<void> _selectDateEditSession(
      BuildContext context, bool fromDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: selectedDate,
        lastDate: endDate);
    if (picked != null && picked != selectedDateEditSession) {
      setState(() {
        selectedDateEditSession = picked;
        if (fromDate) {
          sessionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        } else {
          sessionEndDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        }
      });
    }
  }

  viewAllPositionsForSessionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: CustomText(
                          text: buildYourEventController
                                  .sessionInfoModel.value.sessionName ??
                              "",
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 14,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 1;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomText(
                text: "Positions",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              buildYourEventController.positionDataList.isEmpty
                  ? CustomText(
                      text: "No positions added yet",
                      textColor: whiteColor,
                      textSize: 12,
                    )
                  : ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount:
                          buildYourEventController.positionDataList.isNotEmpty
                              ? buildYourEventController.positionDataList.length
                              : positionInfo?.positionData?.length,
                      itemBuilder: (context, index) {
                        PositionInfoDataModel model =
                            buildYourEventController.positionDataList[index];
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                              border: Border.all(color: whiteColor),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  bool isExpand = model.isExpand ?? false;
                                  isExpand = !isExpand;
                                  model.isExpand = isExpand;
                                  buildYourEventController.positionDataList
                                      .refresh();
                                },
                                child: Row(
                                  children: [
                                    Expanded(
                                        child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: model.positionName ?? "",
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              "${model.startDate ?? ""} ${CustomWidgets.formattedStringTime((model.timeIn ?? ""))} - ${CustomWidgets.formattedStringTime((model.timeOut ?? ""))}",
                                          textColor: whiteColor,
                                          textSize: 8,
                                        )
                                      ],
                                    )),
                                    Expanded(
                                        child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Column(
                                          children: [
                                            Row(
                                              children: [
                                                CustomText(
                                                  text: "Info: ",
                                                  textColor:
                                                      whiteColor.withAlpha(90),
                                                  textSize: 8,
                                                ),
                                                CustomText(
                                                  text:
                                                      model.selectOption ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                )
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                CustomText(
                                                  text: "Quantity: ",
                                                  textColor:
                                                      whiteColor.withAlpha(90),
                                                  textSize: 8,
                                                ),
                                                CustomText(
                                                  text:
                                                      "${model.quantity ?? 0} Seats",
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          width: 2.w,
                                        ),
                                        Transform.rotate(
                                          angle: (model.isExpand ?? false)
                                              ? -80 * math.pi / 80
                                              : 0,
                                          child: Image(
                                            image: const AssetImage(
                                                'assets/images/ic_arrow_down.png'),
                                            height: 3.h,
                                          ),
                                        )
                                      ],
                                    )),
                                  ],
                                ),
                              ),
                              Visibility(
                                  visible: model.isExpand ?? false,
                                  child: Column(
                                    children: [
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
                                                  text: "Date Start: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: CustomWidgets
                                                      .formattedStringDateYy(
                                                          model.startDate ??
                                                              ""),
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    for (Positions position
                                                        in onboardingController
                                                            .positionsList) {
                                                      if (position.sId ==
                                                          model.positionId) {
                                                        buildYourEventController
                                                            .positionData
                                                            .value = position;
                                                      }
                                                    }
                                                    _showUpdatePositionDialog(
                                                        model, index);
                                                  },
                                                  child: Image(
                                                    image: const AssetImage(
                                                        "assets/images/ic_edit_admin.png"),
                                                    height: 3.h,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 2.w,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    _showDeletePositionDialog(
                                                        model, index);
                                                  },
                                                  child: Image(
                                                    image: const AssetImage(
                                                        "assets/images/ic_delete_admin.png"),
                                                    height: 3.h,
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
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Time In: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: CustomWidgets
                                                      .formattedStringTime(
                                                          (model.timeIn ?? "")),
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Time Out: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: CustomWidgets
                                                      .formattedStringTime(
                                                          (model.timeOut ??
                                                              "")),
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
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
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Complexity: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: model.complexity ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Attire: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: model.attire ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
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
                                      Row(
                                        children: [
                                          CustomText(
                                            text: "Info: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          CustomText(
                                            text: model.selectOption ?? "",
                                            textColor: whiteColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomText(
                                            text: "Comment: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text: model.additionalComments ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ))
                            ],
                          ),
                        );
                      }),
              SizedBox(
                height: 2.h,
              ),
              Center(
                child: SizedBox(
                  width: 25.h,
                  child: CustomButton(
                      onTap: () {
                        buildYourEventController.sessionIndex.value = 2;
                      },
                      color: pinkColor,
                      title: "Add Position"),
                ),
              )
            ],
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
      ],
    );
  }

  hitUpdateSessionApi(SessionInfoModel model) async {
    if (sessionNameEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContactEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
      if (sessionContactPhoneEditController.text.length < 10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }

    String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "mobile": sessionContactPhoneEditController.text.trim(),
      "sessionLocation": sessionCheckInLocationEditController.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          buildYourEventController.hitGetSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  addPositionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Center(
                          child: CustomText(
                            text: "Sessions",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          ),
                        ),
                        Container(
                          color: pinkColor,
                          height: 3.h,
                          width: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        Flexible(
                          child: Column(
                            children: [
                              CustomText(
                                text: buildYourEventController
                                        .sessionInfoModel.value.sessionName ??
                                    "",
                                fontWeight: FontWeight.w300,
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 1;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                width: double.infinity,
                child: CustomSearchableDropdown(
                  items: onboardingController.positionsList,
                  onChanged: (value) {
                    buildYourEventController.positionData.value = value;
                  },
                ),
              ),
              SizedBox(
                height: 0.5.h,
              ),
              InkWell(
                onTap: () {
                  _selectDatePosition(context, true);
                },
                child: CustomTextField(
                  heading: "Start Date  ",
                  controller: positionStartDateController,
                  hintText: "Type here...",
                  suffixIcon: 'assets/images/ic_calender.png',
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  enabled: false,
                ),
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      _selectTime(context, true);
                    },
                    child: CustomTextField(
                        controller: timeInController,
                        enabled: false,
                        heading: "Time In ",
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png"),
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: InkWell(
                    onTap: () {
                      _selectTime(context, false);
                    },
                    child: CustomTextField(
                        controller: timeEndController,
                        heading: "Time End ",
                        enabled: false,
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png"),
                  )),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                    controller: quantityController,
                    heading: "Quantity",
                    textInputType: TextInputType.number,
                    hintText: "0",
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomDropdownButton(
                    items: const ["None", "Low", "Medium", "High"],
                    onChanged: (value) {
                      buildYourEventController.complexity.value = value ?? "";
                    },
                    heading: "Complexity",
                    selectedValue: buildYourEventController.complexity.value,
                  )),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomText(
                text: "Select An Option",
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
                    child: InkWell(
                      onTap: () {
                        buildYourEventController.radioOption.value = 0;
                      },
                      child: Row(
                        children: [
                          Container(
                              height: 2.2.h,
                              width: 2.2.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: whiteColor, width: 1.5)),
                              child: Container(
                                height: 2.h,
                                width: 2.h,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: buildYourEventController
                                                .radioOption.value ==
                                            0
                                        ? pinkColor
                                        : Colors.transparent),
                              )),
                          CustomText(
                            text: "  Lunch Provided",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor:
                                buildYourEventController.radioOption.value == 0
                                    ? pinkColor
                                    : whiteColor,
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        buildYourEventController.radioOption.value = 1;
                      },
                      child: Row(
                        children: [
                          Container(
                              height: 2.2.h,
                              width: 2.2.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: whiteColor, width: 1.5)),
                              child: Container(
                                height: 2.h,
                                width: 2.h,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: buildYourEventController
                                                .radioOption.value ==
                                            1
                                        ? pinkColor
                                        : Colors.transparent),
                              )),
                          CustomText(
                            text: "  1 Hour Walkaway",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor:
                                buildYourEventController.radioOption.value == 1
                                    ? pinkColor
                                    : whiteColor,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomDropdownButton(
                items: const [
                  "Blacks (Shorts OK)",
                  "Tech Blacks",
                  "Dress Blacks",
                  "Show Blacks"
                ],
                onChanged: (value) {
                  buildYourEventController.attire.value = value ?? "";
                },
                heading: "Attire",
                selectedValue: buildYourEventController.attire.value,
                suggestion: 'Select Attire',
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: additionalCommentController,
                heading: "Additional Comment",
                hintText: "Type here...",
                textInputAction: TextInputAction.next,
                maxLength: 100,
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                height: 5.h,
                child: Row(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          const Image(
                            image: AssetImage("assets/images/bg_build_btn.png"),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: InkWell(
                                onTap: () {
                                  hitAddPositionApi();
                                },
                                child: CustomText(
                                  text: "Add Position",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 3.w,
                    ),
                    Expanded(
                      child: CustomStrokeBtn(
                        onTap: () {
                          buildYourEventController.sessionIndex.value = 3;
                        },
                        title: 'View All Positions',
                        textSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              // Center(
              //   child: SizedBox(
              //     width: 50.w,
              //     height: 5.h,
              //     child: CustomButton(
              //       onTap: () async {
              //         await buildYourEventController
              //             .hitGetSessionsApi();
              //         buildYourEventController
              //             .sessionIndex.value = 1;
              //       },
              //       color: pinkColor,
              //       title: 'Continue',
              //     ),
              //   ),
              // )
            ],
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
      ],
    );
  }

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePosition(BuildContext context, bool fromDate) async {
    DateTime now = DateTime.now();
    // session start date
    DateTime sessionstart = DateTime.parse(
        buildYourEventController.sessionInfoModel.value.sessionStart ?? "");
    // session end date
    DateTime sessionend = DateTime.parse(
        buildYourEventController.sessionInfoModel.value.sessionEnd ?? "");
    DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: sessionstart,
      lastDate: sessionend,
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate) {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        } else {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        }
      });
    }
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(
      BuildContext context, bool fromDate) async {
    DateTime now = DateTime.now();
// session start date
    DateTime sessionstart = DateTime.parse(
        buildYourEventController.sessionInfoModel.value.sessionStart ?? "");
    // session end date
    DateTime sessionend = DateTime.parse(
        buildYourEventController.sessionInfoModel.value.sessionEnd ?? "");
    DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: sessionstart,
      lastDate: sessionend,
    );

    if (picked != null && picked != selectedDatePositionEdit) {
      setState(() {
        selectedDatePositionEdit = picked;
        if (fromDate) {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        } else {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        }
      });
    }
  }

  TimeOfDay selectedTime = TimeOfDay.now();

  Future<void> _selectTime(BuildContext context, bool isFromIn) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;

        if (isFromIn) {
          timeInController.text = _formatTimeOfDay(selectedTime);
        } else {
          timeEndController.text = _formatTimeOfDay(selectedTime);
        }
      });
    }
  }

  TimeOfDay selectedTimeEdit = TimeOfDay.now();

  Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTimeEdit,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });
    if (pickedTime != null) {
      setState(() {
        selectedTimeEdit = pickedTime;

        if (isFromIn) {
          timeInEditController.text = _formatTimeOfDay(selectedTimeEdit);
        } else {
          timeEndEditController.text = _formatTimeOfDay(selectedTimeEdit);
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  hitAddPositionApi() async {
    if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }
    if (positionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (timeInController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time in");
      return;
    }
    if (timeEndController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time end");
      return;
    }
    if (quantityController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter quantity");
      return;
    }
    // if (additionalCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }
    String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(positionStartDateController.text.trim()));
    String timeIn = CustomWidgets.combineDateAndTime(
        startDate, timeInController.text.toString());
    String timeOut = CustomWidgets.combineDateAndTime(
        startDate, timeEndController.text.toString());

    var map = {
      "positionId": buildYourEventController.positionData.value.sId ?? "",
      "positionName":
          buildYourEventController.positionData.value.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityController.text.trim()),
      "complexity": buildYourEventController.complexity.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOption.value == 0
          ? "lunch provided"
          : "1 hour walk away",
      "additionalComments": additionalCommentController.text.trim(),
      "attire": buildYourEventController.attire.value
    };

    CustomWidgets.showLoader();

    await DioClient()
        .put(
            "${ApiUrls.addPosition}/${buildYourEventController.sessionInfoModel.value.sId ?? eventInfo?.sId}",
            map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if ((response.message ?? "") == "Positions added successfully") {
          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");

          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          for (Position positionData
              in (response.data?.session?.position ?? [])) {
            buildYourEventController.positionDataList
                .addAll(positionData.positionData ?? []);
            // Store data in GetStorage
            Get.find<Storage>().storePositionInfo(positionData);
          }

          buildYourEventController.sessionIndex.value = 3;
          buildYourEventController.hitGetSessionsApi(hideLoader: true);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  viewAllPositionsWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: Center(
                      child: CustomText(
                        text: buildYourEventController
                                .sessionInfoModel.value.sessionName ??
                            "",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 2;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomText(
                text: "Positions",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: buildYourEventController.positionDataList.length,
                  itemBuilder: (context, index) {
                    PositionInfoDataModel model =
                        buildYourEventController.positionDataList[index];
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                          border: Border.all(color: whiteColor),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              bool isExpand = model.isExpand ?? false;
                              isExpand = !isExpand;
                              model.isExpand = isExpand;
                              buildYourEventController.positionDataList
                                  .refresh();
                            },
                            child: Row(
                              children: [
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: model.positionName ??
                                          positionInfo?.positionData?.first
                                              .positionName ??
                                          "",
                                      textColor: whiteColor,
                                      textSize: 10,
                                    ),
                                    CustomText(
                                      text:
                                          "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.formattedStringTime((model.timeIn ?? ""))} - ${CustomWidgets.formattedStringTime((model.timeOut ?? ""))}",
                                      textColor: whiteColor,
                                      textSize: 8,
                                    )
                                  ],
                                )),
                                Expanded(
                                    child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Info: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text: model.selectOption ?? "",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Quantity: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text:
                                                  "${model.quantity ?? 0} Seats",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Transform.rotate(
                                      angle: (model.isExpand ?? false)
                                          ? -80 * math.pi / 80
                                          : 0,
                                      child: Image(
                                        image: const AssetImage(
                                            'assets/images/ic_arrow_down.png'),
                                        height: 3.h,
                                      ),
                                    )
                                  ],
                                )),
                              ],
                            ),
                          ),
                          Visibility(
                              visible: model.isExpand ?? false,
                              child: Column(
                                children: [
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
                                              text: "Date Start: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: CustomWidgets
                                                  .formattedStringDateYy(
                                                      model.startDate ?? ""),
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                for (Positions position
                                                    in onboardingController
                                                        .positionsList) {
                                                  if (position.sId ==
                                                      model.positionId) {
                                                    buildYourEventController
                                                        .positionData
                                                        .value = position;
                                                  }
                                                }
                                                _showUpdatePositionDialog(
                                                    model, index);
                                              },
                                              child: Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_edit_admin.png"),
                                                height: 3.h,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 2.w,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                _showDeletePositionDialog(
                                                    model, index);
                                              },
                                              child: Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_delete_admin.png"),
                                                height: 3.h,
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
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CustomText(
                                              text: "Time In: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: CustomWidgets
                                                  .formattedStringTime(
                                                      (model.timeIn ?? "")),
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CustomText(
                                              text: "Time Out: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: CustomWidgets
                                                  .formattedStringTime(
                                                      (model.timeOut ?? "")),
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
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
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CustomText(
                                              text: "Complexity: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: model.complexity ?? "",
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            CustomText(
                                              text: "Attire: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: model.attire ?? "",
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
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
                                  Row(
                                    children: [
                                      CustomText(
                                        text: "Info: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: model.selectOption ?? "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                  Divider(
                                    color: pinkColor,
                                    height: 2.h,
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Comment: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      Expanded(
                                        child: CustomText(
                                          text: model.additionalComments ?? "",
                                          textColor: whiteColor,
                                          textSize: 10,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ))
                        ],
                      ),
                    );
                  }),
              SizedBox(
                height: 2.h,
              ),
              Center(
                child: SizedBox(
                  width: 25.h,
                  child: CustomButton(
                      onTap: () {
                        buildYourEventController.sessionIndex.value = 2;
                      },
                      color: pinkColor,
                      title: "Add Position"),
                ),
              )
            ],
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
      ],
    );
  }

  page4() {
    return Obx(() {
      return buildYourEventController.sessionIndex.value == 4
          ? SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xffD175B6)),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        InkWell(
                          onTap: () {
                            buildYourEventController.sessionIndex.value = 3;
                          },
                          child: Image(
                            image:
                                const AssetImage("assets/images/ic_back.png"),
                            height: 4.h,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 50),
                          child: Center(
                            child: CustomText(
                              text: buildYourEventController
                                      .sessionInfoModel.value.sessionName ??
                                  "",
                              fontWeight: FontWeight.w300,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount:
                            buildYourEventController.positionDataList.length,
                        itemBuilder: (context, index) {
                          PositionInfoDataModel model =
                              buildYourEventController.positionDataList[index];
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                                border: Border.all(color: whiteColor),
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    bool isExpand = model.isExpand ?? false;
                                    isExpand = !isExpand;
                                    model.isExpand = isExpand;
                                    buildYourEventController.positionDataList
                                        .refresh();
                                  },
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomText(
                                            text: model.positionName ?? "",
                                            textColor: whiteColor,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text:
                                                "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.formattedStringTime((model.timeIn ?? ""))} - ${CustomWidgets.formattedStringTime((model.timeOut ?? ""))}",
                                            textColor: whiteColor,
                                            textSize: 8,
                                          )
                                        ],
                                      )),
                                      Expanded(
                                          child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Column(
                                            children: [
                                              Row(
                                                children: [
                                                  CustomText(
                                                    text: "Info: ",
                                                    textColor: whiteColor
                                                        .withAlpha(90),
                                                    textSize: 8,
                                                  ),
                                                  CustomText(
                                                    text: model.selectOption ??
                                                        "",
                                                    textColor: whiteColor,
                                                    textSize: 8,
                                                  )
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  CustomText(
                                                    text: "Quantity: ",
                                                    textColor: whiteColor
                                                        .withAlpha(90),
                                                    textSize: 8,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "${model.quantity ?? 0} Seats",
                                                    textColor: whiteColor,
                                                    textSize: 8,
                                                  )
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            width: 2.w,
                                          ),
                                          Transform.rotate(
                                            angle: (model.isExpand ?? false)
                                                ? -80 * math.pi / 80
                                                : 0,
                                            child: Image(
                                              image: const AssetImage(
                                                  'assets/images/ic_arrow_down.png'),
                                              height: 3.h,
                                            ),
                                          )
                                        ],
                                      )),
                                    ],
                                  ),
                                ),
                                Visibility(
                                    visible: model.isExpand ?? false,
                                    child: Column(
                                      children: [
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
                                                    text: "Date Start: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text: CustomWidgets
                                                        .formattedStringDateYy(
                                                            model.startDate ??
                                                                ""),
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  InkWell(
                                                    onTap: () {
                                                      for (Positions position
                                                          in onboardingController
                                                              .positionsList) {
                                                        if (position.sId ==
                                                            model.positionId) {
                                                          buildYourEventController
                                                              .positionData
                                                              .value = position;
                                                        }
                                                      }
                                                      _showUpdatePositionDialog(
                                                          model, index);
                                                    },
                                                    child: Image(
                                                      image: const AssetImage(
                                                          "assets/images/ic_edit_admin.png"),
                                                      height: 3.h,
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 2.w,
                                                  ),
                                                  InkWell(
                                                    onTap: () {
                                                      _showDeletePositionDialog(
                                                          model, index);
                                                    },
                                                    child: Image(
                                                      image: const AssetImage(
                                                          "assets/images/ic_delete_admin.png"),
                                                      height: 3.h,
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
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  CustomText(
                                                    text: "Time In: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text: CustomWidgets
                                                        .formattedStringTime(
                                                            (model.timeIn ??
                                                                "")),
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  CustomText(
                                                    text: "Time Out: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text: CustomWidgets
                                                        .formattedStringTime(
                                                            (model.timeOut ??
                                                                "")),
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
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
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  CustomText(
                                                    text: "Complexity: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        model.complexity ?? "",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  CustomText(
                                                    text: "Attire: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text: model.attire ?? "",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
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
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Info: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            CustomText(
                                              text: model.selectOption ?? "",
                                              textColor: whiteColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ],
                                        ),
                                        Divider(
                                          color: pinkColor,
                                          height: 2.h,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              text: "Comment: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            Expanded(
                                              child: CustomText(
                                                text:
                                                    model.additionalComments ??
                                                        "",
                                                textColor: whiteColor,
                                                textSize: 10,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ))
                              ],
                            ),
                          );
                        }),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Event Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffD175B6)),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Event Name: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: buildYourEventController
                                      .eventInfoModel.value.eventName ??
                                  eventInfo?.eventName ??
                                  "",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            CustomText(
                              text: "Venue Address: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: buildYourEventController
                                      .eventInfoModel.value.venueAddressLine1 ??
                                  eventInfo?.venueAddressLine1 ??
                                  "",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      CustomText(
                                        text: "Start Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDateYy(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventStart ??
                                                    eventInfo?.eventStart ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      CustomText(
                                        text: "End Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDateYy(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventEnd ??
                                                    eventInfo?.eventEnd ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ])),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomText(
                    text: "Contact Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffD175B6)),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Name: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "${buildYourEventController.contactInfoModel.value.firstName ?? contactInfo?.firstName ?? ""} ${buildYourEventController.contactInfoModel.value.lastName ?? contactInfo?.lastName ?? ""}",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Email: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel.value.email ??
                                            contactInfo?.email ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Phone: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel
                                                .value
                                                .mobile ??
                                            contactInfo?.mobile ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Company Name: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel
                                                .value
                                                .company ??
                                            contactInfo?.company ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ])),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Center(
                    child: CustomText(
                      text: "Session",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 13,
                    ),
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: buildYourEventController.sessionsList.length,
                      itemBuilder: (context, index) {
                        SessionInfoModel model =
                            buildYourEventController.sessionsList[index];
                        int positionCount = 0;

                        for (SessionPosition position in model.position ?? []) {
                          positionCount += (position.positionData ??
                                  sessionInfo?.position ??
                                  [])
                              .length;
                        }

                        return InkWell(
                          onTap: () {
                            buildYourEventController.sessionInfoModel.value =
                                model;
                            buildYourEventController.positionDataList.clear();
                            for (SessionPosition position
                                in model.position ?? []) {
                              buildYourEventController.positionDataList
                                  .addAll(position.positionData ?? []);
                            }
                            buildYourEventController.sessionIndex.value = 4;
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: CustomText(
                                        text: model.sessionName ??
                                            sessionInfo?.sessionName ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 13,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_star.png"),
                                        height: 2.h,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    CustomText(
                                      text: "$positionCount Positions",
                                      textColor: pinkColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: 12,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 0.5.h,
                                ),
                                CustomText(
                                  text:
                                      "Start from ${CustomWidgets.formattedStringDateYy((model.sessionStart ?? sessionInfo?.sessionStart) ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy((model.sessionEnd ?? sessionInfo?.sessionEnd) ?? '')}",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                ),
                                SizedBox(
                                  height: 1.5.h,
                                ),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        _showEditSessionDialog(model);
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_edit_admin.png"),
                                        height: 3.5.h,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        _showDeleteSessionDialog(model, index);
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_delete_admin.png"),
                                        height: 3.5.h,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  SizedBox(
                    height: 1.h,
                  ),
                  // Center(
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.center,
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       Image(
                  //         image: const AssetImage(
                  //             "assets/images/ic_pink_check_box.png"),
                  //         height: 2.5.h,
                  //       ),
                  //       SizedBox(
                  //         width: 2.w,
                  //       ),
                  //       CustomText(
                  //         text: "Lorem ipsum dolor sit amet",
                  //         textColor: whiteColor,
                  //         textSize: 12,
                  //         fontWeight: FontWeight.w300,
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              /*isCreatingEvent
                                  ? Get.back()
                                  :*/
                              pageController.jumpToPage(2);
                            },
                            color: whiteColor,
                            title: 'Back',
                            textColor: pinkColor,
                          ),
                        ),
                        SizedBox(
                          width: 4.w,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (buildYourEventController
                                      .sessionsList.isEmpty &&
                                  _isSessionInfoFilled() == false) {
                                CustomWidgets.errorSnackBar(
                                    content:
                                        "Please create one session and one position.");
                                return;
                              }
                              if (buildYourEventController
                                      .positionDataList.isEmpty &&
                                  _isPositionInfoFilled() == false) {
                                CustomWidgets.errorSnackBar(
                                    content:
                                        "Please create one session and one position.");
                                return;
                              }
                              // check if all session has position
                              if (_isAllSessionHasPosition() == false) {
                                CustomWidgets.errorSnackBar(
                                    content:
                                        "Please add position in all session.");
                                return;
                              }
                              hitSubmitEventApi();
                            },
                            child: SizedBox(
                              height: 5.5.h,
                              child: Container(
                                decoration: const BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(
                                        "assets/images/ic_gredient_btn.png"),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                child: Center(
                                  child: CustomText(
                                    text: "Submit",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w400,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                ],
              ),
            );
    });
  }

  // Pop Up - Event has been created successfully - Ok Button
  void _showEventCreatedDialog() {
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
                text: "Event has been created successfully",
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
                  Get.find<Storage>().clearCreateEventInfo();
                  Get.offAllNamed(Routes.clientMainScreen);
                },
                color: pinkColor,
                title: "Ok",
              ),
            ],
          ),
        );
      },
    );
  }

  hitSubmitEventApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
        "${ApiUrls.updateSubmittedKey}/${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
        {}).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
              {
                "actionById": userModel.id,
                "description": "${eventInfo?.eventName ?? ''} event is added",
              });
          Get.back();
          _showEventCreatedDialog();
          Get.find<Storage>().clearCreateEventInfo();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void _showPasswordDialog(SessionInfoModel model, int index) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    CustomWidgets.showLoader();
                    await DioClient().patch(
                      "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      Get.back();
                      if (value != null) {
                        if (value.statusCode == 200) {
                          buildYourEventController.sessionsList.removeAt(index);
                          buildYourEventController.sessionsList.refresh();
                          buildYourEventController.hitGetSessionsApi(
                              hideLoader: true);
                        }
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StepBar extends StatelessWidget {
  final buildYourEventController = Get.put(BuildYourEventController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          StepIcon(
            icon: 'assets/images/ic_user.png',
            isActive: buildYourEventController.pageIndex.value >= 0,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_calender.png',
            isActive: buildYourEventController.pageIndex.value >= 1,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: "assets/images/ic_clock.png",
            isActive: buildYourEventController.pageIndex.value >= 2,
          ),
          Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_password_on.png',
            isActive: buildYourEventController.pageIndex.value >= 3,
          ),
        ],
      );
    });
  }
}

class StepIcon extends StatelessWidget {
  final String icon;
  final bool isActive;

  StepIcon({required this.icon, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
        height: 4.5.h,
        padding: const EdgeInsets.all(9.0),
        decoration: BoxDecoration(
          color: isActive ? pinkColor : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: pinkColor,
            width: 2.0,
          ),
        ),
        child: Image(
          image: AssetImage(icon),
          height: 2.h,
          color: isActive ? Colors.white : pinkColor,
        ));
  }
}

class StepConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2.0,
      color: pinkColor,
    );
  }
}
