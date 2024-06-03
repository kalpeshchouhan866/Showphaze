import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/home/controller/home_controller.dart';
import 'package:showphaze/ui/home/oppertunities/opportunities_detail_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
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
import '../../widgets/custom_text_field.dart';
import '../../widgets/phone_formatter.dart';

class BuildYourEventScreen extends StatefulWidget {
  const BuildYourEventScreen({super.key});

  @override
  State<BuildYourEventScreen> createState() => _BuildYourEventScreenState();
}

class _BuildYourEventScreenState extends State<BuildYourEventScreen> {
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

  final positionStartDateController = TextEditingController();
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final quantityController = TextEditingController();
  final attireController = TextEditingController();
  final additionalCommentController = TextEditingController();

  final pageController = PageController();

  final buildYourEventController = Get.put(BuildYourEventController());

  final onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();
    buildYourEventController.sessionsList.clear();
    buildYourEventController.positionDataList.clear();
    onboardingController.hitGetPositionsApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // appBar: CustomWidgets.noAppBar(),
        body: Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bg_login_options.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(children: [
                    CommonHeading(),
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
                        child: StepBar()),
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
            )));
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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      Get.back();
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
                      hitAddContactInfoApi();
                    },
                    child: SizedBox(
                      height: 5.5.h,
                      child: Stack(
                        children: [
                          const Image(
                            image:
                                AssetImage("assets/images/ic_gredient_btn.png"),
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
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
                        ],
                      ),
                    ),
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
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return;
    }
    if (lastNameController.text.trim().isEmpty) {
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
    if (companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter mailing address");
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
                  textInputType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  maxLength: 10,
                ),
                SizedBox(
                  height: 1.h,
                ),
                // InkWell(
                //   onTap: () {
                //     Get.toNamed(Routes.mapScreen)!.then((value) {
                //       if (value != null) {
                //         venueAddress1Controller.text = value["location"] ?? "";
                //         venueCityController.text = value["city"] ?? "";
                //         venueZipCodeController.text = value["postalCode"] ?? "";
                //
                //         buildYourEventController.lat.value = value["lat"] ?? "";
                //         buildYourEventController.long.value =
                //             value["lng"] ?? "";
                //       }
                //     });
                //   },
                //   child: CustomTextField(
                //     controller: venueAddress1Controller,
                //     heading: "Venue Address Line 1",
                //     hintText: "Type here...",
                //     textInputType: TextInputType.text,
                //     textInputAction: TextInputAction.next,
                //     enabled: false,
                //   ),
                // ),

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
                    googleAPIKey: "AIzaSyDcp9HdFHDzO3w2Ds1iwAa8ZldUOrrmURI",
                    inputDecoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: "Type here...",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    containerHorizontalPadding: 15,
                    textStyle: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
                    debounceTime: 800,
                    // default 600 ms,
                    isLatLngRequired: true,
                    getPlaceDetailWithLatLng: (Prediction prediction) async {
                      print("placeDetails$prediction");
                      buildYourEventController.lat.value = prediction.lat ?? "";
                      buildYourEventController.long.value =
                          prediction.lng ?? "";
                      List<Placemark> p = await placemarkFromCoordinates(
                          double.parse(buildYourEventController.lat.value),
                          double.parse(buildYourEventController.long.value));

                      Placemark place = p[0];

                      venueCityController.text = place.locality ?? "";
                      venueStateController.text =
                          place.administrativeArea ?? "";
                      venueZipCodeController.text = place.postalCode ?? "";
                    },
                    itemClick: (Prediction prediction) async {
                      venueAddress1Controller.text =
                          prediction.description ?? "";
                      venueAddress1Controller.selection =
                          TextSelection.fromPosition(TextPosition(
                              offset: (prediction.description ?? "").length));
                    }),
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
                        textInputType: TextInputType.number,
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
                      child: Stack(
                        children: [
                          const Image(
                            image:
                                AssetImage("assets/images/ic_gredient_btn.png"),
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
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
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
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
    if (poNumberController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter po number");
      return;
    }
    if (venueAddress1Controller.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
      return;
    }
    if (venueAddress2Controller.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter venue address 2");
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

    var map = {
      "contactInformationId":
          buildYourEventController.contactInfoModel.value.sId ?? "",
      "eventName": eventNameController.text.trim(),
      "eventStart": startDateController.text.trim(),
      "eventEnd": endDateController.text.trim(),
      "venue": venueController.text.trim(),
      "poNumber": poNumberController.text.trim(),
      "venueAddressLine1": venueAddress1Controller.text.trim(),
      "venueAddressLine2": venueAddress2Controller.text.trim(),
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
                        pageController.jumpToPage(3);
                      },
                      child: SizedBox(
                        height: 5.5.h,
                        child: Stack(
                          children: [
                            const Image(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              height: double.infinity,
                              fit: BoxFit.fill,
                            ),
                            Positioned.fill(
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
                          ],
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
                  Expanded(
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
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                    onTap: () {},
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

  Future<void> _selectDateSession(BuildContext context, bool fromDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: selectedDate,
        lastDate: endDate);
    if (picked != null && picked != selectedDateSession) {
      setState(() {
        selectedDateSession = picked;
        if (fromDate) {
          sessionStartDateController.text = CustomWidgets.formattedStringDate(
              selectedDateSession.toIso8601String());
        } else {
          sessionEndDateController.text = CustomWidgets.formattedStringDate(
              selectedDateSession.toIso8601String());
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
    if (sessionContactPhoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter contact phone");
      return;
    }
    if (sessionContactPhoneController.text.length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid contact phone");
      return false;
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }

    var map = {
      "eventId": buildYourEventController.eventInfoModel.value.sId ?? "",
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": sessionStartDateController.text.trim(),
      "sessionEnd": sessionEndDateController.text.trim(),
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
          SessionInfoModel sessionInfoModel =
              response.data ?? SessionInfoModel();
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
                      return Container(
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
                              children: [
                                CustomText(
                                  text: model.sessionName ?? "",
                                  textColor: whiteColor,
                                  textSize: 13,
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_star.png"),
                                  height: 2.h,
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                CustomText(
                                  text:
                                      "${(model.position ?? []).length} Positions",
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
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_edit_admin.png"),
                                  height: 4.25.h,
                                ),
                                SizedBox(
                                  width: 4.w,
                                ),
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_delete_admin.png"),
                                  height: 4.2.h,
                                ),
                              ],
                            ),
                          ],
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
                  Row(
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
                      Column(
                        children: [
                          CustomText(
                            text: "Meeting Room 1",
                            fontWeight: FontWeight.w300,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 10,
                          ),
                          CustomText(
                            text: buildYourEventController
                                    .sessionInfoModel.value.sessionName ??
                                "",
                            fontWeight: FontWeight.w300,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 10,
                          ),
                        ],
                      )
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

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                    border: Border.all(color: pinkColor),
                    borderRadius: BorderRadius.circular(5)),
                child: Row(
                  children: [
                    Image(
                      image: const AssetImage(
                        "assets/images/ic_search.png",
                      ),
                      color: pinkColor,
                      height: 2.5.h,
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Expanded(
                      child: DropdownSearch<Positions>(
                        filterFn: (user, filter) =>
                            user.userFilterByCreationDate(filter),
                        asyncItems: (String filter) =>
                            onboardingController.getData(filter),
                        itemAsString: (Positions u) => u.userAsString(),
                        onChanged: (Positions? data) {
                          buildYourEventController.positionData.value =
                              data ?? Positions();
                        },
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          baseStyle: TextStyle(
                            color: whiteColor,
                            fontWeight: FontWeight.w400,
                            fontSize: 12.sp,
                          ),
                          dropdownSearchDecoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Type here to search position...",
                            hintStyle: TextStyle(
                              color: whiteColor.withAlpha(90),
                              fontWeight: FontWeight.w400,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                            text: "  Launch Provided",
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
                  "AV Black",
                  "AV White",
                ],
                onChanged: (value) {
                  buildYourEventController.attire.value = value ?? "";
                },
                heading: "Attire",
                selectedValue: buildYourEventController.attire.value,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: additionalCommentController,
                heading: "Additional Comment",
                hintText: "Type here...",
                textInputAction: TextInputAction.next,
                maxLength: 10,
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
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: selectedDate,
        lastDate: endDate);
    if (picked != null && picked != selectedDatePosition) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate) {
          positionStartDateController.text = CustomWidgets.formattedStringDate(
              selectedDatePosition.toIso8601String());
        } else {
          positionStartDateController.text = CustomWidgets.formattedStringDate(
              selectedDatePosition.toIso8601String());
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

    if (pickedTime != null && pickedTime != selectedTime) {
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
    if (startDateController.text.trim().isEmpty) {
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
    if (additionalCommentController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter addition comment");
      return;
    }

    var map = {
      "positionId": buildYourEventController.positionData.value.sId ?? "",
      "positionName":
          buildYourEventController.positionData.value.positionName ?? "",
      "startDate": positionStartDateController.text.trim(),
      "timeIn": timeInController.text.trim(),
      "timeOut": timeEndController.text.trim(),
      "quantity": int.parse(quantityController.text.trim()),
      "complexity": buildYourEventController.complexity.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOption.value == 0
          ? "lunch provided"
          : "1 hour walkaway",
      "additionalComments": additionalCommentController.text.trim(),
      "attire": buildYourEventController.attire.value
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.addPosition}/${buildYourEventController.sessionInfoModel.value.sId}",
            map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if ((response.message ?? "") == "Positions added successfully") {
          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          for (Position positionData
              in (response.data?.session?.position ?? [])) {
            buildYourEventController.positionDataList
                .addAll(positionData.positionData ?? []);
          }

          buildYourEventController.sessionIndex.value = 3;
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
                          Row(
                            children: [
                              Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: model.positionName ?? "",
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                  CustomText(
                                    text:
                                        "${model.startDate ?? ""} ${model.timeIn ?? ""} - ${model.timeOut ?? ""}",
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
                                            textColor: whiteColor.withAlpha(90),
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
                                            textColor: whiteColor.withAlpha(90),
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
                                  Image(
                                    image: const AssetImage(
                                        'assets/images/ic_arrow_down.png'),
                                    height: 3.h,
                                  )
                                ],
                              )),
                            ],
                          ),
                          index != 0
                              ? Container()
                              : Column(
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
                                                text: model.startDate ?? "",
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
                                              Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_edit_admin.png"),
                                                height: 3.h,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_delete_admin.png"),
                                                height: 3.h,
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
                                                text: model.timeIn ?? "",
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
                                                text: model.timeOut ?? "",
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
                                            text:
                                                model.additionalComments ?? "",
                                            textColor: whiteColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                        ],
                      ),
                    );
                  })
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
          ? Container(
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
                          image: const AssetImage("assets/images/ic_back.png"),
                          height: 4.h,
                        ),
                      ),
                      Center(
                        child: CustomText(
                          text: "Session Name",
                          fontWeight: FontWeight.w300,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 14,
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
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                              border: Border.all(color: whiteColor),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Position Name",
                                        textColor: whiteColor,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text: "Jan 14, 2024 12:00 pm - 2:30 pm",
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
                                                text: "LP default",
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
                                                text: "20 Seats",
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
                                      Image(
                                        image: const AssetImage(
                                            'assets/images/ic_arrow_down.png'),
                                        height: 3.h,
                                      )
                                    ],
                                  )),
                                ],
                              ),
                              index != 0
                                  ? Container()
                                  : Column(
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
                                                    text: "Jan 14, 2024",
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
                                                      // _showEditDialog();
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
                                                      // _showDialog();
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
                                                    text: "12:00 pm",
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
                                                    text: "Time End: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text: "12:00 pm",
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
                                                    text: "Medium",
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
                                                    text: "AV Black",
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
                                                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                                textColor: whiteColor,
                                                textSize: 10,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                      ],
                                    )
                            ],
                          ),
                        );
                      }),
                ],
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
                                        text: buildYourEventController
                                                .eventInfoModel
                                                .value
                                                .eventStart ??
                                            "",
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
                                        text: buildYourEventController
                                                .eventInfoModel
                                                .value
                                                .eventEnd ??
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
                                  child: CustomText(
                                    text: "Name: ",
                                    textColor: pinkColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Expanded(
                                  child: Row(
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
                            Row(
                              children: [
                                Expanded(
                                  child: CustomText(
                                    text:
                                        "${buildYourEventController.contactInfoModel.value.firstName ?? ""} ${buildYourEventController.contactInfoModel.value.lastName ?? ""}",
                                    textColor: whiteColor,
                                    textSize: 10,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                Expanded(
                                  child: Row(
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
                                        text: "Location: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel
                                                .value
                                                .company ??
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
                        return InkWell(
                          onTap: () {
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
                                  children: [
                                    CustomText(
                                      text: model.sessionName ?? "",
                                      textColor: whiteColor,
                                      textSize: 12,
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Image(
                                      image: const AssetImage(
                                          "assets/images/ic_star.png"),
                                      height: 2.h,
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    CustomText(
                                      text:
                                          "${(model.position ?? []).length} Positions",
                                      textColor: pinkColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: 11,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 0.5.h,
                                ),
                                CustomText(
                                  text:
                                      "Start from ${model.sessionStart} - Ends at ${model.sessionEnd}",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                ),
                                SizedBox(
                                  height: 1.5.h,
                                ),
                                Row(
                                  children: [
                                    Image(
                                      image: const AssetImage(
                                          "assets/images/ic_edit_admin.png"),
                                      height: 3.5.h,
                                    ),
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                    Image(
                                      image: const AssetImage(
                                          "assets/images/ic_delete_admin.png"),
                                      height: 3.5.h,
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
                              hitSubmitEventApi();
                            },
                            child: SizedBox(
                              height: 5.5.h,
                              child: Stack(
                                children: [
                                  const Image(
                                    image: AssetImage(
                                        "assets/images/ic_gredient_btn.png"),
                                    height: double.infinity,
                                    fit: BoxFit.fill,
                                  ),
                                  Positioned.fill(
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
                                ],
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

  hitSubmitEventApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
        "${ApiUrls.updateSubmittedKey}/${buildYourEventController.eventInfoModel.value.sId}",
        {}).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          Get.toNamed(Routes.thankYouScreen);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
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
