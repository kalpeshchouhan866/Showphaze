// import 'dart:developer';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:get/get.dart';
// import 'package:google_places_flutter/google_places_flutter.dart';
// import 'package:google_places_flutter/model/prediction.dart';
// import 'package:interval_time_picker/interval_time_picker.dart';
// import 'package:interval_time_picker/models/visible_step.dart';
// import 'package:intl/intl.dart';
// import 'package:showphaze/network/model/admin_saved_draft_model.dart';
// import 'package:showphaze/network/model/event_info_model.dart';
// import 'package:showphaze/network/model/positions_model.dart';
// import 'package:showphaze/network/model/session_info_model.dart';
// import 'package:showphaze/network/model/user_model.dart';
// import 'package:showphaze/routes/Routes.dart';
// import 'package:showphaze/storage/get_storage.dart';
// import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
// import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
// import 'package:showphaze/utils/get_state_short_name.dart';
// import 'package:showphaze/widgets/colors.dart';
// import 'package:showphaze/widgets/common_time_picker.dart';
// import 'package:showphaze/widgets/common_toolbar.dart';
// import 'package:showphaze/widgets/custom_background_container.dart';
// import 'package:showphaze/widgets/custom_button.dart';
// import 'package:showphaze/widgets/custom_dropdown.dart';
// import 'package:showphaze/widgets/custom_storke_btn.dart';
// import 'package:showphaze/widgets/custom_text.dart';
// import 'package:showphaze/widgets/custom_widgets.dart';
// import 'package:sizer/sizer.dart';

// import '../../network/client/api_url.dart';
// import '../../network/client/dio_client.dart';
// import '../../network/model/contact_info_model.dart';
// import '../../network/model/common_models/single_model.dart';
// import '../../network/model/position_info_data_model.dart';
// import '../../network/model/position_info_model.dart';
// import '../../widgets/custom_model_dropdown.dart';
// import '../../widgets/custom_text_field.dart';
// import '../../widgets/phone_formatter.dart';
// import 'dart:math' as math;

// class BuildYourEventScreenLoggedin extends StatefulWidget {
//   final void Function() onBackTap;
//   const BuildYourEventScreenLoggedin({super.key, required this.onBackTap});

//   @override
//   State<BuildYourEventScreenLoggedin> createState() =>
//       _BuildYourEventScreenLoggedinState();
// }

// class _BuildYourEventScreenLoggedinState
//     extends State<BuildYourEventScreenLoggedin> {
//   final nameController = TextEditingController();
//   final lastNameController = TextEditingController();
//   final emailController = TextEditingController();
//   final numberController = TextEditingController();
//   final companyController = TextEditingController();

//   final address1Controller = TextEditingController();
//   final address2Controller = TextEditingController();
//   final cityController = TextEditingController();
//   final stateController = TextEditingController();
//   final zipCodeController = TextEditingController();

//   final eventNameController = TextEditingController();
//   final startDateController = TextEditingController();
//   final endDateController = TextEditingController();
//   final venueController = TextEditingController();
//   final poNumberController = TextEditingController();
//   final venueAddress1Controller = TextEditingController();
//   final venueAddress2Controller = TextEditingController();
//   final venueCityController = TextEditingController();
//   final venueStateController = TextEditingController();
//   final venueZipCodeController = TextEditingController();

//   final sessionNameController = TextEditingController();
//   final sessionStartDateController = TextEditingController();
//   final sessionEndDateController = TextEditingController();
//   final sessionPointOfContact = TextEditingController();
//   final sessionContactPhoneController = TextEditingController();
//   final sessionCheckInLocation = TextEditingController();

//   final sessionNameEditController = TextEditingController();
//   final sessionStartDateEditController = TextEditingController();
//   final sessionEndDateEditController = TextEditingController();
//   final sessionPointOfContactEditController = TextEditingController();
//   final sessionContactPhoneEditController = TextEditingController();
//   final sessionCheckInLocationEditController = TextEditingController();

//   final address1EditController = TextEditingController();
//   final address2EditController = TextEditingController();
//   final cityEditController = TextEditingController();
//   final stateEditController = TextEditingController();
//   final zipCodeEditController = TextEditingController();

//   final positionStartDateController = TextEditingController();
//   final timeInController = TextEditingController();
//   final timeEndController = TextEditingController();
//   final quantityController = TextEditingController();
//   final attireController = TextEditingController();
//   final additionalCommentController = TextEditingController();

//   final positionStartDateEditController = TextEditingController();
//   final timeInEditController = TextEditingController();
//   final timeEndEditController = TextEditingController();
//   final quantityEditController = TextEditingController();
//   final attireEditController = TextEditingController();
//   final additionalEditCommentController = TextEditingController();

//   final pageController = PageController();

//   final buildYourEventController = Get.put(BuildYourEventController());

//   final onboardingController = Get.put(OnboardingController());

//   final bool isCreatingEvent = false;
//   final contactInfo = Get.find<Storage>().restoreContactInfo();
//   final eventInfo = Get.find<Storage>().restoreEventInfo();
//   final sessionInfo = Get.find<Storage>().restoreSessionInfo();
//   final positionInfo = Get.find<Storage>().restorePositionInfo();
//   final RxList<Map<String, dynamic>> _fieldsList = <Map<String, dynamic>>[].obs;
//   final RxList<Map<String, dynamic>> _positionsList =
//       <Map<String, dynamic>>[].obs;

//   @override
//   void initState() {
//     super.initState();

//     nameController.text = contactInfo?.firstName ?? "";
//     lastNameController.text = contactInfo?.lastName ?? "";
//     emailController.text = contactInfo?.email ?? "";
//     numberController.text = contactInfo?.mobile ?? "";
//     companyController.text = contactInfo?.company ?? "";

//     eventNameController.text = eventInfo?.eventName ?? "";
//     startDateController.text =
//         CustomWidgets.formattedStringDated(eventInfo?.eventStart ?? "");
//     endDateController.text =
//         CustomWidgets.formattedStringDated(eventInfo?.eventEnd ?? "");
//     venueController.text = eventInfo?.venue ?? "";
//     poNumberController.text = eventInfo?.poNumber ?? "";
//     venueAddress1Controller.text = eventInfo?.venueAddressLine1 ?? "";
//     venueAddress2Controller.text = eventInfo?.venueAddressLine2 ?? "";
//     venueCityController.text = eventInfo?.venueCity ?? "";
//     venueStateController.text = eventInfo?.venueState ?? "";
//     venueZipCodeController.text = eventInfo?.venueZipCode ?? "";

//     sessionNameController.text = sessionInfo?.sessionName ?? "";
//     sessionStartDateController.text =
//         CustomWidgets.formattedStringDated(sessionInfo?.sessionStart ?? "");
//     sessionEndDateController.text =
//         CustomWidgets.formattedStringDated(sessionInfo?.sessionEnd ?? "");
//     sessionPointOfContact.text = sessionInfo?.sessionContactPoint ?? "";
//     sessionContactPhoneController.text = sessionInfo?.mobile ?? "";
//     sessionCheckInLocation.text = sessionInfo?.meetingLocation ?? "";

//     positionStartDateController.text = CustomWidgets.formattedStringDateYy(
//         positionInfo?.positionData?.first.startDate ?? "");
//     timeInController.text = CustomWidgets.utcToTimezone(
//         positionInfo?.positionData?.first.timeIn ?? "",
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     timeEndController.text = CustomWidgets.utcToTimezone(
//         positionInfo?.positionData?.first.timeOut ?? "",
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     quantityController.text =
//         positionInfo?.positionData?.first.quantity.toString() ?? "";
//     attireController.text = positionInfo?.positionData?.first.attire ?? "";
//     additionalCommentController.text =
//         positionInfo?.positionData?.first.additionalComments ?? "";

//     buildYourEventController.sessionsList.clear();
//     buildYourEventController.positionDataList.clear();
//     buildYourEventController.sessionIndex.value = 0;
//     buildYourEventController.pageIndex.value = 0;
//     onboardingController.hitGetPositionsApi();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_isSessionInfoFilled()) {
//         log('Navigating to page 2');
//         if (_isPositionInfoFilled()) {
//           log('Navigating to page 3');
//           buildYourEventController.hitGetSessionsApi(hideLoader: true);
//           buildYourEventController.sessionIndex.value = 1;
//           pageController.jumpToPage(2);
//         } else {
//           buildYourEventController.sessionIndex.value = 2;
//           pageController.jumpToPage(2);
//         }
//       } else if (_isEventInfoFilled()) {
//         log('Navigating to page 2');
//         pageController.jumpToPage(2);
//       } else if (_isContactInfoFilled()) {
//         log('Navigating to page 1');
//         pageController.jumpToPage(1);
//       } else {
//         log('Navigating to page 0');
//         pageController.jumpToPage(0);
//       }
//     });
//     _addNewField();
//   }

//   bool _isContactInfoFilled() {
//     // Retrieve contact info from storage

//     bool isFilled = contactInfo != null &&
//         contactInfo?.firstName != null &&
//         contactInfo?.email != null;
//     log('Is Contact Info Filled: $isFilled');
//     return isFilled;
//   }

//   bool _isEventInfoFilled() {
//     // Retrieve event info from storage
//     bool isFilled = eventInfo != null &&
//         eventInfo?.eventName != null &&
//         eventInfo?.eventStart != null &&
//         eventInfo?.eventEnd != null;
//     log('Is Event Info Filled: $isFilled');
//     buildYourEventController.eventInfoModel.value =
//         eventInfo ?? EventInfoModel();

//     return isFilled;
//   }

//   bool _isSessionInfoFilled() {
//     // Retrieve session info from storage
//     bool isFilled = sessionInfo != null &&
//         sessionInfo?.sessionName != null &&
//         sessionInfo?.sessionStart != null;
//     log('Is Session Info Filled: $isFilled');
//     if (sessionInfo != null) {
//       buildYourEventController.sessionInfoModel.value = sessionInfo!;
//     }
//     return isFilled;
//   }

//   bool _isPositionInfoFilled() {
//     // Retrieve session info from storage
//     bool isFilled = positionInfo != null &&
//         positionInfo?.positionData?.first.positionName != null &&
//         positionInfo?.positionData?.first.startDate != null;
//     log('Is Session Info Filled: $isFilled');
//     return isFilled;
//   }

//   bool _isAllSessionHasPosition() {
//     // Retrieve session info from storage
//     bool isFilled = buildYourEventController.sessionsList
//         .every((element) => (element.positionsCount ?? 0) > 0);
//     log('Is All Session Has Position: $isFilled');
//     return isFilled;
//   }

//   Future<bool> _onWillPop() async {
//     return (await showDialog(
//           context: context,
//           builder: (context) => AlertDialog(
//             backgroundColor: Colors.white,
//             title: const Text('Are you sure?'),
//             content: const Text(
//                 'You can lose your entered data if you click on back.'),
//             actions: <Widget>[
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(false),
//                 child: const Text('No'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Get.find<Storage>().clearCreateEventInfo();
//                   Navigator.of(context).pop(true);
//                 },
//                 child: const Text('Yes'),
//               ),
//             ],
//           ),
//         )) ??
//         false;
//   }

//   ScrollController scrollController = ScrollController();

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//           // appBar: CustomWidgets.noAppBar(),
//           body: GestureDetector(
//         onTap: () {
//           FocusScope.of(context).unfocus();
//         },
//         child: CustomBackgroundContainer(
//             child: SafeArea(
//           child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: isTab() ? 40 : 10),
//               child: Column(children: [
//                 CommonToolBar(onBackClick: () {
//                   widget.onBackTap();
//                 }),
//                 SizedBox(
//                   height: 2.h,
//                 ),
//                 Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 30, vertical: 10),
//                     decoration: BoxDecoration(
//                         border: Border.all(color: const Color(0xffD175B6)),
//                         borderRadius: BorderRadius.circular(5)),
//                     child: Column(
//                       children: [
//                         StepBar(),
//                         SizedBox(
//                           height: 1.h,
//                         ),
//                         // Reset Button
//                         InkWell(
//                           onTap: () {
//                             // clear all data
//                             hitReset();
//                           },
//                           child: Container(
//                             alignment: Alignment.centerRight,
//                             child: const CustomText(
//                               text: "Reset",
//                               textColor: whiteColor,
//                               textSize: 12,
//                               fontWeight: FontWeight.w400,
//                             ),
//                           ),
//                         ),
//                       ],
//                     )),
//                 SizedBox(
//                   height: 2.h,
//                 ),
//                 Expanded(
//                   child: PageView(
//                       controller: pageController,
//                       physics: const NeverScrollableScrollPhysics(),
//                       onPageChanged: (index) {
//                         buildYourEventController.pageIndex.value = index;
//                       },
//                       children: [page1(), page2(), page3(), page4()]),
//                 ),
//               ])),
//         )),
//       )),
//     );
//   }

//   void hitReset() {
//     // clear all data
//     Get.find<Storage>().clearCreateEventInfo();
//     // set page index to 0
//     buildYourEventController.pageIndex.value = 0;
//     // set session index to 0
//     buildYourEventController.sessionIndex.value = 0;
//     pageController.jumpToPage(0);
//     // clear fields
//     nameController.clear();
//     lastNameController.clear();
//     emailController.clear();
//     numberController.clear();
//     companyController.clear();
//   }

//   hitSessionControllersReset() {
//     address1Controller.clear();
//     address2Controller.clear();
//     cityController.clear();
//     stateController.clear();
//     zipCodeController.clear();
//     sessionNameController.clear();
//     // sessionCheckInLocation.clear();
//     sessionPointOfContact.clear();
//     sessionContactPhoneController.clear();
//     sessionStartDateController.clear();
//     sessionEndDateController.clear();
//     buildYourEventController.isSameAddressAsEvent(true);
//   }

//   page1() {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(15),
//             decoration: BoxDecoration(
//                 border: Border.all(color: const Color(0xffD175B6)),
//                 borderRadius: BorderRadius.circular(5)),
//             child: Column(
//               children: [
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 const CustomText(
//                   text: "Contact Information",
//                   fontWeight: FontWeight.w400,
//                   textAlign: TextAlign.center,
//                   textColor: whiteColor,
//                   textSize: 12,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: nameController,
//                   heading: "First Name",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   heading: "Last Name  ",
//                   controller: lastNameController,
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: numberController,
//                   heading: "Phone Number",
//                   hintText: "(XXX) XXX XXXX",
//                   textInputType: TextInputType.number,
//                   textInputAction: TextInputAction.next,
//                   maxLength: 12,
//                   maxLines: 1,
//                   inputFormatters: [
//                     FilteringTextInputFormatter.digitsOnly,
//                     PhoneNumberFormatter(),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: emailController,
//                   heading: "Email",
//                   hintText: "abc@xyz.com",
//                   textInputType: TextInputType.emailAddress,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: companyController,
//                   heading: "Company Name",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.done,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 5.h,
//           ),
//           Padding(
//             padding: isCreatingEvent
//                 ? const EdgeInsets.symmetric(horizontal: 0)
//                 : const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               children: [
//                 isCreatingEvent
//                     ? const SizedBox.shrink()
//                     : Expanded(
//                         child: CustomButton(
//                           onTap: () {
//                             widget.onBackTap();
//                           },
//                           color: whiteColor,
//                           title: 'Back',
//                           textColor: pinkColor,
//                         ),
//                       ),
//                 SizedBox(
//                   width: isCreatingEvent ? 0.w : 4.w,
//                 ),
//                 Expanded(
//                   child: InkWell(
//                     onTap: () {
//                       hitAddContactInfoApi();
//                     },
//                     child: SizedBox(
//                         height: 5.5.h,
//                         child: Container(
//                           decoration: const BoxDecoration(
//                             image: DecorationImage(
//                               image: AssetImage(
//                                   "assets/images/ic_gredient_btn.png"),
//                               fit: BoxFit.fill,
//                             ),
//                           ),
//                           child: const Center(
//                             child: CustomText(
//                               text: "Next",
//                               textColor: whiteColor,
//                               textSize: 12,
//                               fontWeight: FontWeight.w400,
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                         )),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 1.h,
//           ),
//         ],
//       ),
//     );
//   }

//   hitAddContactInfoApi() async {
//     if (nameController.text.trim().isEmpty &&
//         companyController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter first name");
//       return;
//     }
//     if (lastNameController.text.trim().isEmpty &&
//         companyController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter last name");
//       return;
//     }
//     if (emailController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter email");
//       return;
//     }
//     if (!CustomWidgets.validateEmail(emailController.text.trim())) {
//       CustomWidgets.errorSnackBar(content: "Please enter valid email");
//       return;
//     }
//     if (numberController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter phone number");
//       return;
//     }
//     if (numberController.text.length < 10) {
//       CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
//       return false;
//     }
//     if (companyController.text.trim().isEmpty &&
//         (nameController.text.trim().isEmpty ||
//             lastNameController.text.trim().isEmpty)) {
//       CustomWidgets.errorSnackBar(content: "Please enter company name");
//       return false;
//     }
//     var map = {
//       "firstName": nameController.text.trim(),
//       "lastName": lastNameController.text.trim(),
//       "mobile": numberController.text.trim(),
//       "email": emailController.text.trim(),
//       "company": companyController.text.trim()
//     };
//     CustomWidgets.showLoader();
//     await DioClient().post(ApiUrls.addContactInformation, map).then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<ContactInformationId>.fromJson(
//           value.data,
//           (json) => ContactInformationId.fromJson(json),
//         );
//         if (response.success ?? false) {
//           ContactInformationId contactInfoModel =
//               response.data ?? ContactInformationId();
//           buildYourEventController.contactInfoModel.value = contactInfoModel;
//           // Store data in GetStorage
//           Get.find<Storage>().storeContactInfo(contactInfoModel);
//           pageController.jumpToPage(1);
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   page2() {
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(15),
//             decoration: BoxDecoration(
//                 border: Border.all(color: const Color(0xffD175B6)),
//                 borderRadius: BorderRadius.circular(5)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 const Center(
//                   child: CustomText(
//                     text: "Event Information",
//                     fontWeight: FontWeight.w400,
//                     textAlign: TextAlign.center,
//                     textColor: whiteColor,
//                     textSize: 14,
//                   ),
//                 ),
//                 SizedBox(
//                   height: 1.5.h,
//                 ),
//                 CustomTextField(
//                   controller: eventNameController,
//                   heading: "Event Name",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: InkWell(
//                         onTap: () {
//                           _selectDate(context, true);
//                         },
//                         child: CustomTextField(
//                           heading: "Event Start  ",
//                           controller: startDateController,
//                           hintText: "Type here...",
//                           suffixIcon: 'assets/images/ic_calender.png',
//                           textInputType: TextInputType.text,
//                           textInputAction: TextInputAction.next,
//                           enabled: false,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       width: 1.5.h,
//                     ),
//                     Expanded(
//                       child: InkWell(
//                         onTap: () {
//                           _selectDate(context, false);
//                         },
//                         child: CustomTextField(
//                           heading: "Event End ",
//                           controller: endDateController,
//                           hintText: "Type here...",
//                           suffixIcon: 'assets/images/ic_calender.png',
//                           textInputType: TextInputType.text,
//                           textInputAction: TextInputAction.next,
//                           enabled: false,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: venueController,
//                   heading: "Venue",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                   maxLines: 1,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: poNumberController,
//                   heading: "PO Number",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                   maxLength: 10,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 Text(
//                   "Venue Address Line 1",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w300,
//                     fontSize: 12.sp,
//                   ),
//                 ),
//                 SizedBox(height: .5.h),
//                 GooglePlaceAutoCompleteTextField(
//                   boxDecoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(5),
//                     border: Border.all(color: whiteColor),
//                   ),
//                   isCrossBtnShown: false,
//                   textEditingController: venueAddress1Controller,
//                   googleAPIKey: ApiUrls.googleBaseUrl,
//                   inputDecoration: InputDecoration(
//                     border: InputBorder.none,
//                     hintText: "Type here...",
//                     hintStyle: TextStyle(
//                       color: Colors.grey,
//                       fontSize: isTab() ? 8.sp : 12.sp,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                   containerHorizontalPadding: 15,
//                   textStyle: TextStyle(
//                     color: Colors.white,
//                     fontSize: isTab() ? 8.sp : 12.sp,
//                     fontWeight: FontWeight.w400,
//                   ),

//                   debounceTime: 800,
//                   // default 600 ms,
//                   isLatLngRequired: true,
//                   getPlaceDetailWithLatLng: (Prediction prediction) async {
//                     log("placeDetails$prediction");
//                     buildYourEventController.lat.value = prediction.lat ?? "";
//                     buildYourEventController.long.value = prediction.lng ?? "";
//                     List<Placemark> p = await placemarkFromCoordinates(
//                         double.parse(buildYourEventController.lat.value),
//                         double.parse(buildYourEventController.long.value));

//                     if (p.isNotEmpty) {
//                       Placemark place = p[0];
//                       venueCityController.text =
//                           place.locality ?? place.administrativeArea ?? "";
//                       if (place.country == 'Saudi Arabia') {
//                         venueCityController.text = 'Riyadh';
//                       }
//                       // venueStateController.text =
//                       //     place.administrativeArea ?? "";
//                       String? shortState =
//                           await getStateShortName(prediction.placeId!);

//                       venueStateController.text =
//                           shortState ?? place.administrativeArea ?? "";
//                       venueZipCodeController.text = place.postalCode ?? "";
//                     }
//                   },
//                   itemClick: (Prediction prediction) async {
//                     List<Placemark> p = await placemarkFromCoordinates(
//                         double.parse(buildYourEventController.lat.value),
//                         double.parse(buildYourEventController.long.value));
//                     Placemark place = p[0];
//                     final fullAddress = prediction.description ?? "";
//                     final parts = fullAddress.split(',');

//                     // Set Address Line 1 to the first part of the address.
//                     venueAddress1Controller.text =
//                         parts.isNotEmpty ? parts[0].trim() : "";

//                     // If there are additional parts, filter out state, county, and city names.
//                     if (parts.length > 1) {
//                       List<String> addressParts =
//                           parts.sublist(1).map((p) => p.trim()).toList();

//                       // List of known state, county, and city names to exclude (You may need to expand this list)
//                       List<String> excludeKeywords = [
//                         "County",
//                         "City",
//                         "State",
//                         "Province",
//                         "${place.country}"
//                       ];

//                       // Filter out unwanted address components
//                       addressParts.removeWhere((part) => excludeKeywords
//                           .any((keyword) => part.contains(keyword)));

//                       venueAddress2Controller.text =
//                           addressParts.join(', ').trim();
//                     } else {
//                       venueAddress2Controller.text = "";
//                     }

//                     // Optionally, update the selection of the text in Address Line 1.
//                     venueAddress1Controller.selection =
//                         TextSelection.fromPosition(
//                       TextPosition(offset: venueAddress1Controller.text.length),
//                     );
//                   },
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: venueAddress2Controller,
//                   heading: "Venue Address Line 2",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: venueCityController,
//                   heading: "Venue City",
//                   hintText: "Type here...",
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CustomTextField(
//                         heading: "Venue State ",
//                         controller: venueStateController,
//                         hintText: "Type here...",
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.next,
//                       ),
//                     ),
//                     SizedBox(
//                       width: 1.5.h,
//                     ),
//                     Expanded(
//                       child: CustomTextField(
//                         heading: "Venue Zip Code",
//                         controller: venueZipCodeController,
//                         hintText: "Type here...",
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.done,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 3.h,
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: CustomButton(
//                     onTap: () {
//                       pageController.jumpToPage(0);
//                     },
//                     color: whiteColor,
//                     title: 'Back',
//                     textColor: pinkColor,
//                   ),
//                 ),
//                 SizedBox(
//                   width: 4.w,
//                 ),
//                 Expanded(
//                   child: InkWell(
//                     onTap: () {
//                       final eventInfo = Get.find<Storage>().restoreEventInfo();
//                       if (_isEventInfoFilled()) {
//                         pageController.jumpToPage(2);
//                       } else if (eventInfo != null) {
//                         pageController.jumpToPage(2);
//                       } else {
//                         hitAddEventApi();
//                       }
//                     },
//                     child: SizedBox(
//                       height: 5.5.h,
//                       child: Container(
//                         decoration: const BoxDecoration(
//                           image: DecorationImage(
//                             image:
//                                 AssetImage("assets/images/ic_gredient_btn.png"),
//                             fit: BoxFit.fill,
//                           ),
//                         ),
//                         child: const Center(
//                           child: CustomText(
//                             text: "Next",
//                             textColor: whiteColor,
//                             textSize: 12,
//                             fontWeight: FontWeight.w400,
//                             textAlign: TextAlign.center,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 2.h,
//           ),
//         ],
//       ),
//     );
//   }

//   DateTime selectedDate = DateTime.now();
//   DateTime endDate = DateTime.now();

//   Future<void> _selectDate(BuildContext context, bool fromDate) async {
//     final DateTime? picked = await showDatePicker(
//         context: context,
//         initialDate: DateTime.now(),
//         firstDate: fromDate
//             ? DateTime(1900)
//             : startDateController.text.isNotEmpty
//                 ? DateFormat('EEE MM/dd/yyyy')
//                     .parse(startDateController.text.trim())
//                 : DateTime.now(),
//         lastDate: DateTime(3000));
//     if (picked != null && picked != selectedDate) {
//       setState(() {
//         if (fromDate) {
//           selectedDate = picked;
//           startDateController.text =
//               CustomWidgets.formattedStringDate(selectedDate.toIso8601String());
//         } else {
//           endDate = picked;
//           endDateController.text =
//               CustomWidgets.formattedStringDate(endDate.toIso8601String());
//         }
//       });
//     }
//   }

//   hitAddEventApi() async {
//     if (eventNameController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter event name");
//       return;
//     }
//     if (startDateController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select start date");
//       return;
//     }
//     if (endDateController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select end date");
//       return;
//     }
//     if (venueController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter venue");
//       return;
//     }
//     if (venueAddress1Controller.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
//       return;
//     }
//     if (venueCityController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter venue city");
//       return;
//     }
//     if (venueStateController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter venue state");
//       return;
//     }
//     if (venueZipCodeController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
//       return;
//     }

//     UserModel userModel = Get.find<Storage>().restoreUserData();

//     String startDate = DateFormat('yyyy-MM-dd').format(
//         DateFormat('MM/dd/yyyy').parse(startDateController.text.trim()));
//     String endDate = DateFormat('yyyy-MM-dd')
//         .format(DateFormat('MM/dd/yyyy').parse(endDateController.text.trim()));

//     final contactInfo = Get.find<Storage>().restoreContactInfo();

//     var map = {
//       "contactInformationId":
//           buildYourEventController.contactInfoModel.value.id ??
//               contactInfo?.id ??
//               "",
//       "eventName": eventNameController.text.trim(),
//       "eventStart": startDate,
//       "eventEnd": endDate,
//       "venue": venueController.text.trim(),
//       "venueAddressLine1": venueAddress1Controller.text.trim(),
//       "venueCity": venueCityController.text.trim(),
//       "venueState": venueStateController.text.trim(),
//       "venueZipCode": venueZipCodeController.text.trim(),
//       "location": {
//         "latitude": buildYourEventController.lat.value,
//         "longitude": buildYourEventController.long.value
//       }
//     };

//     if ((userModel.id ?? "").isNotEmpty) {
//       map["userId"] = userModel.id ?? "";
//     }
//     if (poNumberController.text.trim().isNotEmpty) {
//       map["poNumber"] = poNumberController.text.trim();
//     }
//     if (venueAddress2Controller.text.trim().isNotEmpty) {
//       map["venueAddressLine2"] = venueAddress2Controller.text.trim();
//     }

//     CustomWidgets.showLoader();
//     await DioClient().post(ApiUrls.addEvent, map).then((value) {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<EventInfoModel>.fromJson(
//           value.data,
//           (json) => EventInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           EventInfoModel eventInfoModel = response.data ?? EventInfoModel();
//           buildYourEventController.eventInfoModel.value = eventInfoModel;
//           Get.find<Storage>().storeEventInfo(eventInfoModel);
//           sessionCheckInLocation.text = eventInfoModel.venue ?? "";
//           buildYourEventController.isSameAddressAsEvent(true);
//           pageController.jumpToPage(2);
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   page3() {
//     return Obx(() {
//       return SingleChildScrollView(
//         controller: scrollController,
//         child: Column(
//           children: [
//             buildYourEventController.sessionIndex.value == 0
//                 ? addSessionWidget()
//                 : buildYourEventController.sessionIndex.value == 1
//                     ? viewAllSessionWidget()
//                     : buildYourEventController.sessionIndex.value == 2
//                         ? addPositionWidget()
//                         : buildYourEventController.sessionIndex.value == 3
//                             ? viewAllPositionsWidget()
//                             : buildYourEventController.sessionIndex.value == 4
//                                 ? viewAllPositionsForSessionWidget()
//                                 : Container(),
//             SizedBox(
//               height: 1.h,
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: CustomButton(
//                       onTap: () {
//                         pageController.jumpToPage(1);
//                       },
//                       color: whiteColor,
//                       title: 'Back',
//                       textColor: pinkColor,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 4.w,
//                   ),
//                   Expanded(
//                     child: InkWell(
//                       onTap: () {
//                         if (buildYourEventController.sessionsList.isEmpty) {
//                           CustomWidgets.errorSnackBar(
//                               content: "Please add session first to continue");
//                           return;
//                         }
//                         pageController.jumpToPage(3);
//                       },
//                       child: SizedBox(
//                         height: 5.5.h,
//                         child: Container(
//                           decoration: const BoxDecoration(
//                             image: DecorationImage(
//                               image: AssetImage(
//                                   "assets/images/ic_gredient_btn.png"),
//                               fit: BoxFit.fill,
//                             ),
//                           ),
//                           child: const Center(
//                             child: CustomText(
//                               text: "Next",
//                               textColor: whiteColor,
//                               textSize: 12,
//                               fontWeight: FontWeight.w400,
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 1.h,
//             )
//           ],
//         ),
//       );
//     });
//   }

//   addSessionWidget() {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             children: [
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               const CustomText(
//                 text: "Sessions",
//                 fontWeight: FontWeight.w400,
//                 textAlign: TextAlign.center,
//                 textColor: whiteColor,
//                 textSize: 14,
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               Row(
//                 children: [
//                   buildYourEventController.sessionsList.isEmpty
//                       ? Container()
//                       : Expanded(
//                           child: CustomButton(
//                           onTap: () async {
//                             await buildYourEventController.hitGetSessionsApi();
//                             buildYourEventController.sessionIndex.value = 1;
//                           },
//                           color: pinkColor,
//                           textSize: 10,
//                           title: 'View All Sessions',
//                         )),
//                   SizedBox(
//                     width:
//                         buildYourEventController.sessionsList.isEmpty ? 0 : 3.w,
//                   ),
//                   if (buildYourEventController.sessionsList.isEmpty)
//                     Expanded(
//                         child: CustomStrokeBtn(
//                       onTap: () {
//                         hitSkipSessionApi();
//                       },
//                       textSize: 10,
//                       title: 'Skip Sessions',
//                     ))
//                 ],
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               CustomTextField(
//                 controller: sessionNameController,
//                 heading: "Session name",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                     child: InkWell(
//                       onTap: () {
//                         _selectDateSession(context, true);
//                       },
//                       child: CustomTextField(
//                         heading: "Session Start  ",
//                         controller: sessionStartDateController,
//                         hintText: "Type here...",
//                         suffixIcon: 'assets/images/ic_calender.png',
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.next,
//                         enabled: false,
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     width: 1.5.h,
//                   ),
//                   Expanded(
//                     child: InkWell(
//                       onTap: () {
//                         _selectDateSession(context, false);
//                       },
//                       child: CustomTextField(
//                         heading: "Session End ",
//                         controller: sessionEndDateController,
//                         hintText: "Type here...",
//                         suffixIcon: 'assets/images/ic_calender.png',
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.next,
//                         enabled: false,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: sessionPointOfContact,
//                 heading: "Session Point Of Contact",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 maxLines: 1,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: sessionContactPhoneController,
//                 heading: "Contact Phone",
//                 hintText: "Optional",
//                 textInputType: TextInputType.number,
//                 textInputAction: TextInputAction.next,
//                 maxLength: 12,
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   PhoneNumberFormatter(),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: sessionCheckInLocation,
//                 heading: "Meeting Location",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               if (!buildYourEventController.isSameAddressAsEvent.value)
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     Text(
//                       "Address Line 1",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w300,
//                         fontSize: 12.sp,
//                       ),
//                     ),
//                     SizedBox(height: .5.h),
//                     GooglePlaceAutoCompleteTextField(
//                       boxDecoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(5),
//                         border: Border.all(color: whiteColor),
//                       ),
//                       isCrossBtnShown: false,
//                       textEditingController: address1Controller,
//                       googleAPIKey: ApiUrls.googleBaseUrl,
//                       inputDecoration: InputDecoration(
//                         border: InputBorder.none,
//                         hintText: "Type here...",
//                         hintStyle: TextStyle(
//                           color: Colors.grey,
//                           fontSize: isTab() ? 8.sp : 12.sp,
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                       containerHorizontalPadding: 15,
//                       textStyle: TextStyle(
//                         color: Colors.white,
//                         fontSize: isTab() ? 8.sp : 12.sp,
//                         fontWeight: FontWeight.w400,
//                       ),

//                       debounceTime: 800,
//                       // default 600 ms,
//                       isLatLngRequired: true,
//                       getPlaceDetailWithLatLng: (Prediction prediction) async {
//                         log("placeDetails$prediction");
//                         buildYourEventController.lat.value =
//                             prediction.lat ?? "";
//                         buildYourEventController.long.value =
//                             prediction.lng ?? "";
//                         List<Placemark> p = await placemarkFromCoordinates(
//                             double.parse(buildYourEventController.lat.value),
//                             double.parse(buildYourEventController.long.value));

//                         if (p.isNotEmpty) {
//                           Placemark place = p[0];
//                           cityController.text =
//                               place.locality ?? place.administrativeArea ?? "";
//                           if (place.country == 'Saudi Arabia') {
//                             cityController.text = 'Riyadh';
//                           }
//                           stateController.text = place.administrativeArea ?? "";
//                           zipCodeController.text = place.postalCode ?? "";
//                         }
//                       },
//                       itemClick: (Prediction prediction) async {
//                         address1Controller.text = prediction.description ?? "";
//                         address1Controller.selection =
//                             TextSelection.fromPosition(TextPosition(
//                                 offset: (prediction.description ?? "").length));
//                       },
//                     ),
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     CustomTextField(
//                       controller: address2Controller,
//                       heading: "Address Line 2",
//                       hintText: "Type here...",
//                       textInputType: TextInputType.text,
//                       textInputAction: TextInputAction.next,
//                     ),
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     CustomTextField(
//                       controller: cityController,
//                       heading: "City",
//                       hintText: "Type here...",
//                       textInputType: TextInputType.text,
//                       textInputAction: TextInputAction.next,
//                     ),
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: CustomTextField(
//                             heading: "State ",
//                             controller: stateController,
//                             hintText: "Type here...",
//                             textInputType: TextInputType.text,
//                             textInputAction: TextInputAction.next,
//                           ),
//                         ),
//                         SizedBox(
//                           width: 1.5.h,
//                         ),
//                         Expanded(
//                           child: CustomTextField(
//                             heading: "Zip Code",
//                             controller: zipCodeController,
//                             hintText: "Type here...",
//                             textInputType: TextInputType.text,
//                             textInputAction: TextInputAction.done,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               Row(
//                 children: [
//                   Obx(
//                     () => Checkbox(
//                       visualDensity: VisualDensity.compact,
//                       semanticLabel: "Same as event address",
//                       checkColor: blackColor,
//                       side: const BorderSide(color: whiteColor),
//                       value:
//                           buildYourEventController.isSameAddressAsEvent.value,
//                       onChanged: (value) {
//                         setState(() {
//                           buildYourEventController.isSameAddressAsEvent.value =
//                               value ?? true;
//                         });
//                       },
//                       activeColor: whiteColor,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 0.01.w,
//                   ),
//                   const Expanded(
//                     child: CustomText(
//                       text: "Use same address as added in event details",
//                       textColor: whiteColor,
//                       textSize: 11,
//                       fontWeight: FontWeight.w400,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 2.h,
//               ),
//               SizedBox(
//                 width: 50.w,
//                 child: Center(
//                   child: CustomButton(
//                     onTap: () {
//                       hitAddSessionApi();
//                     },
//                     color: pinkColor,
//                     title: 'Continue',
//                     textColor: whiteColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 4.h,
//         ),
//         SizedBox(
//           height: 1.h,
//         )
//       ],
//     );
//   }

//   DateTime selectedDateSession = DateTime.now();
//   DateTime selectedDateSessionEnd = DateTime.now();

//   Future<void> _selectDateSession(BuildContext context, bool fromDate) async {
//     final DateTime? picked = await showDatePicker(
//         context: context,
//         initialDate: selectedDate.isBefore(DateTime.now())
//             ? DateTime.now()
//             : selectedDate,
//         firstDate: selectedDate,
//         lastDate: endDate);
//     if (picked != null) {
//       setState(() {
//         if (fromDate) {
//           selectedDateSession = picked;
//           sessionStartDateController.text = CustomWidgets.formattedStringDate(
//               selectedDateSession.toIso8601String());
//         } else {
//           selectedDateSessionEnd = picked;
//           sessionEndDateController.text = CustomWidgets.formattedStringDate(
//               selectedDateSessionEnd.toIso8601String());
//         }
//       });
//     }
//   }

//   hitAddSessionApi() async {
//     if (sessionNameController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter session name");
//       return;
//     }
//     if (sessionStartDateController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select start date");
//       return;
//     }
//     if (sessionEndDateController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select end date");
//       return;
//     }
//     if (sessionPointOfContact.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(
//           content: "Please enter session point of contact");
//       return;
//     }
//     if (sessionContactPhoneController.text.trim().isNotEmpty) {
//       //   CustomWidgets.errorSnackBar(content: "Please enter contact phone");
//       //   return;
//       // }
//       if (sessionContactPhoneController.text.length < 10) {
//         CustomWidgets.errorSnackBar(
//             content: "Please enter valid contact phone");
//         return false;
//       }
//     }
//     if (sessionCheckInLocation.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter meeting location");
//       return;
//     }
//     if (!buildYourEventController.isSameAddressAsEvent.value) {
//       if (address1Controller.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
//         return;
//       }
//       if (cityController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue city");
//         return;
//       }
//       if (stateController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue state");
//         return;
//       }
//       if (zipCodeController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
//         return;
//       }
//     }

//     String startDate = DateFormat('yyyy-MM-dd').format(
//         DateFormat('MM/dd/yyyy').parse(sessionStartDateController.text.trim()));
//     String endDate = DateFormat('yyyy-MM-dd').format(
//         DateFormat('MM/dd/yyyy').parse(sessionEndDateController.text.trim()));

//     var map = {
//       "eventId": buildYourEventController.eventInfoModel.value.sId ??
//           eventInfo?.sId ??
//           "",
//       "sessionName": sessionNameController.text.trim(),
//       "sameLocAsEvent": buildYourEventController.isSameAddressAsEvent.value,
//       "sessionStart": startDate,
//       "sessionEnd": endDate,
//       "sessionContactPoint": sessionPointOfContact.text.trim(),
//       "mobile": sessionContactPhoneController.text.trim(),
//       "meetingLocation": sessionCheckInLocation.text.trim(),
//       "venue": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venue ?? ""
//           : sessionCheckInLocation.text,
//       "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine1 ??
//               eventInfo?.venueAddressLine1
//           : address1Controller.text ?? "",
//       "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine2 ??
//               eventInfo?.venueAddressLine2
//           : address2Controller.text ?? "",
//       "venueCity": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueCity ??
//               eventInfo?.venueCity
//           : cityController.text ?? "",
//       "venueState": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueState ??
//               eventInfo?.venueState
//           : stateController.text ?? "",
//       "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueZipCode ??
//               eventInfo?.venueZipCode
//           : zipCodeController.text ?? "",
//     };

//     CustomWidgets.showLoader();
//     await DioClient().post(ApiUrls.addSession, map).then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<SessionInfoModel>.fromJson(
//           value.data,
//           (json) => SessionInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           buildYourEventController.hitGetSessionsApi();
//           SessionInfoModel sessionInfoModel =
//               response.data ?? SessionInfoModel();
//           Get.find<Storage>().storeSessionInfo(sessionInfoModel);
//           buildYourEventController.sessionInfoModel.value = sessionInfoModel;
//           buildYourEventController.sessionIndex.value = 2;
//           scrollController.jumpTo(scrollController.position.minScrollExtent);
//           hitSessionControllersReset();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitSkipSessionApi() async {
//     var map = {
//       "eventId": buildYourEventController.eventInfoModel.value.sId ??
//           eventInfo?.sId ??
//           "",
//       "eventName":
//           buildYourEventController.eventInfoModel.value.eventName ?? "",
//       "isSessionSkipped": true,
//       "sameLocAsEvent": buildYourEventController.isSameAddressAsEvent.value,
//       "eventStart":
//           buildYourEventController.eventInfoModel.value.eventStart ?? "",
//       "eventEnd": buildYourEventController.eventInfoModel.value.eventEnd ?? "",
//       "venue": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venue ?? ""
//           : sessionCheckInLocation.text,
//       "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine1
//           : address1Controller.text ?? "",
//       "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine2
//           : address2Controller.text ?? "",
//       "venueCity": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueCity
//           : cityController.text ?? "",
//       "venueState": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueState
//           : stateController.text ?? "",
//       "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueZipCode
//           : zipCodeController.text ?? "",
//       "firstName":
//           buildYourEventController.contactInfoModel.value.firstName ?? "",
//       "lastName":
//           buildYourEventController.contactInfoModel.value.lastName ?? "",
//       "mobile": buildYourEventController.contactInfoModel.value.mobile ?? "",
//     };

//     CustomWidgets.showLoader();
//     await DioClient().post(ApiUrls.addSkippedSession, map).then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<SessionInfoModel>.fromJson(
//           value.data,
//           (json) => SessionInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           await DioClient().patch(
//             "${ApiUrls.addSessionIdToEvent}/${response.data?.eventId ?? ""}",
//             {"sessionId": response.data?.sId},
//           ).then((value) {});
//           buildYourEventController.hitGetSessionsApi();
//           SessionInfoModel sessionInfoModel =
//               response.data ?? SessionInfoModel();
//           Get.find<Storage>().storeSessionInfo(sessionInfoModel);
//           buildYourEventController.sessionInfoModel.value = sessionInfoModel;
//           buildYourEventController.sessionIndex.value = 2;
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   viewAllSessionWidget() {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               Stack(
//                 children: [
//                   const Center(
//                     child: CustomText(
//                       text: "Sessions",
//                       fontWeight: FontWeight.w400,
//                       textAlign: TextAlign.center,
//                       textColor: whiteColor,
//                       textSize: 14,
//                     ),
//                   ),
//                   InkWell(
//                     onTap: () {
//                       buildYourEventController.sessionIndex.value = 0;
//                     },
//                     child: Image(
//                       image: const AssetImage("assets/images/ic_back.png"),
//                       height: 4.h,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               SizedBox(
//                 height: 52.h,
//                 child: ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: buildYourEventController.sessionsList.length,
//                     itemBuilder: (context, index) {
//                       SessionInfoModel model =
//                           buildYourEventController.sessionsList[index];
//                       int positionCount = 0;

//                       for (SessionPosition position in model.position ?? []) {
//                         positionCount += (position.positionData ?? []).length;
//                       }

//                       return InkWell(
//                         onTap: () {
//                           buildYourEventController.sessionInfoModel.value =
//                               model;
//                           buildYourEventController.positionDataList.clear();
//                           for (SessionPosition position
//                               in model.position ?? []) {
//                             buildYourEventController.positionDataList
//                                 .addAll(position.positionData ?? []);
//                           }
//                           buildYourEventController.sessionIndex.value = 4;
//                         },
//                         child: Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(15),
//                           margin: const EdgeInsets.only(bottom: 15),
//                           decoration: BoxDecoration(
//                               border: Border.all(color: pinkColor),
//                               borderRadius: BorderRadius.circular(5)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Flexible(
//                                     child: CustomText(
//                                       text: model.sessionName ?? "",
//                                       textColor: whiteColor,
//                                       textSize: 13,
//                                     ),
//                                   ),
//                                   SizedBox(
//                                     width: 2.w,
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.only(top: 4.0),
//                                     child: Image(
//                                       image: const AssetImage(
//                                           "assets/images/ic_star.png"),
//                                       height: 2.h,
//                                     ),
//                                   ),
//                                   SizedBox(
//                                     width: 2.w,
//                                   ),
//                                   CustomText(
//                                     text: "$positionCount Positions",
//                                     textColor: pinkColor,
//                                     fontWeight: FontWeight.w300,
//                                     textSize: 12,
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(
//                                 height: 1.h,
//                               ),
//                               CustomText(
//                                 text:
//                                     "Start from ${model.sessionStart ?? ""} - Ends at ${model.sessionEnd ?? ""}",
//                                 textColor: whiteColor,
//                                 fontWeight: FontWeight.w300,
//                                 textSize: 10,
//                               ),
//                               SizedBox(
//                                 height: 1.5.h,
//                               ),
//                               Row(
//                                 children: [
//                                   InkWell(
//                                     onTap: () {
//                                       _showEditSessionDialog(model);
//                                     },
//                                     child: Image(
//                                       image: const AssetImage(
//                                           "assets/images/ic_edit_admin.png"),
//                                       height: 4.25.h,
//                                     ),
//                                   ),
//                                   SizedBox(
//                                     width: 4.w,
//                                   ),
//                                   InkWell(
//                                     onTap: () {
//                                       _showDeleteSessionDialog(model, index);
//                                     },
//                                     child: Image(
//                                       image: const AssetImage(
//                                           "assets/images/ic_delete_admin.png"),
//                                       height: 4.2.h,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }),
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               Center(
//                 child: SizedBox(
//                   width: 50.w,
//                   child: CustomButton(
//                     onTap: () {
//                       buildYourEventController.sessionIndex.value = 0;
//                       sessionNameController.text = "";
//                       sessionStartDateController.text = "";
//                       sessionEndDateController.text = "";
//                       sessionPointOfContact.text = "";
//                       sessionContactPhoneController.text = "";
//                       sessionCheckInLocation.text =
//                           buildYourEventController.eventInfoModel.value.venue ??
//                               "";
//                       buildYourEventController.isSameAddressAsEvent(true);
//                     },
//                     color: pinkColor,
//                     title: 'Add New Session',
//                     textColor: whiteColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 4.h,
//         ),
//       ],
//     );
//   }

//   void _showEditSessionDialog(SessionInfoModel model) {
//     sessionNameEditController.text =
//         model.sessionName ?? sessionInfo?.sessionName ?? "";
//     sessionStartDateEditController.text = CustomWidgets.formattedStringDateYy(
//         model.sessionStart ?? sessionInfo?.sessionStart ?? "");
//     sessionEndDateEditController.text = CustomWidgets.formattedStringDateYy(
//         model.sessionEnd ?? sessionInfo?.sessionEnd ?? "");
//     sessionPointOfContactEditController.text =
//         model.sessionContactPoint ?? sessionInfo?.sessionContactPoint ?? "";
//     sessionContactPhoneEditController.text =
//         model.mobile ?? sessionInfo?.mobile ?? "";
//     sessionCheckInLocationEditController.text =
//         sessionInfo?.meetingLocation ?? "";

//     address1EditController.text = model.venueAddressLine1 ?? "";
//     address2EditController.text = model.venueAddressLine2 ?? "";
//     cityEditController.text = model.venueCity ?? "";
//     stateEditController.text = model.venueState ?? "";
//     zipCodeEditController.text = model.venueZipCode ?? "";

//     buildYourEventController.isSameAddressAsEvent.value =
//         model.sameLocAsEvent ?? false;

//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Container(
//           width: double.infinity,
//           // height: 66.h,
//           margin: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               color: blackColor,
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: pinkColor, width: 1)),
//           padding: const EdgeInsets.all(15),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Center(
//                   child: CustomText(
//                     text: "Edit Session",
//                     textColor: whiteColor,
//                     textSize: 15,
//                   ),
//                 ),
//                 SizedBox(
//                   height: 1.h,
//                 ),
//                 CustomTextField(
//                   controller: sessionNameEditController,
//                   hintText: "Type here",
//                   heading: "Session name",
//                 ),
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 Row(
//                   children: [
//                     Expanded(
//                         child: InkWell(
//                       onTap: () {
//                         _selectDateEditSession(context, true);
//                       },
//                       child: CustomTextField(
//                           enabled: false,
//                           controller: sessionStartDateEditController,
//                           heading: "Session Start",
//                           hintText: "Select Date",
//                           suffixIcon: "assets/images/ic_calender.png"),
//                     )),
//                     SizedBox(
//                       width: 3.w,
//                     ),
//                     Expanded(
//                         child: InkWell(
//                       onTap: () {
//                         _selectDateEditSession(context, false);
//                       },
//                       child: CustomTextField(
//                           enabled: false,
//                           controller: sessionEndDateEditController,
//                           heading: "Session End",
//                           hintText: "Select Date",
//                           suffixIcon: "assets/images/ic_calender.png"),
//                     )),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 CustomTextField(
//                   controller: sessionPointOfContactEditController,
//                   heading: "Session Point Of Contact",
//                   hintText: "Type here",
//                   textInputAction: TextInputAction.next,
//                 ),
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 CustomTextField(
//                   controller: sessionContactPhoneEditController,
//                   heading: "Contact Phone",
//                   hintText: "Type here",
//                   textInputAction: TextInputAction.next,
//                   maxLength: 12,
//                 ),
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 CustomTextField(
//                   controller: sessionCheckInLocationEditController,
//                   heading: "Meeting Location",
//                   hintText: "Type here",
//                   textInputAction: TextInputAction.done,
//                 ),
//                 SizedBox(
//                   height: 0.5.h,
//                 ),
//                 Obx(
//                   () => !buildYourEventController.isSameAddressAsEvent.value
//                       ? Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Address Line 1",
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w300,
//                                 fontSize: 12.sp,
//                               ),
//                             ),
//                             SizedBox(height: .5.h),
//                             GooglePlaceAutoCompleteTextField(
//                               boxDecoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(5),
//                                 border: Border.all(color: whiteColor),
//                               ),
//                               isCrossBtnShown: false,
//                               textEditingController: address1EditController,
//                               googleAPIKey: ApiUrls.googleBaseUrl,
//                               inputDecoration: InputDecoration(
//                                 border: InputBorder.none,
//                                 hintText: "Type here...",
//                                 hintStyle: TextStyle(
//                                   color: Colors.grey,
//                                   fontSize: isTab() ? 8.sp : 12.sp,
//                                   fontWeight: FontWeight.w400,
//                                 ),
//                               ),
//                               containerHorizontalPadding: 15,
//                               textStyle: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: isTab() ? 8.sp : 12.sp,
//                                 fontWeight: FontWeight.w400,
//                               ),

//                               debounceTime: 800,
//                               // default 600 ms,
//                               isLatLngRequired: true,
//                               getPlaceDetailWithLatLng:
//                                   (Prediction prediction) async {
//                                 log("placeDetails$prediction");
//                                 buildYourEventController.lat.value =
//                                     prediction.lat ?? "";
//                                 buildYourEventController.long.value =
//                                     prediction.lng ?? "";
//                                 List<Placemark> p =
//                                     await placemarkFromCoordinates(
//                                         double.parse(
//                                             buildYourEventController.lat.value),
//                                         double.parse(buildYourEventController
//                                             .long.value));

//                                 if (p.isNotEmpty) {
//                                   Placemark place = p[0];
//                                   cityEditController.text = place.locality ??
//                                       place.administrativeArea ??
//                                       "";
//                                   if (place.country == 'Saudi Arabia') {
//                                     cityEditController.text = 'Riyadh';
//                                   }
//                                   stateEditController.text =
//                                       place.administrativeArea ?? "";
//                                   zipCodeEditController.text =
//                                       place.postalCode ?? "";
//                                 }
//                               },
//                               itemClick: (Prediction prediction) async {
//                                 address1EditController.text =
//                                     prediction.description ?? "";
//                                 address1EditController.selection =
//                                     TextSelection.fromPosition(TextPosition(
//                                         offset: (prediction.description ?? "")
//                                             .length));
//                               },
//                             ),
//                             SizedBox(
//                               height: 1.h,
//                             ),
//                             CustomTextField(
//                               controller: address2EditController,
//                               heading: "Address Line 2",
//                               hintText: "Type here...",
//                               textInputType: TextInputType.text,
//                               textInputAction: TextInputAction.next,
//                             ),
//                             SizedBox(
//                               height: 1.h,
//                             ),
//                             CustomTextField(
//                               controller: cityEditController,
//                               heading: "City",
//                               hintText: "Type here...",
//                               textInputType: TextInputType.text,
//                               textInputAction: TextInputAction.next,
//                             ),
//                             SizedBox(
//                               height: 1.h,
//                             ),
//                             CustomTextField(
//                               heading: "State ",
//                               controller: stateEditController,
//                               hintText: "Type here...",
//                               textInputType: TextInputType.text,
//                               textInputAction: TextInputAction.next,
//                             ),
//                             SizedBox(
//                               width: 1.5.h,
//                             ),
//                             CustomTextField(
//                               heading: "Zip Code",
//                               controller: zipCodeEditController,
//                               hintText: "Type here...",
//                               textInputType: TextInputType.text,
//                               textInputAction: TextInputAction.done,
//                             ),
//                           ],
//                         )
//                       : const SizedBox.shrink(),
//                 ),
//                 SizedBox(
//                   width: 1.5.h,
//                 ),
//                 Row(
//                   children: [
//                     Obx(
//                       () => Checkbox(
//                         visualDensity: VisualDensity.compact,
//                         semanticLabel: "Same as event address",
//                         checkColor: blackColor,
//                         side: const BorderSide(color: whiteColor),
//                         value:
//                             buildYourEventController.isSameAddressAsEvent.value,
//                         onChanged: (value) {
//                           setState(() {
//                             buildYourEventController
//                                 .isSameAddressAsEvent.value = value ?? true;
//                           });
//                         },
//                         activeColor: whiteColor,
//                       ),
//                     ),
//                     SizedBox(
//                       width: 0.01.w,
//                     ),
//                     const Expanded(
//                       child: CustomText(
//                         text: "Use same address as added in event details",
//                         textColor: whiteColor,
//                         textSize: 11,
//                         fontWeight: FontWeight.w400,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 2.h,
//                 ),
//                 SizedBox(
//                   height: 5.h,
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: CustomButton(
//                           onTap: () {
//                             hitUpdateSessionApi(model);
//                           },
//                           color: pinkColor,
//                           title: 'Edit',
//                         ),
//                       ),
//                       SizedBox(
//                         width: 2.w,
//                       ),
//                       Expanded(
//                           child: CustomStrokeBtn(
//                         onTap: () {
//                           Get.back();
//                         },
//                         title: 'Cancel',
//                       ))
//                     ],
//                   ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showDeleteSessionDialog(SessionInfoModel model, int index) {
//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Container(
//           width: double.infinity,
//           height: 23.h,
//           margin: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               color: blackColor,
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: pinkColor, width: 1)),
//           padding: const EdgeInsets.all(15),
//           child: Column(
//             children: [
//               const CustomText(
//                 text: "Delete",
//                 textColor: whiteColor,
//               ),
//               SizedBox(
//                 height: 2.h,
//               ),
//               const CustomText(
//                 text: "Are you sure you want to delete this session?",
//                 textColor: whiteColor,
//                 textAlign: TextAlign.center,
//                 textSize: 12,
//               ),
//               SizedBox(
//                 height: 2.5.h,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                       child: CustomButton(
//                           onTap: () async {
//                             Get.back();
//                             // CustomWidgets.showLoader();
//                             // await DioClient().patch(
//                             //     "${ApiUrls.deleteSession}/${model.sId ?? ""}",
//                             //     {}).then((value) async {
//                             //   Get.back();
//                             //   if (value != null) {
//                             //     if (value.statusCode == 200) {
//                             //       buildYourEventController.sessionsList
//                             //           .removeAt(index);
//                             //       buildYourEventController.sessionsList
//                             //           .refresh();
//                             //       buildYourEventController.hitGetSessionsApi(
//                             //           hideLoader: true);
//                             //     }
//                             //   }
//                             // });
//                             // ask for password
//                             _showPasswordDialog(model, index);
//                           },
//                           color: redColor,
//                           title: "Delete")),
//                   SizedBox(
//                     width: 4.w,
//                   ),
//                   Expanded(
//                       child: CustomStrokeBtn(
//                           onTap: () {
//                             Get.back();
//                           },
//                           title: "Cancel"))
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showUpdatePositionDialog(PositionInfoDataModel model, int index) {
//     positionStartDateEditController.text =
//         CustomWidgets.formattedStringDateYy(model.startDate ?? "");
//     timeInEditController.text = CustomWidgets.utcToTimezone(
//         model.timeIn ?? "",
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     timeEndEditController.text = CustomWidgets.utcToTimezone(
//         model.timeOut ?? "",
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     quantityEditController.text = (model.quantity ?? 0).toString();
//     buildYourEventController.complexityEdit.value = model.complexity ?? "";

//     log(model.selectOption ?? "");

//     if (model.selectOption != null) {
//       if ((model.selectOption ?? "").contains("meal") ||
//           (model.selectOption ?? "").contains("Meal")) {
//         buildYourEventController.radioOptionEdit.value = 0;
//       } else {
//         buildYourEventController.radioOptionEdit.value = 1;
//       }
//     }
//     buildYourEventController.attireEdit.value = model.attire ?? "";
//     additionalEditCommentController.text = model.additionalComments ?? "";
//     buildYourEventController.isOverNightShift.value =
//         model.overNightShift ?? false;

//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Obx(() {
//           return Container(
//             width: double.infinity,
//             height: 80.h,
//             margin: const EdgeInsets.all(15),
//             decoration: BoxDecoration(
//                 color: blackColor,
//                 borderRadius: BorderRadius.circular(6),
//                 border: Border.all(color: pinkColor, width: 1)),
//             padding: const EdgeInsets.all(15),
//             child: Center(
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     const Center(
//                       child: CustomText(
//                         text: "Update Position",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 14,
//                       ),
//                     ),
//                     SizedBox(
//                       height: 1.5.h,
//                     ),
//                     SizedBox(
//                       width: double.infinity,
//                       child: AbsorbPointer(
//                         absorbing: true,
//                         child: CustomSearchableDropdown(
//                           items: onboardingController.positionsList,
//                           selectedPositionModel:
//                               Positions(positionName: model.positionName ?? ""),
//                           onChanged: (value) {
//                             WidgetsBinding.instance
//                                 .addPostFrameCallback((_) async {
//                               buildYourEventController.selectedPositions.value =
//                                   value;
//                             });
//                           },
//                           isDisableText: true,
//                         ),
//                       ),
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     InkWell(
//                       onTap: () {
//                         _selectDatePositionEdit(context, true);
//                       },
//                       child: CustomTextField(
//                         heading: "Start Date  ",
//                         controller: positionStartDateEditController,
//                         hintText: "Type here...",
//                         suffixIcon: 'assets/images/ic_calender.png',
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.next,
//                         enabled: false,
//                       ),
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                             child: InkWell(
//                           onTap: () {
//                             _selectTimeEdit(context, true);
//                           },
//                           child: CustomTextField(
//                               controller: timeInEditController,
//                               enabled: false,
//                               heading: "Time In ",
//                               hintText: "Select Time",
//                               suffixIcon: "assets/images/ic_white_clock.png"),
//                         )),
//                         SizedBox(
//                           width: 3.w,
//                         ),
//                         Expanded(
//                             child: InkWell(
//                           onTap: () {
//                             _selectTimeEdit(context, false);
//                           },
//                           child: CustomTextField(
//                               controller: timeEndEditController,
//                               heading: "Time End ",
//                               enabled: false,
//                               hintText: "Select Time",
//                               suffixIcon: "assets/images/ic_white_clock.png"),
//                         )),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                             child: CustomTextField(
//                           controller: quantityEditController,
//                           heading: "Quantity",
//                           textInputType: TextInputType.number,
//                           hintText: "0",
//                           enabled: false,
//                           isDisableText: true,
//                         )),
//                         SizedBox(
//                           width: 3.w,
//                         ),
//                         Expanded(
//                             child: CustomDropdownButton(
//                           items: const ["None", "Low", "Medium", "High"],
//                           onChanged: (value) {
//                             buildYourEventController.complexityEdit.value =
//                                 value ?? "";
//                           },
//                           heading: "Complexity",
//                           selectedValue:
//                               buildYourEventController.complexityEdit.value,
//                         )),
//                       ],
//                     ),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const CustomText(
//                             text: "OverNight",
//                             textSize: 12,
//                             textColor: whiteColor),
//                         Transform.scale(
//                           scale: 1.2,
//                           child: Obx(
//                             () => Checkbox(
//                               shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(5)),
//                               visualDensity: VisualDensity.compact,
//                               side: const BorderSide(color: pinkColor),
//                               activeColor: pinkColor,
//                               checkColor: whiteColor,
//                               value: buildYourEventController
//                                   .isOverNightShift.value,
//                               onChanged: (value) {
//                                 buildYourEventController
//                                     .isOverNightShift.value = value!;
//                               },
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     const CustomText(
//                       text: "Select An Option",
//                       textSize: 12,
//                       fontWeight: FontWeight.w300,
//                       textColor: whiteColor,
//                     ),
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               buildYourEventController.radioOptionEdit.value =
//                                   0;
//                             },
//                             child: Row(
//                               children: [
//                                 Container(
//                                     height: 2.2.h,
//                                     width: 2.2.h,
//                                     decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5)),
//                                     child: Container(
//                                       height: 2.h,
//                                       width: 2.h,
//                                       decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOptionEdit.value ==
//                                                   0
//                                               ? pinkColor
//                                               : Colors.transparent),
//                                     )),
//                                 CustomText(
//                                   text: "  Meal Provided",
//                                   textSize: 12,
//                                   fontWeight: FontWeight.w300,
//                                   textColor: buildYourEventController
//                                               .radioOptionEdit.value ==
//                                           0
//                                       ? pinkColor
//                                       : whiteColor,
//                                 )
//                               ],
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           height: 1.h,
//                         ),
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               buildYourEventController.radioOptionEdit.value =
//                                   1;
//                             },
//                             child: Row(
//                               children: [
//                                 Container(
//                                     height: 2.2.h,
//                                     width: 2.2.h,
//                                     decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5)),
//                                     child: Container(
//                                       height: 2.h,
//                                       width: 2.h,
//                                       decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOptionEdit.value ==
//                                                   1
//                                               ? pinkColor
//                                               : Colors.transparent),
//                                     )),
//                                 CustomText(
//                                   text: "  1 Hour Walkaway",
//                                   textSize: 12,
//                                   fontWeight: FontWeight.w300,
//                                   textColor: buildYourEventController
//                                               .radioOptionEdit.value ==
//                                           1
//                                       ? pinkColor
//                                       : whiteColor,
//                                 )
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     CustomDropdownButton(
//                       items: const [
//                         "Blacks (Shorts OK)",
//                         "Tech Blacks",
//                         "Dress Blacks",
//                         "Show Blacks"
//                       ],
//                       onChanged: (value) {
//                         buildYourEventController.attireEdit.value = value ?? "";
//                       },
//                       heading: "Attire",
//                       selectedValue: buildYourEventController.attireEdit.value,
//                       suggestion: 'Select Attire',
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     CustomTextField(
//                       controller: additionalEditCommentController,
//                       heading: "Additional Comment",
//                       hintText: "Type here...",
//                       textInputAction: TextInputAction.next,
//                       maxLength: 100,
//                     ),
//                     SizedBox(
//                       height: 1.5.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: CustomButton(
//                               onTap: () {
//                                 Get.back();
//                                 hitUpdatePositionApi(model, model.sId ?? "",
//                                     model.positionName ?? "", index);
//                               },
//                               color: pinkColor,
//                               title: "Update Position"),
//                         ),
//                         SizedBox(
//                           width: 2.w,
//                         ),
//                         Expanded(
//                           child: CustomStrokeBtn(
//                               onTap: () {
//                                 Get.back();
//                               },
//                               title: "Cancel"),
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }

//   hitUpdatePositionApi(PositionInfoDataModel model, String positionId,
//       String positionName, int index) async {
//     /// On Update Time this should be not required.
//     /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
//       log("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
//       CustomWidgets.errorSnackBar(content: "Please select position");
//       return;
//     }*/
//     if (positionStartDateEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select start date");
//       return;
//     }
//     if (timeInEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select time in");
//       return;
//     }
//     if (timeEndEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select time end");
//       return;
//     }
//     if (quantityEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter quantity");
//       return;
//     }
//     // if (additionalEditCommentController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
//     //   return;
//     // }

//     String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
//         .parse(positionStartDateEditController.text.trim()));
//     String timeIn = CustomWidgets.convertToUtc(
//         timeInEditController.text.trim(),
//         DateTime.parse(startDate),
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     String timeOut = CustomWidgets.convertToUtc(
//         timeEndEditController.text.trim(),
//         DateTime.parse(startDate),
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     // String timeIn = CustomWidgets.combineDateAndTime(
//     //     startDate, timeInEditController.text.toString());
//     // String timeOut = CustomWidgets.combineDateAndTime(
//     //     startDate, timeEndEditController.text.toString());

//     List positions = [];
//     positions.add({
//       "id": model.sId ?? "",
//       "positionId": model.positionId ?? "",
//       "positionName": model.positionName ?? "",
//       "startDate": startDate,
//       "timeIn": timeIn,
//       "timeOut": timeOut,
//       "quantity": int.parse(quantityEditController.text.trim()),
//       "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
//       "selectOption": buildYourEventController.radioOptionEdit.value == -1
//           ? "NA"
//           : buildYourEventController.radioOptionEdit.value == 0
//               ? "meal provided"
//               : "1 hour walk away",
//       "additionalComments": additionalEditCommentController.text.trim(),
//       "attire": buildYourEventController.attireEdit.value,
//       "overNightShift": buildYourEventController.isOverNightShift.value
//     });

//     var map = {
//       // "id": model.sId ?? "",
//       // "positionId": model.positionId ?? "",
//       // "positionName": model.positionName ?? "",
//       // "startDate": startDate,
//       // "timeIn": timeIn,
//       // "timeOut": timeOut,
//       // "quantity": int.parse(quantityEditController.text.trim()),
//       // "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
//       // "selectOption": buildYourEventController.radioOptionEdit.value == 0
//       //     ? "meal provided"
//       //     : "1 hour walk away",
//       // "additionalComments": additionalEditCommentController.text.trim(),
//       // "attire": buildYourEventController.attireEdit.value,
//       // "overNightShift": isOverNightShift.value
//       "positions": positions,
//     };

//     CustomWidgets.showLoader();
//     await DioClient()
//         .put(
//             "${ApiUrls.updateMultiplePositions}/?sessionId=${buildYourEventController.sessionInfoModel.value.sId}",
//             map)
//         .then((value) async {
//       Get.back();
//       if (value != null) {
//         CustomWidgets.successSnackBar(content: "Position updated");
//         model.positionName = model.positionName;
//         model.startDate = positionStartDateEditController.text.trim();
//         model.timeIn = timeInEditController.text.trim();
//         model.timeOut = timeEndEditController.text.trim();
//         model.quantity = int.parse(quantityEditController.text.trim());
//         model.complexity = buildYourEventController.complexityEdit.value;
//         model.selectOption = buildYourEventController.radioOptionEdit.value == 0
//             ? "Meal Provided"
//             : "1 Hour Walkaway";
//         model.additionalComments = additionalEditCommentController.text.trim();
//         model.attire = buildYourEventController.attireEdit.value;
//         updatePositionDataList(value.data["updatedPositions"]);

//         buildYourEventController.positionDataList[index] = model;
//         buildYourEventController.positionDataList.refresh();
//         buildYourEventController.attireEdit.value = "";
//         buildYourEventController.hitGetSessionsApi(hideLoader: true);
//       }
//     });
//   }

//   void _showDeletePositionDialog(PositionInfoDataModel model, int index) {
//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Container(
//           width: double.infinity,
//           height: 24.h,
//           margin: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               color: blackColor,
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: pinkColor, width: 1)),
//           padding: const EdgeInsets.all(15),
//           child: Column(
//             children: [
//               const CustomText(
//                 text: "Delete",
//                 textColor: whiteColor,
//               ),
//               SizedBox(
//                 height: 2.h,
//               ),
//               const CustomText(
//                 text: "Are you sure you want to delete this position?",
//                 textColor: whiteColor,
//                 textAlign: TextAlign.center,
//                 textSize: 12,
//               ),
//               SizedBox(
//                 height: 2.5.h,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                       child: CustomButton(
//                           onTap: () async {
//                             Get.back();
//                             CustomWidgets.showLoader();
//                             await DioClient().patch(
//                                 "${ApiUrls.deleteMultiplePositions}?eventId=${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId ?? buildYourEventController.eventId.value ?? ""}",
//                                 // "${ApiUrls.deletePosition}?sessionId=${buildYourEventController.sessionInfoModel.value.sId}&id=${model.sId ?? ""}",
//                                 {}).then((value) async {
//                               Get.back();
//                               if (value != null) {
//                                 buildYourEventController.positionDataList
//                                     .removeAt(index);
//                                 buildYourEventController.positionDataList
//                                     .refresh();
//                                 buildYourEventController.hitGetSessionsApi(
//                                     hideLoader: true);
//                               }
//                             });
//                           },
//                           color: redColor,
//                           title: "Delete")),
//                   SizedBox(
//                     width: 4.w,
//                   ),
//                   Expanded(
//                       child: CustomStrokeBtn(
//                           onTap: () {
//                             Get.back();
//                           },
//                           title: "Cancel"))
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   DateTime selectedDateEditSession = DateTime.now();

//   Future<void> _selectDateEditSession(
//       BuildContext context, bool fromDate) async {
//     final DateTime? picked = await showDatePicker(
//         context: context,
//         initialDate: selectedDate,
//         firstDate: selectedDate,
//         lastDate: endDate);
//     if (picked != null && picked != selectedDateEditSession) {
//       setState(() {
//         selectedDateEditSession = picked;
//         if (fromDate) {
//           sessionStartDateEditController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDateEditSession.toIso8601String());
//         } else {
//           sessionEndDateEditController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDateEditSession.toIso8601String());
//         }
//       });
//     }
//   }

//   viewAllPositionsForSessionWidget() {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               Stack(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Center(
//                         child: CustomText(
//                           text: buildYourEventController
//                                   .sessionInfoModel.value.sessionName ??
//                               "",
//                           fontWeight: FontWeight.w400,
//                           textAlign: TextAlign.center,
//                           textColor: whiteColor,
//                           textSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                   InkWell(
//                     onTap: () {
//                       buildYourEventController.sessionIndex.value = 1;
//                     },
//                     child: Image(
//                       image: const AssetImage("assets/images/ic_back.png"),
//                       height: 4.h,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               // CustomText(
//               //   text: "Positions",
//               //   fontWeight: FontWeight.w400,
//               //   textAlign: TextAlign.center,
//               //   textColor: whiteColor,
//               //   textSize: 14,
//               // ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           setState(() {
//                             // buildYourEventController.isAllPositionEnable.value =
//                             //     !buildYourEventController
//                             //         .isAllPositionEnable.value;
//                             bool newValue = !buildYourEventController
//                                 .isAllPositionEnable.value;
//                             buildYourEventController.isAllPositionEnable.value =
//                                 newValue;

//                             // Update all positions
//                             if (newValue) {
//                               buildYourEventController
//                                   .positionsSelectionCreatEvent
//                                   .addAll(buildYourEventController
//                                       .positionDataList
//                                       .where((e) => !buildYourEventController
//                                           .positionsSelectionCreatEvent
//                                           .contains(e)));
//                             } else {
//                               buildYourEventController
//                                   .positionsSelectionCreatEvent
//                                   .clear();
//                             }
//                           });
//                         },
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             // sortedPositionsDetailsList
//                             //             .where((e) => buildYourEventController
//                             //                 .positionsSelection
//                             //                 .contains(e))
//                             //             .isNotEmpty
//                             (buildYourEventController.isAllPositionEnable.value)
//                                 ? Image(
//                                     image: const AssetImage(
//                                         "assets/images/ic_pink_check_box.png"),
//                                     height: 2.h,
//                                   )
//                                 : Container(
//                                     height: 2.h,
//                                     width: 2.h,
//                                     decoration: BoxDecoration(
//                                         border: Border.all(color: pinkColor),
//                                         borderRadius: BorderRadius.circular(4)),
//                                   ),
//                             SizedBox(
//                               width: 2.w,
//                             ),
//                           ],
//                         ),
//                       ),
//                       const CustomText(
//                         text: "Positions",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 14,
//                       ),
//                     ],
//                   ),
//                   if (buildYourEventController.isAllPositionEnable.value ||
//                       buildYourEventController.positionDataList
//                           .where((e) => buildYourEventController
//                               .positionsSelectionCreatEvent
//                               .contains(e))
//                           .isNotEmpty)
//                     InkWell(
//                       onTap: () {
//                         _showEditMultiplePositionDialog(
//                             buildYourEventController
//                                     .positionsSelectionCreatEvent
//                                 as List<PositionInfoDataModel>,
//                             sessionInfo ??
//                                 buildYourEventController
//                                     .sessionInfoModel.value);
//                       },
//                       child: Image(
//                         image:
//                             const AssetImage("assets/images/ic_edit_admin.png"),
//                         height: 3.h,
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               buildYourEventController.positionDataList.isEmpty
//                   ? const CustomText(
//                       text: "No positions added yet",
//                       textColor: whiteColor,
//                       textSize: 12,
//                     )
//                   : ListView.builder(
//                       physics: const NeverScrollableScrollPhysics(),
//                       shrinkWrap: true,
//                       itemCount:
//                           buildYourEventController.positionDataList.isNotEmpty
//                               ? buildYourEventController.positionDataList.length
//                               : positionInfo?.positionData?.length,
//                       itemBuilder: (context, index) {
//                         PositionInfoDataModel model =
//                             buildYourEventController.positionDataList[index];
//                         bool isSelected = buildYourEventController
//                             .positionsSelectionCreatEvent
//                             .contains(buildYourEventController
//                                 .positionDataList[index]);
//                         return Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(10),
//                           margin: const EdgeInsets.only(bottom: 8),
//                           decoration: BoxDecoration(
//                               border: Border.all(color: whiteColor),
//                               borderRadius: BorderRadius.circular(5)),
//                           child: Column(
//                             children: [
//                               InkWell(
//                                 onTap: () {
//                                   bool isExpand = model.isExpand ?? false;
//                                   isExpand = !isExpand;
//                                   model.isExpand = isExpand;
//                                   buildYourEventController.positionDataList
//                                       .refresh();
//                                 },
//                                 child: Row(
//                                   children: [
//                                     Padding(
//                                       padding: const EdgeInsets.only(right: 5),
//                                       child: InkWell(
//                                         onTap: () {
//                                           setState(() {
//                                             if (isSelected) {
//                                               buildYourEventController
//                                                   .positionsSelectionCreatEvent
//                                                   .remove(
//                                                       buildYourEventController
//                                                               .positionDataList[
//                                                           index]);
//                                             } else {
//                                               buildYourEventController
//                                                   .positionsSelectionCreatEvent
//                                                   .add(buildYourEventController
//                                                       .positionDataList[index]);
//                                             }
//                                             // Update "All Positions" state
//                                             buildYourEventController
//                                                 .isAllPositionEnable(
//                                                     buildYourEventController
//                                                             .selectedPositions
//                                                             .length ==
//                                                         buildYourEventController
//                                                             .positionDataList
//                                                             .length);
//                                           });
//                                         },
//                                         child: Row(
//                                           children: [
//                                             buildYourEventController
//                                                     .positionsSelectionCreatEvent
//                                                     .contains(
//                                                         buildYourEventController
//                                                                 .positionDataList[
//                                                             index])
//                                                 ? Image(
//                                                     image: const AssetImage(
//                                                         "assets/images/ic_pink_check_box.png"),
//                                                     height: 2.h,
//                                                   )
//                                                 : Container(
//                                                     height: 2.h,
//                                                     width: 2.h,
//                                                     decoration: BoxDecoration(
//                                                         border: Border.all(
//                                                             color: pinkColor),
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(4)),
//                                                   ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                     Expanded(
//                                         child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         CustomText(
//                                           text: model.positionName ?? "",
//                                           textColor: whiteColor,
//                                           textSize: 10,
//                                         ),
//                                         CustomText(
//                                           text:
//                                               "${model.startDate ?? ""} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
//                                           textColor: whiteColor,
//                                           textSize: 8,
//                                         )
//                                       ],
//                                     )),
//                                     Expanded(
//                                         child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.end,
//                                       children: [
//                                         Column(
//                                           children: [
//                                             Row(
//                                               children: [
//                                                 CustomText(
//                                                   text: "Info: ",
//                                                   textColor:
//                                                       whiteColor.withAlpha(90),
//                                                   textSize: 8,
//                                                 ),
//                                                 CustomText(
//                                                   text:
//                                                       model.selectOption ?? "",
//                                                   textColor: whiteColor,
//                                                   textSize: 8,
//                                                 )
//                                               ],
//                                             ),
//                                             Row(
//                                               children: [
//                                                 CustomText(
//                                                   text: "Quantity: ",
//                                                   textColor:
//                                                       whiteColor.withAlpha(90),
//                                                   textSize: 8,
//                                                 ),
//                                                 CustomText(
//                                                   text:
//                                                       "${model.quantity ?? 0} Seats",
//                                                   textColor: whiteColor,
//                                                   textSize: 8,
//                                                 )
//                                               ],
//                                             ),
//                                           ],
//                                         ),
//                                         SizedBox(
//                                           width: 2.w,
//                                         ),
//                                         Transform.rotate(
//                                           angle: (model.isExpand ?? false)
//                                               ? -80 * math.pi / 80
//                                               : 0,
//                                           child: Image(
//                                             image: const AssetImage(
//                                                 'assets/images/ic_arrow_down.png'),
//                                             height: 3.h,
//                                           ),
//                                         )
//                                       ],
//                                     )),
//                                   ],
//                                 ),
//                               ),
//                               Visibility(
//                                   visible: model.isExpand ?? false,
//                                   child: Column(
//                                     children: [
//                                       Divider(
//                                         color: pinkColor,
//                                         height: 2.h,
//                                       ),
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: Row(
//                                               children: [
//                                                 const CustomText(
//                                                   text: "Date Start: ",
//                                                   textColor: pinkColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                                 CustomText(
//                                                   text: CustomWidgets
//                                                       .formattedStringDateYy(
//                                                           model.startDate ??
//                                                               ""),
//                                                   textColor: whiteColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.end,
//                                               children: [
//                                                 InkWell(
//                                                   onTap: () {
//                                                     for (Positions position
//                                                         in onboardingController
//                                                             .positionsList) {
//                                                       if (position.sId ==
//                                                           model.positionId) {
//                                                         buildYourEventController
//                                                             .positionData
//                                                             .value = position;
//                                                       }
//                                                     }
//                                                     _showUpdatePositionDialog(
//                                                         model, index);
//                                                   },
//                                                   child: Image(
//                                                     image: const AssetImage(
//                                                         "assets/images/ic_edit_admin.png"),
//                                                     height: 3.h,
//                                                   ),
//                                                 ),
//                                                 SizedBox(
//                                                   width: 2.w,
//                                                 ),
//                                                 InkWell(
//                                                   onTap: () {
//                                                     _showDeletePositionDialog(
//                                                         model, index);
//                                                   },
//                                                   child: Image(
//                                                     image: const AssetImage(
//                                                         "assets/images/ic_delete_admin.png"),
//                                                     height: 3.h,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       Divider(
//                                         color: pinkColor,
//                                         height: 2.h,
//                                       ),
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: Row(
//                                               children: [
//                                                 const CustomText(
//                                                   text: "Time In: ",
//                                                   textColor: pinkColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                                 CustomText(
//                                                   text: CustomWidgets.utcToTimezone(
//                                                       (model.timeIn ?? ""),
//                                                       buildYourEventController
//                                                               .eventInfoModel
//                                                               .value
//                                                               .eventTimezone ??
//                                                           eventInfo
//                                                               ?.eventTimezone ??
//                                                           ""),
//                                                   textColor: whiteColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Row(
//                                               children: [
//                                                 const CustomText(
//                                                   text: "Time Out: ",
//                                                   textColor: pinkColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                                 CustomText(
//                                                   text: CustomWidgets.utcToTimezone(
//                                                       (model.timeOut ?? ""),
//                                                       buildYourEventController
//                                                               .eventInfoModel
//                                                               .value
//                                                               .eventTimezone ??
//                                                           eventInfo
//                                                               ?.eventTimezone ??
//                                                           ""),
//                                                   textColor: whiteColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       Divider(
//                                         color: pinkColor,
//                                         height: 2.h,
//                                       ),
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: Row(
//                                               children: [
//                                                 const CustomText(
//                                                   text: "Complexity: ",
//                                                   textColor: pinkColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                                 CustomText(
//                                                   text: model.complexity ?? "",
//                                                   textColor: whiteColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Row(
//                                               children: [
//                                                 const CustomText(
//                                                   text: "Attire: ",
//                                                   textColor: pinkColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                                 CustomText(
//                                                   text: model.attire ?? "",
//                                                   textColor: whiteColor,
//                                                   textSize: 10,
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       Divider(
//                                         color: pinkColor,
//                                         height: 2.h,
//                                       ),
//                                       Row(
//                                         children: [
//                                           const CustomText(
//                                             text: "Info: ",
//                                             textColor: pinkColor,
//                                             textSize: 10,
//                                             fontWeight: FontWeight.w400,
//                                           ),
//                                           CustomText(
//                                             text: model.selectOption ?? "",
//                                             textColor: whiteColor,
//                                             textSize: 10,
//                                             fontWeight: FontWeight.w400,
//                                           ),
//                                         ],
//                                       ),
//                                       Divider(
//                                         color: pinkColor,
//                                         height: 2.h,
//                                       ),
//                                       Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           const CustomText(
//                                             text: "Comment: ",
//                                             textColor: pinkColor,
//                                             textSize: 10,
//                                             fontWeight: FontWeight.w400,
//                                           ),
//                                           Expanded(
//                                             child: CustomText(
//                                               text: model.additionalComments ??
//                                                   "",
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ))
//                             ],
//                           ),
//                         );
//                       }),
//               SizedBox(
//                 height: 2.h,
//               ),
//               Center(
//                 child: SizedBox(
//                   width: 25.h,
//                   child: CustomButton(
//                       onTap: () {
//                         buildYourEventController.sessionIndex.value = 2;
//                       },
//                       color: pinkColor,
//                       title: "Add Position"),
//                 ),
//               )
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 3.h,
//         ),
//       ],
//     );
//   }

//   hitUpdateSessionApi(SessionInfoModel model) async {
//     if (sessionNameEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter session name");
//       return;
//     }
//     if (sessionStartDateEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select start date");
//       return;
//     }
//     if (sessionEndDateEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please select end date");
//       return;
//     }
//     if (sessionPointOfContactEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(
//           content: "Please enter session point of contact");
//       return;
//     }
//     if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
//       if (sessionContactPhoneEditController.text.length < 10) {
//         CustomWidgets.errorSnackBar(
//             content: "Please enter valid contact phone");
//         return false;
//       }
//     }
//     if (sessionCheckInLocationEditController.text.trim().isEmpty) {
//       CustomWidgets.errorSnackBar(content: "Please enter meeting location");
//       return;
//     }
//     if (buildYourEventController.isSameAddressAsEvent.value == false) {
//       // if (address1EditController.text.trim().isEmpty) {
//       //   CustomWidgets.errorSnackBar(content: "Please enter venue");
//       //   return;
//       // }
//       if (address1EditController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
//         return;
//       }
//       if (cityEditController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue city");
//         return;
//       }
//       if (stateEditController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue state");
//         return;
//       }
//       if (zipCodeEditController.text.trim().isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
//         return;
//       }
//     }

//     String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
//         .parse(sessionStartDateEditController.text.trim()));
//     String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
//         .parse(sessionEndDateEditController.text.trim()));

//     var map = {
//       "sessionName": sessionNameEditController.text.trim(),
//       "sessionStart": startDate.replaceAll("/", "-"),
//       "sessionEnd": endDate.replaceAll("/", "-"),
//       "sameLocAsEvent": !buildYourEventController.isSameAddressAsEvent.value,
//       "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
//       "mobile": sessionContactPhoneEditController.text.trim(),
//       "meetingLocation": sessionCheckInLocationEditController.text.trim(),
//       "venue": buildYourEventController.eventInfoModel.value.venue ?? "",
//       "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine1 ??
//               eventInfo?.venueAddressLine1
//           : address1EditController.text.trim(),
//       "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueAddressLine2 ??
//               eventInfo?.venueAddressLine2
//           : address2EditController.text.trim(),
//       "venueCity": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueCity ??
//               eventInfo?.venueCity
//           : cityEditController.text.trim(),
//       "venueState": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueState ??
//               eventInfo?.venueState
//           : stateEditController.text.trim(),
//       "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
//           ? buildYourEventController.eventInfoModel.value.venueZipCode ??
//               eventInfo?.venueZipCode
//           : zipCodeEditController.text.trim(),
//     };

//     CustomWidgets.showLoader();
//     await DioClient()
//         .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
//         .then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<SessionInfoModel>.fromJson(
//           value.data,
//           (json) => SessionInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           Get.back();
//           buildYourEventController.hitGetSessionsApi();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   addPositionWidget() {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               CustomButton(
//                   onTap: () {
//                     buildYourEventController.sessionIndex.value = 1;
//                   },
//                   color: pinkColor,
//                   title: "View Sessions"),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               Stack(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 50),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Center(
//                           child: CustomText(
//                             text: "Sessions",
//                             fontWeight: FontWeight.w400,
//                             textAlign: TextAlign.center,
//                             textColor: whiteColor,
//                             textSize: 14,
//                           ),
//                         ),
//                         Container(
//                           color: pinkColor,
//                           height: 3.h,
//                           width: 2,
//                           margin: const EdgeInsets.symmetric(horizontal: 10),
//                         ),
//                         Flexible(
//                           child: Column(
//                             children: [
//                               CustomText(
//                                 text: buildYourEventController
//                                         .sessionInfoModel.value.sessionName ??
//                                     "",
//                                 fontWeight: FontWeight.w300,
//                                 textAlign: TextAlign.center,
//                                 textColor: whiteColor,
//                                 textSize: 11,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   InkWell(
//                     onTap: () {
//                       buildYourEventController.sessionIndex.value = 1;
//                     },
//                     child: Image(
//                       image: const AssetImage("assets/images/ic_back.png"),
//                       height: 4.h,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               SizedBox(
//                 width: double.infinity,
//                 child: CustomSearchableDropdown(
//                   items: onboardingController.positionsList,
//                   onChanged: (value) {
//                     buildYourEventController.selectedPositions.value = value;
//                   },
//                 ),
//               ),
//               SizedBox(
//                 height: 0.8.h,
//               ),
//               ListView.builder(
//                 physics: const NeverScrollableScrollPhysics(),
//                 shrinkWrap: true,
//                 itemCount: _fieldsList.length,
//                 itemBuilder: (context, index) => _buildField(index),
//               ),
//               // From Here to Below
//               // Row(
//               //   children: [
//               //     Expanded(
//               //       child: InkWell(
//               //         onTap: () {
//               //           _selectDatePosition(context, true);
//               //         },
//               //         child: CustomTextField(
//               //           heading: "Start Date  ",
//               //           controller: positionStartDateController,
//               //           hintText: "Type here...",
//               //           suffixIcon: 'assets/images/ic_calender.png',
//               //           textInputType: TextInputType.text,
//               //           textInputAction: TextInputAction.next,
//               //           enabled: false,
//               //         ),
//               //       ),
//               //     ),
//               //     SizedBox(
//               //       width: 3.w,
//               //     ),
//               //     Expanded(
//               //         child: CustomTextField(
//               //       controller: quantityController,
//               //       heading: "Quantity",
//               //       textInputType: TextInputType.number,
//               //       hintText: "0",
//               //     )),
//               //   ],
//               // ),
//               // SizedBox(
//               //   height: 0.9.h,
//               // ),
//               // Row(
//               //   children: [
//               //     Expanded(
//               //         child: InkWell(
//               //       onTap: () {
//               //         _selectTime(context, true);
//               //       },
//               //       child: CustomTextField(
//               //           controller: timeInController,
//               //           enabled: false,
//               //           heading: "Time In ",
//               //           hintText: "Select Time",
//               //           suffixIcon: "assets/images/ic_white_clock.png"),
//               //     )),
//               //     SizedBox(
//               //       width: 3.w,
//               //     ),
//               //     Expanded(
//               //         child: InkWell(
//               //       onTap: () {
//               //         _selectTime(context, false);
//               //       },
//               //       child: CustomTextField(
//               //           controller: timeEndController,
//               //           heading: "Time End ",
//               //           enabled: false,
//               //           hintText: "Select Time",
//               //           suffixIcon: "assets/images/ic_white_clock.png"),
//               //     )),
//               //   ],
//               // ),
//               // SizedBox(
//               //   height: 0.9.h,
//               // ),
//               // Row(
//               //   crossAxisAlignment: CrossAxisAlignment.center,
//               //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //   children: [
//               //     // SizedBox(
//               //     //   width: 3.w,
//               //     // ),
//               //     Column(
//               //       crossAxisAlignment: CrossAxisAlignment.start,
//               //       children: [
//               //         CustomText(
//               //             text: "OverNight",
//               //             textSize: 12,
//               //             textColor: whiteColor),
//               //         Transform.scale(
//               //           scale: 1.2,
//               //           child: Checkbox(
//               //               shape: RoundedRectangleBorder(
//               //                   borderRadius: BorderRadius.circular(5)),
//               //               visualDensity: VisualDensity.compact,
//               //               side: BorderSide(color: pinkColor),
//               //               activeColor: pinkColor,
//               //               checkColor: whiteColor,
//               //               value: buildYourEventController.isOverNight.value,
//               //               onChanged: (value) {
//               //                 buildYourEventController.isOverNight.value =
//               //                     value ?? false;
//               //               }),
//               //         ),
//               //       ],
//               //     ),
//               //     Row(
//               //       children: [
//               //         InkWell(
//               //           onTap: () {
//               //             // _showDeleteSessionDialog(model, index);
//               //           },
//               //           child: Image(
//               //             image:
//               //                 const AssetImage("assets/images/ic_square.png"),
//               //             height: 5.2.h,
//               //           ),
//               //         ),
//               //         SizedBox(
//               //           width: 3.w,
//               //         ),
//               //         InkWell(
//               //           onTap: () {
//               //             // _showDeleteSessionDialog(model, index);
//               //           },
//               //           child: Image(
//               //             image: const AssetImage(
//               //                 "assets/images/ic_delete_admin.png"),
//               //             height: 5.2.h,
//               //           ),
//               //         ),
//               //       ],
//               //     ),
//               //   ],
//               // ),

//               //till here we need to make Dynamic
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               Row(
//                 children: [
//                   // Expanded(
//                   //     child: CustomTextField(
//                   //   controller: quantityController,
//                   //   heading: "Quantity",
//                   //   textInputType: TextInputType.number,
//                   //   hintText: "0",
//                   // )),
//                   // SizedBox(
//                   //   width: 3.w,
//                   // ),
//                   Expanded(
//                       child: CustomDropdownButton(
//                     items: const ["None", "Low", "Medium", "High"],
//                     onChanged: (value) {
//                       buildYourEventController.complexity.value = value ?? "";
//                     },
//                     heading: "Complexity",
//                     selectedValue: buildYourEventController.complexity.value,
//                   )),
//                   if (buildYourEventController.selectedPositions.isNotEmpty)
//                     Expanded(
//                         child: TextButton(
//                             onPressed: () {
//                               _showManagePositionsDialog(context);
//                             },
//                             child: const CustomText(
//                               text: "Manage Positions in Depth",
//                               textColor: pinkColor,
//                               textSize: 13,
//                               textAlign: TextAlign.center,
//                             )))
//                 ],
//               ),
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               const CustomText(
//                 text: "Select An Option",
//                 textSize: 12,
//                 fontWeight: FontWeight.w300,
//                 textColor: whiteColor,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                     child: InkWell(
//                       onTap: () {
//                         buildYourEventController.radioOption.value = 0;
//                       },
//                       child: Row(
//                         children: [
//                           Container(
//                               height: 2.2.h,
//                               width: 2.2.h,
//                               decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   border: Border.all(
//                                       color: whiteColor, width: 1.5)),
//                               child: Container(
//                                 height: 2.h,
//                                 width: 2.h,
//                                 decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: buildYourEventController
//                                                 .radioOption.value ==
//                                             0
//                                         ? pinkColor
//                                         : Colors.transparent),
//                               )),
//                           CustomText(
//                             text: "  Meal Provided",
//                             textSize: 12,
//                             fontWeight: FontWeight.w300,
//                             textColor:
//                                 buildYourEventController.radioOption.value == 0
//                                     ? pinkColor
//                                     : whiteColor,
//                           )
//                         ],
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 1.h,
//                   ),
//                   Expanded(
//                     child: InkWell(
//                       onTap: () {
//                         buildYourEventController.radioOption.value = 1;
//                       },
//                       child: Row(
//                         children: [
//                           Container(
//                               height: 2.2.h,
//                               width: 2.2.h,
//                               decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   border: Border.all(
//                                       color: whiteColor, width: 1.5)),
//                               child: Container(
//                                 height: 2.h,
//                                 width: 2.h,
//                                 decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: buildYourEventController
//                                                 .radioOption.value ==
//                                             1
//                                         ? pinkColor
//                                         : Colors.transparent),
//                               )),
//                           CustomText(
//                             text: "  1 Hour Walkaway",
//                             textSize: 12,
//                             fontWeight: FontWeight.w300,
//                             textColor:
//                                 buildYourEventController.radioOption.value == 1
//                                     ? pinkColor
//                                     : whiteColor,
//                           )
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               CustomDropdownButton(
//                 items: const [
//                   "Blacks (Shorts OK)",
//                   "Tech Blacks",
//                   "Dress Blacks",
//                   "Show Blacks"
//                 ],
//                 onChanged: (value) {
//                   buildYourEventController.attire.value = value ?? "";
//                 },
//                 heading: "Attire",
//                 selectedValue: buildYourEventController.attire.value,
//                 suggestion: 'Select Attire',
//               ),
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               CustomTextField(
//                 controller: additionalCommentController,
//                 heading: "Additional Comment",
//                 hintText: "Type here...",
//                 textInputAction: TextInputAction.next,
//                 maxLength: 100,
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               SizedBox(
//                 height: 5.h,
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Stack(
//                         children: [
//                           const Image(
//                             image: AssetImage("assets/images/bg_build_btn.png"),
//                             width: double.infinity,
//                             height: double.infinity,
//                             fit: BoxFit.fill,
//                           ),
//                           Positioned.fill(
//                             child: Center(
//                               child: InkWell(
//                                 onTap: () {
//                                   hitAddPositionApi(_fieldsList);
//                                 },
//                                 child: const CustomText(
//                                   text: "Add Position",
//                                   textColor: whiteColor,
//                                   textSize: 12,
//                                   fontWeight: FontWeight.w400,
//                                   textAlign: TextAlign.center,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(
//                       width: 3.w,
//                     ),
//                     Expanded(
//                       child: CustomStrokeBtn(
//                         onTap: () {
//                           buildYourEventController.sessionIndex.value = 3;
//                         },
//                         title: 'View All Positions',
//                         textSize: 10,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               // Center(
//               //   child: SizedBox(
//               //     width: 50.w,
//               //     height: 5.h,
//               //     child: CustomButton(
//               //       onTap: () async {
//               //         await buildYourEventController
//               //             .hitGetSessionsApi();
//               //         buildYourEventController
//               //             .sessionIndex.value = 1;
//               //       },
//               //       color: pinkColor,
//               //       title: 'Continue',
//               //     ),
//               //   ),
//               // )
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 3.h,
//         ),
//       ],
//     );
//   }

//   void _addNewField({Map<String, dynamic>? fieldData}) {
//     setState(() {
//       _fieldsList.add({
//         'startDateController': TextEditingController(
//             text: fieldData?['startDateController']?.text ?? ""),
//         'quantityController': TextEditingController(
//             text: fieldData?['quantityController']?.text ?? ""),
//         'timeInController': TextEditingController(
//             text: fieldData?['timeInController']?.text ?? ""),
//         'timeEndController': TextEditingController(
//             text: fieldData?['timeEndController']?.text ?? ""),
//         'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
//       });
//     });
//   }

//   void _deleteField(int index) {
//     setState(() {
//       _fieldsList.removeAt(index);
//       if (_fieldsList.isEmpty) {
//         _addNewField(); // Add a default field if the list is empty
//       }
//     });
//   }

//   void _removePositionField(int index) {
//     setState(() {
//       _positionsList.removeAt(index);
//       // if (_fieldsList.isEmpty) {
//       //   _addNewField(); // Add a default field if the list is empty
//       // }
//     });
//   }

//   void _clearFields() {
//     setState(() {
//       for (var field in _fieldsList) {
//         field['startDateController']?.clear();
//         field['quantityController']?.clear();
//         field['timeInController']?.clear();
//         field['timeEndController']?.clear();
//       }
//       _fieldsList.clear(); // Optionally clear the entire list if needed
//       _addNewField(); // Add a default field
//     });
//   }

//   Widget _buildField(int index) {
//     final field = _fieldsList[index];
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: InkWell(
//                 onTap: () {
//                   // Handle Date Picker
//                   _selectDatePosition(context, true, index, false);
//                 },
//                 child: CustomTextField(
//                   heading: "Start Date",
//                   controller: field['startDateController'],
//                   hintText: "Type here...",
//                   suffixIcon: 'assets/images/ic_calender.png',
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                   enabled: false,
//                 ),
//               ),
//             ),
//             SizedBox(width: 3.w),
//             Expanded(
//               child: CustomTextField(
//                 controller: field['quantityController'],
//                 heading: "Quantity",
//                 textInputType: TextInputType.number,
//                 hintText: "0",
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 0.8.h),
//         Row(
//           children: [
//             Expanded(
//               child: InkWell(
//                 onTap: () {
//                   // Handle Time Picker
//                   _selectTime(context, true, index, false);
//                 },
//                 child: CustomTextField(
//                   controller: field['timeInController'],
//                   enabled: false,
//                   heading: "Time In",
//                   hintText: "Select Time",
//                   suffixIcon: "assets/images/ic_white_clock.png",
//                 ),
//               ),
//             ),
//             SizedBox(width: 3.w),
//             Expanded(
//               child: InkWell(
//                 onTap: () {
//                   // Handle Time Picker
//                   _selectTime(context, false, index, false);
//                 },
//                 child: CustomTextField(
//                   controller: field['timeEndController'],
//                   heading: "Time End",
//                   enabled: false,
//                   hintText: "Select Time",
//                   suffixIcon: "assets/images/ic_white_clock.png",
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 0.8.h),
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const CustomText(
//                     text: "OverNight", textSize: 12, textColor: whiteColor),
//                 Transform.scale(
//                   scale: 1.2,
//                   child: Obx(
//                     () => Checkbox(
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(5)),
//                       visualDensity: VisualDensity.compact,
//                       side: const BorderSide(color: pinkColor),
//                       activeColor: pinkColor,
//                       checkColor: whiteColor,
//                       value: field["isOvernight"].value,
//                       onChanged: (value) {
//                         field['isOvernight'].value = value!;
//                       },
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             Row(
//               children: [
//                 //Copy Button
//                 InkWell(
//                   onTap: () {
//                     // _showDeleteSessionDialog(model, index);
//                     // _addNewField();
//                     _addNewField(fieldData: _fieldsList[index]);
//                   },
//                   child: Image(
//                     image: const AssetImage("assets/images/ic_square.png"),
//                     height: 5.2.h,
//                   ),
//                 ),
//                 SizedBox(
//                   width: 3.w,
//                 ),
//                 InkWell(
//                   onTap: () {
//                     // _showDeleteSessionDialog(model, index);
//                     _deleteField(index);
//                   },
//                   child: Image(
//                     image:
//                         const AssetImage("assets/images/ic_delete_admin.png"),
//                     height: 5.2.h,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildFieldManagePositions(int index) {
//     final field = _positionsList[index];
//     startDateControllers[index].text = field['date'];
//     quantityControllers[index].text = field['quantity'];
//     timeInControllers[index].text = field['timeIn'];
//     timeEndControllers[index].text = field['timeOut'];

//     return Column(
//       children: [
//         SizedBox(
//           height: 1.h,
//         ),
//         Row(
//           children: [
//             const CustomText(
//               text: "Position: ",
//               textColor: whiteColor,
//               textSize: 14,
//             ),
//             CustomText(
//               text: field["position"],
//               textColor: whiteColor,
//               textSize: 14,
//             ),
//           ],
//         ),
//         // Controllers for date, time, and quantity
//         Row(
//           children: [
//             Expanded(
//               child: InkWell(
//                 onTap: () => _selectDatePosition(context, true, index, true),
//                 child: CustomTextField(
//                   heading: "Start Date",
//                   controller: startDateControllers[index],
//                   hintText: "Type here...",
//                   suffixIcon: 'assets/images/ic_calender.png',
//                   textInputType: TextInputType.text,
//                   textInputAction: TextInputAction.next,
//                   enabled: false,
//                 ),
//               ),
//             ),
//             SizedBox(width: 3.w),
//             Expanded(
//               child: CustomTextField(
//                 controller: quantityControllers[index],
//                 heading: "Quantity",
//                 textInputType: TextInputType.number,
//                 hintText: "0",
//                 onChanged: (value) {
//                   return field['quantity'] = value!;
//                 },
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 0.8.h),
//         Row(
//           children: [
//             Expanded(
//               child: InkWell(
//                 onTap: () => _selectTime(context, true, index, true),
//                 child: CustomTextField(
//                   controller: timeInControllers[index],
//                   enabled: false,
//                   heading: "Time In",
//                   hintText: "Select Time",
//                   suffixIcon: "assets/images/ic_white_clock.png",
//                 ),
//               ),
//             ),
//             SizedBox(width: 3.w),
//             Expanded(
//               child: InkWell(
//                 onTap: () => _selectTime(context, false, index, true),
//                 child: CustomTextField(
//                   controller: timeEndControllers[index],
//                   heading: "Time End",
//                   enabled: false,
//                   hintText: "Select Time",
//                   suffixIcon: "assets/images/ic_white_clock.png",
//                 ),
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 0.8.h),
//         // Radio Button Options for Meal Provided and Walkaway
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const CustomText(
//               text: "Select An Option",
//               textSize: 12,
//               fontWeight: FontWeight.w300,
//               textColor: whiteColor,
//             ),
//             SizedBox(height: 1.h),
//             Row(
//               children: [
//                 Expanded(
//                   child: Obx(() => InkWell(
//                         onTap: () => field['mealOption'].value = 0,
//                         child: Column(
//                           children: [
//                             Container(
//                               height: 2.2.h,
//                               width: 2.2.h,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 border:
//                                     Border.all(color: whiteColor, width: 1.5),
//                               ),
//                               child: Container(
//                                 height: 2.h,
//                                 width: 2.h,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: field['mealOption'].value == 0
//                                       ? pinkColor
//                                       : Colors.transparent,
//                                 ),
//                               ),
//                             ),
//                             CustomText(
//                               text: "Meal Provided",
//                               textSize: 12,
//                               fontWeight: FontWeight.w300,
//                               textColor: field['mealOption'].value == 0
//                                   ? pinkColor
//                                   : whiteColor,
//                             ),
//                           ],
//                         ),
//                       )),
//                 ),
//                 Expanded(
//                   child: Obx(() => InkWell(
//                         onTap: () => field['mealOption'].value = 1,
//                         child: Column(
//                           children: [
//                             Container(
//                               height: 2.2.h,
//                               width: 2.2.h,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 border:
//                                     Border.all(color: whiteColor, width: 1.5),
//                               ),
//                               child: Container(
//                                 height: 2.h,
//                                 width: 2.h,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: field['mealOption'].value == 1
//                                       ? pinkColor
//                                       : Colors.transparent,
//                                 ),
//                               ),
//                             ),
//                             CustomText(
//                               text: "1 Hour Walkaway",
//                               textSize: 12,
//                               fontWeight: FontWeight.w300,
//                               textColor: field['mealOption'].value == 1
//                                   ? pinkColor
//                                   : whiteColor,
//                             ),
//                           ],
//                         ),
//                       )),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         SizedBox(height: 0.8.h),
//         // Checkbox for OverNight
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const CustomText(
//                   text: "OverNight",
//                   textSize: 12,
//                   textColor: whiteColor,
//                 ),
//                 Obx(() => Checkbox(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(5),
//                       ),
//                       visualDensity: VisualDensity.compact,
//                       side: const BorderSide(color: pinkColor),
//                       activeColor: pinkColor,
//                       checkColor: whiteColor,
//                       value: field['isOvernight'].value,
//                       onChanged: (value) {
//                         field['isOvernight'].value = value!;
//                       },
//                     )),
//               ],
//             ),
//             if (_positionsList.length > 1)
//               InkWell(
//                 onTap: () => _removePositionField(index),
//                 child: Image(
//                   image: const AssetImage("assets/images/ic_delete_admin.png"),
//                   height: 5.2.h,
//                 ),
//               ),
//           ],
//         ),
//       ],
//     );
//   }

//   DateTime selectedDatePosition = DateTime.now();

//   Future<void> _selectDatePosition(
//       BuildContext context, bool fromDate, int index, isFromManage) async {
//     DateTime now = DateTime.now();
//     // session start date
//     DateTime sessionstart = DateTime.parse(
//         buildYourEventController.sessionInfoModel.value.sessionStart ??
//             sessionInfo?.sessionStart ??
//             "");
//     // session end date
//     DateTime sessionend = DateTime.parse(
//         buildYourEventController.sessionInfoModel.value.sessionEnd ??
//             sessionInfo?.sessionEnd ??
//             "");
//     DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: initialDate,
//       firstDate: sessionstart,
//       lastDate: sessionend,
//     );

//     if (picked != null) {
//       setState(() {
//         selectedDatePosition = picked;
//         if (fromDate && isFromManage == true) {
//           startDateControllers[index].text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());
//           _positionsList[index]['date'] = startDateControllers[index].text;
//         } else if (fromDate && isFromManage == true) {
//           startDateControllers[index].text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());
//           _positionsList[index]['date'] = startDateControllers[index].text;
//         }

//         if (fromDate && isFromManage == false) {
//           positionStartDateController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());
//           _fieldsList[index]['startDateController'].text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());
//         } else if (fromDate && isFromManage == false) {
//           _fieldsList[index]['startDateController'].text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());

//           positionStartDateController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePosition.toIso8601String());
//         }
//       });
//     }
//   }

//   DateTime selectedDatePositionEdit = DateTime.now();

//   Future<void> _selectDatePositionEdit(
//       BuildContext context, bool fromDate) async {
//     DateTime now = DateTime.now();
// // session start date
//     DateTime sessionstart = DateTime.parse(
//         buildYourEventController.isAllSessionEnable.value == true
//             ? buildYourEventController.eventInfoModel.value.eventStart ??
//                 eventInfo?.eventStart ??
//                 ""
//             : buildYourEventController.sessionInfoModel.value.sessionStart ??
//                 sessionInfo?.sessionStart ??
//                 "");

//     // session end date
//     DateTime sessionend = DateTime.parse(
//         buildYourEventController.isAllSessionEnable.value == true
//             ? buildYourEventController.eventInfoModel.value.eventEnd ??
//                 eventInfo?.eventEnd ??
//                 ""
//             : buildYourEventController.sessionInfoModel.value.sessionEnd ??
//                 sessionInfo?.sessionEnd ??
//                 "");

//     DateTime initialDate = now.isBefore(sessionstart) ? sessionstart : now;

//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: initialDate,
//       firstDate: sessionstart,
//       lastDate: sessionend,
//     );

//     if (picked != null && picked != selectedDatePositionEdit) {
//       setState(() {
//         selectedDatePositionEdit = picked;
//         if (fromDate) {
//           positionStartDateEditController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePositionEdit.toIso8601String());
//         } else {
//           positionStartDateEditController.text =
//               CustomWidgets.formattedStringDateYy(
//                   selectedDatePositionEdit.toIso8601String());
//         }
//       });
//     }
//   }

//   TimeOfDay selectedTime = TimeOfDay.now();
//   Future<void> _selectTime(
//       BuildContext context, bool isFromIn, int index, bool isFromManage) async {
//     // final TimeOfDay? pickedTime = await showIntervalTimePicker(
//     //   context: context,
//     //   initialTime: selectedTime,
//     //   interval: 30,
//     //   visibleStep: VisibleStep.thirtieths,
//     //   builder: (BuildContext? context, Widget? child) {
//     //     return MediaQuery(
//     //       data: MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
//     //       child: child!,
//     //     );
//     //   },
//     // );
//     final TimeOfDay? pickedTime =
//         await timePickerDialog(initialTime: selectedTime);

//     if (pickedTime != null) {
//       setState(() {
//         selectedTime = pickedTime;
//         if (isFromIn == true && isFromManage == true) {
//           timeInControllers[index].text = _formatTimeOfDay(selectedTime);
//           _positionsList[index]['timeIn'] = timeInControllers[index].text;
//         } else if (isFromIn == false && isFromManage == true) {
//           timeEndControllers[index].text = _formatTimeOfDay(selectedTime);
//           _positionsList[index]['timeOut'] = timeInControllers[index].text;
//         }

//         if (isFromIn == true && isFromManage == false) {
//           _fieldsList[index]["timeInController"].text =
//               _formatTimeOfDay(selectedTime);
//           timeInController.text = _formatTimeOfDay(selectedTime);
//         } else if (isFromIn == false && isFromManage == false) {
//           _fieldsList[index]["timeEndController"].text =
//               _formatTimeOfDay(selectedTime);
//           timeEndController.text = _formatTimeOfDay(selectedTime);
//         }
//       });
//     }
//   }

//   TimeOfDay selectedTimeEdit = TimeOfDay.now();

//   Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
//     // final TimeOfDay? pickedTime = await showIntervalTimePicker(
//     //     interval: 30,
//     //     context: context,
//     //     initialTime: selectedTimeEdit,
//     //     visibleStep: VisibleStep.thirtieths,
//     //     builder: (BuildContext? context, Widget? child) {
//     //       return MediaQuery(
//     //         data:
//     //             MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
//     //         child: child!,
//     //       );
//     //     });
//     final TimeOfDay? pickedTime =
//         await timePickerDialog(initialTime: selectedTimeEdit);

//     if (pickedTime != null) {
//       setState(() {
//         selectedTimeEdit = pickedTime;

//         if (isFromIn) {
//           timeInEditController.text = _formatTimeOfDay(selectedTimeEdit);
//         } else {
//           timeEndEditController.text = _formatTimeOfDay(selectedTimeEdit);
//         }
//       });
//     }
//   }

//   String _formatTimeOfDay(TimeOfDay time) {
//     final now = DateTime.now();
//     final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
//     final format = MaterialLocalizations.of(context).formatTimeOfDay;
//     return format(time);
//   }

//   hitAddPositionApi(dynamic fileds) async {
//     // if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select position");
//     //   return;
//     // }
//     // if (positionStartDateController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select start date");
//     //   return;
//     // }
//     // if (timeInController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select time in");
//     //   return;
//     // }
//     // if (timeEndController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select time end");
//     //   return;
//     // }
//     // if (quantityController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please enter quantity");
//     //   return;
//     // }
//     // if (additionalCommentController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
//     //   return;
//     // }
//     String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
//         .parse(positionStartDateController.text.trim()));
//     String timeIn = CustomWidgets.convertToUtc(
//         timeInController.text.trim(),
//         DateTime.parse(startDate),
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     String timeOut = CustomWidgets.convertToUtc(
//         timeEndController.text.trim(),
//         DateTime.parse(startDate),
//         buildYourEventController.eventInfoModel.value.eventTimezone ??
//             eventInfo?.eventTimezone ??
//             "");
//     // String timeIn = CustomWidgets.combineDateAndTime(
//     //     startDate, timeInController.text.toString());
//     // String timeOut = CustomWidgets.combineDateAndTime(
//     //     startDate, timeEndController.text.toString());
//     List positions = [];
//     for (var position in buildYourEventController.selectedPositions) {
//       for (var item in fileds) {
//         if ((position.sId ?? "").isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please select position");
//           return;
//         }
//         if (item["startDateController"].text.trim().isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please select start date");
//           return;
//         }
//         if (item['timeInController'].text.trim().isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please select time in");
//           return;
//         }
//         if (item['timeEndController'].text.trim().isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please select time end");
//           return;
//         }
//         if (item["quantityController"].text.trim().isEmpty) {
//           CustomWidgets.errorSnackBar(content: "Please enter quantity");
//           return;
//         }

//         positions.add(({
//           "positionId": position.sId ?? "",
//           "positionName": position.positionName ?? "",
//           "isBackupPosition": position.isBackupPosition,
//           "startDate": DateFormat('yyyy-MM-dd').format(
//               DateFormat('MM/dd/yyyy').parse(item['startDateController'].text)),
//           "timeIn": CustomWidgets.convertToUtc(
//               item['timeInController'].text,
//               DateTime.parse(startDate),
//               buildYourEventController.eventInfoModel.value.eventTimezone ??
//                   eventInfo?.eventTimezone ??
//                   ""),
//           "timeOut": CustomWidgets.convertToUtc(
//               item['timeEndController'].text,
//               DateTime.parse(startDate),
//               buildYourEventController.eventInfoModel.value.eventTimezone ??
//                   eventInfo?.eventTimezone ??
//                   ""),
//           "quantity": int.parse(item["quantityController"].text),
//           "complexity": buildYourEventController.complexity.value.toLowerCase(),
//           "selectOption": buildYourEventController.radioOption.value == -1
//               ? "NA"
//               : buildYourEventController.radioOption.value == 0
//                   ? "meal provided"
//                   : "1 hour walk away",
//           "additionalComments": additionalCommentController.text.trim(),
//           "attire": buildYourEventController.attire.value
//         }));
//       }
//     }

//     var map = {
//       // "positionId": buildYourEventController.positionData.value.sId ?? "",
//       // "positionName":
//       //     buildYourEventController.positionData.value.positionName ?? "",
//       // "startDate": startDate,
//       // "timeIn": timeIn,
//       // "timeOut": timeOut,
//       // "quantity": int.parse(quantityController.text.trim()),
//       // "complexity": buildYourEventController.complexity.value.toLowerCase(),
//       // "selectOption": buildYourEventController.radioOption.value == 0
//       //     ? "meal provided"
//       //     : "1 hour walk away",
//       // "additionalComments": additionalCommentController.text.trim(),
//       // "attire": buildYourEventController.attire.value
//       "positions": positions
//     };

//     CustomWidgets.showLoader();

//     await DioClient()
//         .post(
//             "${ApiUrls.addMultiplePositions}/${buildYourEventController.sessionInfoModel.value.sId ?? sessionInfo?.sId}",
//             map)
//         .then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<PositionsInfoModel>.fromJson(
//           value.data,
//           (json) => PositionsInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           positionStartDateController.text = "";
//           timeInController.text = "";
//           timeEndController.text = "";
//           quantityController.text = "";
//           attireController.text = "";
//           additionalCommentController.text = "";
//           buildYourEventController.positionData.value =
//               Positions(positionName: "");

//           CustomWidgets.successSnackBar(content: "Position Added");
//           buildYourEventController.positionDataList.clear();
//           buildYourEventController.attire.value = "";
//           for (Position positionData
//               in (response.data?.session?.position ?? [])) {
//             buildYourEventController.positionDataList
//                 .addAll(positionData.positionData ?? []);
//             // Store data in GetStorage
//             Get.find<Storage>().storePositionInfo(positionData);
//           }

//           buildYourEventController.sessionIndex.value = 3;
//           buildYourEventController.hitGetSessionsApi(hideLoader: true);
//           _clearFields();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   hitAddPositionFromManagePositionApi(dynamic fileds) async {
//     // String timeIn = CustomWidgets.combineDateAndTime(
//     //     startDate, timeInController.text.toString());
//     // String timeOut = CustomWidgets.combineDateAndTime(
//     //     startDate, timeEndController.text.toString());
//     List positions = [];
//     for (var position in _positionsList) {
//       String startDate = DateFormat('yyyy-MM-dd')
//           .format(DateFormat('MM/dd/yyyy').parse(position['date']));
//       String timeIn = CustomWidgets.convertToUtc(
//           position['timeIn'],
//           DateTime.parse(startDate),
//           buildYourEventController.eventInfoModel.value.eventTimezone ??
//               eventInfo?.eventTimezone ??
//               "");
//       String timeOut = CustomWidgets.convertToUtc(
//           position['timeOut'],
//           DateTime.parse(startDate),
//           buildYourEventController.eventInfoModel.value.eventTimezone ??
//               eventInfo?.eventTimezone ??
//               "");
//       if ((position["sId"] ?? "").isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please select position");
//         return;
//       }
//       if (position["date"].isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please select start date");
//         return;
//       }
//       if (position['timeIn'].isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please select time in");
//         return;
//       }
//       if (position['timeOut'].isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please select time end");
//         return;
//       }
//       if (position["quantity"].isEmpty) {
//         CustomWidgets.errorSnackBar(content: "Please enter quantity");
//         return;
//       }

//       positions.add(({
//         "positionId": position["sId"] ?? "",
//         "positionName": position["position"] ?? "",
//         "isBackupPosition": position["isBackupPosition"],
//         "startDate": DateFormat('yyyy-MM-dd')
//             .format(DateFormat('MM/dd/yyyy').parse(position['date'])),
//         "timeIn": CustomWidgets.convertToUtc(
//             position['timeIn'],
//             DateTime.parse(startDate),
//             buildYourEventController.eventInfoModel.value.eventTimezone ??
//                 eventInfo?.eventTimezone ??
//                 ""),
//         "timeOut": CustomWidgets.convertToUtc(
//             position['timeOut'],
//             DateTime.parse(startDate),
//             buildYourEventController.eventInfoModel.value.eventTimezone ??
//                 eventInfo?.eventTimezone ??
//                 ""),
//         "quantity": int.parse(position["quantity"]),
//         "complexity": buildYourEventController.complexity.value.toLowerCase(),
//         "selectOption": position['mealOption'].value == -1
//             ? "NA"
//             : position['mealOption'].value == 0
//                 ? "meal provided"
//                 : "1 hour walk away",
//         "overNightShift": position['isOvernight'].value,
//         "additionalComments": additionalCommentController.text.trim(),
//         "attire": buildYourEventController.attire.value
//       }));
//     }

//     var map = {
//       "positions": positions,
//       // "positionId": buildYourEventController.positionData.value.sId ?? "",
//       // "positionName":
//       //     buildYourEventController.positionData.value.positionName ?? "",
//       // "startDate": startDate,
//       // "timeIn": timeIn,
//       // "timeOut": timeOut,
//       // "quantity": int.parse(quantityController.text.trim()),
//       // "complexity": buildYourEventController.complexity.value.toLowerCase(),
//       // "selectOption": buildYourEventController.radioOption.value == 0
//       //     ? "lunch provided"
//       //     : "1 hour walk away",
//       // "additionalComments": additionalCommentController.text.trim(),
//       // "attire": buildYourEventController.attire.value
//     };

//     CustomWidgets.showLoader();

//     await DioClient()
//         .post(
//             "${ApiUrls.addMultiplePositions}/${buildYourEventController.sessionInfoModel.value.sId ?? sessionInfo?.sId}",
//             map)
//         .then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<PositionsInfoModel>.fromJson(
//           value.data,
//           (json) => PositionsInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           Get.back();

//           positionStartDateController.text = "";
//           timeInController.text = "";
//           timeEndController.text = "";
//           quantityController.text = "";
//           attireController.text = "";
//           additionalCommentController.text = "";
//           buildYourEventController.positionData.value =
//               Positions(positionName: "");

//           CustomWidgets.successSnackBar(content: "Position Added");
//           buildYourEventController.positionDataList.clear();
//           buildYourEventController.attire.value = "";
//           for (Position positionData
//               in (response.data?.session?.position ?? [])) {
//             buildYourEventController.positionDataList
//                 .addAll(positionData.positionData ?? []);
//             // Store data in GetStorage
//             Get.find<Storage>().storePositionInfo(positionData);
//           }

//           buildYourEventController.sessionIndex.value = 3;
//           buildYourEventController.hitGetSessionsApi(hideLoader: true);
//           _clearFields();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   viewAllPositionsWidget() {
//     return Column(
//       children: [
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xffD175B6)),
//               borderRadius: BorderRadius.circular(5)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               Stack(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 50),
//                     child: Center(
//                       child: CustomText(
//                         text: buildYourEventController
//                                 .sessionInfoModel.value.sessionName ??
//                             "",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 14,
//                       ),
//                     ),
//                   ),
//                   InkWell(
//                     onTap: () {
//                       buildYourEventController.sessionIndex.value = 2;
//                     },
//                     child: Image(
//                       image: const AssetImage("assets/images/ic_back.png"),
//                       height: 4.h,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               // CustomText(
//               //   text: "Positions",
//               //   fontWeight: FontWeight.w400,
//               //   textAlign: TextAlign.center,
//               //   textColor: whiteColor,
//               //   textSize: 14,
//               // ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           setState(() {
//                             // buildYourEventController.isAllPositionEnable.value =
//                             //     !buildYourEventController
//                             //         .isAllPositionEnable.value;
//                             bool newValue = !buildYourEventController
//                                 .isAllPositionEnable.value;
//                             buildYourEventController.isAllPositionEnable.value =
//                                 newValue;

//                             // Update all positions
//                             if (newValue) {
//                               buildYourEventController
//                                   .positionsSelectionCreatEvent
//                                   .addAll(buildYourEventController
//                                       .positionDataList
//                                       .where((e) => !buildYourEventController
//                                           .positionsSelectionCreatEvent
//                                           .contains(e)));
//                             } else {
//                               buildYourEventController
//                                   .positionsSelectionCreatEvent
//                                   .clear();
//                             }
//                           });
//                         },
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             // sortedPositionsDetailsList
//                             //             .where((e) => buildYourEventController
//                             //                 .positionsSelection
//                             //                 .contains(e))
//                             //             .isNotEmpty
//                             (buildYourEventController.isAllPositionEnable.value)
//                                 ? Image(
//                                     image: const AssetImage(
//                                         "assets/images/ic_pink_check_box.png"),
//                                     height: 2.h,
//                                   )
//                                 : Container(
//                                     height: 2.h,
//                                     width: 2.h,
//                                     decoration: BoxDecoration(
//                                         border: Border.all(color: pinkColor),
//                                         borderRadius: BorderRadius.circular(4)),
//                                   ),
//                             SizedBox(
//                               width: 2.w,
//                             ),
//                           ],
//                         ),
//                       ),
//                       const CustomText(
//                         text: "Positions",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 14,
//                       ),
//                     ],
//                   ),
//                   if (buildYourEventController.isAllPositionEnable.value ||
//                       buildYourEventController.positionDataList
//                           .where((e) => buildYourEventController
//                               .positionsSelectionCreatEvent
//                               .contains(e))
//                           .isNotEmpty)
//                     InkWell(
//                       onTap: () {
//                         _showEditMultiplePositionDialog(
//                             buildYourEventController
//                                     .positionsSelectionCreatEvent
//                                 as List<PositionInfoDataModel>,
//                             sessionInfo ??
//                                 buildYourEventController
//                                     .sessionInfoModel.value);
//                       },
//                       child: Image(
//                         image:
//                             const AssetImage("assets/images/ic_edit_admin.png"),
//                         height: 3.h,
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(
//                 height: 0.5.h,
//               ),
//               ListView.builder(
//                   physics: const NeverScrollableScrollPhysics(),
//                   shrinkWrap: true,
//                   itemCount: buildYourEventController.positionDataList.length,
//                   itemBuilder: (context, index) {
//                     PositionInfoDataModel model =
//                         buildYourEventController.positionDataList[index];
//                     bool isSelected = buildYourEventController
//                         .positionsSelectionCreatEvent
//                         .contains(
//                             buildYourEventController.positionDataList[index]);
//                     return Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(10),
//                       margin: const EdgeInsets.only(bottom: 8),
//                       decoration: BoxDecoration(
//                           border: Border.all(color: whiteColor),
//                           borderRadius: BorderRadius.circular(5)),
//                       child: Column(
//                         children: [
//                           InkWell(
//                             onTap: () {
//                               bool isExpand = model.isExpand ?? false;
//                               isExpand = !isExpand;
//                               model.isExpand = isExpand;
//                               buildYourEventController.positionDataList
//                                   .refresh();
//                             },
//                             child: Row(
//                               children: [
//                                 Padding(
//                                   padding: const EdgeInsets.only(right: 5),
//                                   child: InkWell(
//                                     onTap: () {
//                                       setState(() {
//                                         if (isSelected) {
//                                           buildYourEventController
//                                               .positionsSelectionCreatEvent
//                                               .remove(buildYourEventController
//                                                   .positionDataList[index]);
//                                         } else {
//                                           buildYourEventController
//                                               .positionsSelectionCreatEvent
//                                               .add(buildYourEventController
//                                                   .positionDataList[index]);
//                                         }
//                                         // Update "All Positions" state
//                                         buildYourEventController
//                                             .isAllPositionEnable(
//                                                 buildYourEventController
//                                                         .selectedPositions
//                                                         .length ==
//                                                     buildYourEventController
//                                                         .positionDataList
//                                                         .length);
//                                       });
//                                     },
//                                     child: Row(
//                                       children: [
//                                         buildYourEventController
//                                                 .positionsSelectionCreatEvent
//                                                 .contains(
//                                                     buildYourEventController
//                                                             .positionDataList[
//                                                         index])
//                                             ? Image(
//                                                 image: const AssetImage(
//                                                     "assets/images/ic_pink_check_box.png"),
//                                                 height: 2.h,
//                                               )
//                                             : Container(
//                                                 height: 2.h,
//                                                 width: 2.h,
//                                                 decoration: BoxDecoration(
//                                                     border: Border.all(
//                                                         color: pinkColor),
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                             4)),
//                                               ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 Expanded(
//                                     child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     CustomText(
//                                       text: model.positionName ??
//                                           positionInfo?.positionData?.first
//                                               .positionName ??
//                                           "",
//                                       textColor: whiteColor,
//                                       textSize: 10,
//                                     ),
//                                     CustomText(
//                                       text:
//                                           "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
//                                       textColor: whiteColor,
//                                       textSize: 8,
//                                     )
//                                   ],
//                                 )),
//                                 Expanded(
//                                     child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.end,
//                                   children: [
//                                     Column(
//                                       children: [
//                                         Row(
//                                           children: [
//                                             CustomText(
//                                               text: "Info: ",
//                                               textColor:
//                                                   whiteColor.withAlpha(90),
//                                               textSize: 8,
//                                             ),
//                                             CustomText(
//                                               text: model.selectOption ?? "",
//                                               textColor: whiteColor,
//                                               textSize: 8,
//                                             )
//                                           ],
//                                         ),
//                                         Row(
//                                           children: [
//                                             CustomText(
//                                               text: "Quantity: ",
//                                               textColor:
//                                                   whiteColor.withAlpha(90),
//                                               textSize: 8,
//                                             ),
//                                             CustomText(
//                                               text:
//                                                   "${model.quantity ?? 0} Seats",
//                                               textColor: whiteColor,
//                                               textSize: 8,
//                                             )
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                     SizedBox(
//                                       width: 2.w,
//                                     ),
//                                     Transform.rotate(
//                                       angle: (model.isExpand ?? false)
//                                           ? -80 * math.pi / 80
//                                           : 0,
//                                       child: Image(
//                                         image: const AssetImage(
//                                             'assets/images/ic_arrow_down.png'),
//                                         height: 3.h,
//                                       ),
//                                     )
//                                   ],
//                                 )),
//                               ],
//                             ),
//                           ),
//                           Visibility(
//                               visible: model.isExpand ?? false,
//                               child: Column(
//                                 children: [
//                                   Divider(
//                                     color: pinkColor,
//                                     height: 2.h,
//                                   ),
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                         child: Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Date Start: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: CustomWidgets
//                                                   .formattedStringDateYy(
//                                                       model.startDate ?? ""),
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.end,
//                                           children: [
//                                             InkWell(
//                                               onTap: () {
//                                                 for (Positions position
//                                                     in onboardingController
//                                                         .positionsList) {
//                                                   if (position.sId ==
//                                                       model.positionId) {
//                                                     buildYourEventController
//                                                         .positionData
//                                                         .value = position;
//                                                   }
//                                                 }
//                                                 _showUpdatePositionDialog(
//                                                     model, index);
//                                               },
//                                               child: Image(
//                                                 image: const AssetImage(
//                                                     "assets/images/ic_edit_admin.png"),
//                                                 height: 3.h,
//                                               ),
//                                             ),
//                                             SizedBox(
//                                               width: 2.w,
//                                             ),
//                                             InkWell(
//                                               onTap: () {
//                                                 _showDeletePositionDialog(
//                                                     model, index);
//                                               },
//                                               child: Image(
//                                                 image: const AssetImage(
//                                                     "assets/images/ic_delete_admin.png"),
//                                                 height: 3.h,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Divider(
//                                     color: pinkColor,
//                                     height: 2.h,
//                                   ),
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                         child: Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Time In: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: CustomWidgets.utcToTimezone(
//                                                   (model.timeIn ?? ""),
//                                                   buildYourEventController
//                                                           .eventInfoModel
//                                                           .value
//                                                           .eventTimezone ??
//                                                       eventInfo
//                                                           ?.eventTimezone ??
//                                                       ""),
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Time Out: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: CustomWidgets.utcToTimezone(
//                                                   (model.timeOut ?? ""),
//                                                   buildYourEventController
//                                                           .eventInfoModel
//                                                           .value
//                                                           .eventTimezone ??
//                                                       eventInfo
//                                                           ?.eventTimezone ??
//                                                       ""),
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Divider(
//                                     color: pinkColor,
//                                     height: 2.h,
//                                   ),
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                         child: Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Complexity: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: model.complexity ?? "",
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Attire: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: model.attire ?? "",
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Divider(
//                                     color: pinkColor,
//                                     height: 2.h,
//                                   ),
//                                   Row(
//                                     children: [
//                                       const CustomText(
//                                         text: "Info: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text: model.selectOption ?? "",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                   Divider(
//                                     color: pinkColor,
//                                     height: 2.h,
//                                   ),
//                                   Row(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Comment: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       Expanded(
//                                         child: CustomText(
//                                           text: model.additionalComments ?? "",
//                                           textColor: whiteColor,
//                                           textSize: 10,
//                                           fontWeight: FontWeight.w400,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ))
//                         ],
//                       ),
//                     );
//                   }),
//               SizedBox(
//                 height: 2.h,
//               ),
//               Center(
//                 child: SizedBox(
//                   width: 25.h,
//                   child: CustomButton(
//                       onTap: () {
//                         buildYourEventController.sessionIndex.value = 2;
//                       },
//                       color: pinkColor,
//                       title: "Add Position"),
//                 ),
//               )
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 3.h,
//         ),
//       ],
//     );
//   }

//   page4() {
//     return Obx(() {
//       return buildYourEventController.sessionIndex.value == 4
//           ? SingleChildScrollView(
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(15),
//                 decoration: BoxDecoration(
//                     border: Border.all(color: const Color(0xffD175B6)),
//                     borderRadius: BorderRadius.circular(5)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Stack(
//                       children: [
//                         InkWell(
//                           onTap: () {
//                             buildYourEventController.sessionIndex.value = 3;
//                           },
//                           child: Image(
//                             image:
//                                 const AssetImage("assets/images/ic_back.png"),
//                             height: 4.h,
//                           ),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 50),
//                           child: Center(
//                             child: CustomText(
//                               text: buildYourEventController
//                                       .sessionInfoModel.value.sessionName ??
//                                   "",
//                               fontWeight: FontWeight.w300,
//                               textAlign: TextAlign.center,
//                               textColor: whiteColor,
//                               textSize: 14,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 2.h,
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             InkWell(
//                               onTap: () {
//                                 setState(() {
//                                   // buildYourEventController.isAllPositionEnable.value =
//                                   //     !buildYourEventController
//                                   //         .isAllPositionEnable.value;
//                                   bool newValue = !buildYourEventController
//                                       .isAllPositionEnable.value;
//                                   buildYourEventController
//                                       .isAllPositionEnable.value = newValue;

//                                   // Update all positions
//                                   if (newValue) {
//                                     buildYourEventController
//                                         .positionsSelectionCreatEvent
//                                         .addAll(buildYourEventController
//                                             .positionDataList
//                                             .where((e) =>
//                                                 !buildYourEventController
//                                                     .positionsSelectionCreatEvent
//                                                     .contains(e)));
//                                   } else {
//                                     buildYourEventController
//                                         .positionsSelectionCreatEvent
//                                         .clear();
//                                   }
//                                 });
//                               },
//                               child: Row(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   // sortedPositionsDetailsList
//                                   //             .where((e) => buildYourEventController
//                                   //                 .positionsSelection
//                                   //                 .contains(e))
//                                   //             .isNotEmpty
//                                   (buildYourEventController
//                                           .isAllPositionEnable.value)
//                                       ? Image(
//                                           image: const AssetImage(
//                                               "assets/images/ic_pink_check_box.png"),
//                                           height: 2.h,
//                                         )
//                                       : Container(
//                                           height: 2.h,
//                                           width: 2.h,
//                                           decoration: BoxDecoration(
//                                               border:
//                                                   Border.all(color: pinkColor),
//                                               borderRadius:
//                                                   BorderRadius.circular(4)),
//                                         ),
//                                   SizedBox(
//                                     width: 2.w,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const CustomText(
//                               text: "Positions",
//                               fontWeight: FontWeight.w400,
//                               textAlign: TextAlign.center,
//                               textColor: whiteColor,
//                               textSize: 14,
//                             ),
//                           ],
//                         ),
//                         if (buildYourEventController
//                                 .isAllPositionEnable.value ||
//                             buildYourEventController.positionDataList
//                                 .where((e) => buildYourEventController
//                                     .positionsSelectionCreatEvent
//                                     .contains(e))
//                                 .isNotEmpty)
//                           InkWell(
//                             onTap: () {
//                               _showEditMultiplePositionDialog(
//                                   buildYourEventController
//                                           .positionsSelectionCreatEvent
//                                       as List<PositionInfoDataModel>,
//                                   sessionInfo ??
//                                       buildYourEventController
//                                           .sessionInfoModel.value);
//                             },
//                             child: Image(
//                               image: const AssetImage(
//                                   "assets/images/ic_edit_admin.png"),
//                               height: 3.h,
//                             ),
//                           ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 2.h,
//                     ),
//                     ListView.builder(
//                         physics: const NeverScrollableScrollPhysics(),
//                         shrinkWrap: true,
//                         itemCount:
//                             buildYourEventController.positionDataList.length,
//                         itemBuilder: (context, index) {
//                           PositionInfoDataModel model =
//                               buildYourEventController.positionDataList[index];
//                           bool isSelected = buildYourEventController
//                               .positionsSelectionCreatEvent
//                               .contains(buildYourEventController
//                                   .positionDataList[index]);
//                           return Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.all(10),
//                             margin: const EdgeInsets.only(bottom: 8),
//                             decoration: BoxDecoration(
//                                 border: Border.all(color: whiteColor),
//                                 borderRadius: BorderRadius.circular(5)),
//                             child: Column(
//                               children: [
//                                 InkWell(
//                                   onTap: () {
//                                     bool isExpand = model.isExpand ?? false;
//                                     isExpand = !isExpand;
//                                     model.isExpand = isExpand;
//                                     buildYourEventController.positionDataList
//                                         .refresh();
//                                   },
//                                   child: Row(
//                                     children: [
//                                       Padding(
//                                         padding:
//                                             const EdgeInsets.only(right: 5),
//                                         child: InkWell(
//                                           onTap: () {
//                                             setState(() {
//                                               if (isSelected) {
//                                                 buildYourEventController
//                                                     .positionsSelectionCreatEvent
//                                                     .remove(
//                                                         buildYourEventController
//                                                                 .positionDataList[
//                                                             index]);
//                                               } else {
//                                                 buildYourEventController
//                                                     .positionsSelectionCreatEvent
//                                                     .add(buildYourEventController
//                                                             .positionDataList[
//                                                         index]);
//                                               }
//                                               // Update "All Positions" state
//                                               buildYourEventController
//                                                   .isAllPositionEnable(
//                                                       buildYourEventController
//                                                               .selectedPositions
//                                                               .length ==
//                                                           buildYourEventController
//                                                               .positionDataList
//                                                               .length);
//                                             });
//                                           },
//                                           child: Row(
//                                             children: [
//                                               buildYourEventController
//                                                       .positionsSelectionCreatEvent
//                                                       .contains(
//                                                           buildYourEventController
//                                                                   .positionDataList[
//                                                               index])
//                                                   ? Image(
//                                                       image: const AssetImage(
//                                                           "assets/images/ic_pink_check_box.png"),
//                                                       height: 2.h,
//                                                     )
//                                                   : Container(
//                                                       height: 2.h,
//                                                       width: 2.h,
//                                                       decoration: BoxDecoration(
//                                                           border: Border.all(
//                                                               color: pinkColor),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(4)),
//                                                     ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                       Expanded(
//                                           child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           CustomText(
//                                             text: model.positionName ?? "",
//                                             textColor: whiteColor,
//                                             textSize: 10,
//                                           ),
//                                           CustomText(
//                                             text:
//                                                 "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
//                                             textColor: whiteColor,
//                                             textSize: 8,
//                                           )
//                                         ],
//                                       )),
//                                       Expanded(
//                                           child: Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.end,
//                                         children: [
//                                           Column(
//                                             children: [
//                                               Row(
//                                                 children: [
//                                                   CustomText(
//                                                     text: "Info: ",
//                                                     textColor: whiteColor
//                                                         .withAlpha(90),
//                                                     textSize: 8,
//                                                   ),
//                                                   CustomText(
//                                                     text: model.selectOption ??
//                                                         "",
//                                                     textColor: whiteColor,
//                                                     textSize: 8,
//                                                   )
//                                                 ],
//                                               ),
//                                               Row(
//                                                 children: [
//                                                   CustomText(
//                                                     text: "Quantity: ",
//                                                     textColor: whiteColor
//                                                         .withAlpha(90),
//                                                     textSize: 8,
//                                                   ),
//                                                   CustomText(
//                                                     text:
//                                                         "${model.quantity ?? 0} Seats",
//                                                     textColor: whiteColor,
//                                                     textSize: 8,
//                                                   )
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(
//                                             width: 2.w,
//                                           ),
//                                           Transform.rotate(
//                                             angle: (model.isExpand ?? false)
//                                                 ? -80 * math.pi / 80
//                                                 : 0,
//                                             child: Image(
//                                               image: const AssetImage(
//                                                   'assets/images/ic_arrow_down.png'),
//                                               height: 3.h,
//                                             ),
//                                           )
//                                         ],
//                                       )),
//                                     ],
//                                   ),
//                                 ),
//                                 Visibility(
//                                     visible: model.isExpand ?? false,
//                                     child: Column(
//                                       children: [
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Date Start: ",
//                                                     textColor: pinkColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: CustomWidgets
//                                                         .formattedStringDateYy(
//                                                             model.startDate ??
//                                                                 ""),
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: Row(
//                                                 mainAxisAlignment:
//                                                     MainAxisAlignment.end,
//                                                 children: [
//                                                   InkWell(
//                                                     onTap: () {
//                                                       for (Positions position
//                                                           in onboardingController
//                                                               .positionsList) {
//                                                         if (position.sId ==
//                                                             model.positionId) {
//                                                           buildYourEventController
//                                                               .positionData
//                                                               .value = position;
//                                                         }
//                                                       }
//                                                       _showUpdatePositionDialog(
//                                                           model, index);
//                                                     },
//                                                     child: Image(
//                                                       image: const AssetImage(
//                                                           "assets/images/ic_edit_admin.png"),
//                                                       height: 3.h,
//                                                     ),
//                                                   ),
//                                                   SizedBox(
//                                                     width: 2.w,
//                                                   ),
//                                                   InkWell(
//                                                     onTap: () {
//                                                       _showDeletePositionDialog(
//                                                           model, index);
//                                                     },
//                                                     child: Image(
//                                                       image: const AssetImage(
//                                                           "assets/images/ic_delete_admin.png"),
//                                                       height: 3.h,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Time In: ",
//                                                     textColor: pinkColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: CustomWidgets.utcToTimezone(
//                                                         (model.timeIn ?? ""),
//                                                         buildYourEventController
//                                                                 .eventInfoModel
//                                                                 .value
//                                                                 .eventTimezone ??
//                                                             eventInfo
//                                                                 ?.eventTimezone ??
//                                                             ""),
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Time Out: ",
//                                                     textColor: pinkColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: CustomWidgets.utcToTimezone(
//                                                         (model.timeOut ?? ""),
//                                                         buildYourEventController
//                                                                 .eventInfoModel
//                                                                 .value
//                                                                 .eventTimezone ??
//                                                             eventInfo
//                                                                 ?.eventTimezone ??
//                                                             ""),
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Complexity: ",
//                                                     textColor: pinkColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text:
//                                                         model.complexity ?? "",
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: Row(
//                                                 children: [
//                                                   const CustomText(
//                                                     text: "Attire: ",
//                                                     textColor: pinkColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   CustomText(
//                                                     text: model.attire ?? "",
//                                                     textColor: whiteColor,
//                                                     textSize: 10,
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           children: [
//                                             const CustomText(
//                                               text: "Info: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             CustomText(
//                                               text: model.selectOption ?? "",
//                                               textColor: whiteColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                           ],
//                                         ),
//                                         Divider(
//                                           color: pinkColor,
//                                           height: 2.h,
//                                         ),
//                                         Row(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             const CustomText(
//                                               text: "Comment: ",
//                                               textColor: pinkColor,
//                                               textSize: 10,
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             Expanded(
//                                               child: CustomText(
//                                                 text:
//                                                     model.additionalComments ??
//                                                         "",
//                                                 textColor: whiteColor,
//                                                 textSize: 10,
//                                                 fontWeight: FontWeight.w400,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ))
//                               ],
//                             ),
//                           );
//                         }),
//                   ],
//                 ),
//               ),
//             )
//           : SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const CustomText(
//                     text: "Event Information",
//                     fontWeight: FontWeight.w400,
//                     textAlign: TextAlign.center,
//                     textColor: whiteColor,
//                     textSize: 13,
//                   ),
//                   SizedBox(
//                     height: 0.5.h,
//                   ),
//                   Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                           border: Border.all(color: const Color(0xffD175B6)),
//                           borderRadius: BorderRadius.circular(5)),
//                       child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const CustomText(
//                               text: "Event Name: ",
//                               textColor: pinkColor,
//                               textSize: 10,
//                               fontWeight: FontWeight.w400,
//                             ),
//                             CustomText(
//                               text: buildYourEventController
//                                       .eventInfoModel.value.eventName ??
//                                   eventInfo?.eventName ??
//                                   "",
//                               textColor: whiteColor,
//                               textSize: 10,
//                               fontWeight: FontWeight.w400,
//                             ),
//                             SizedBox(
//                               height: 0.5.h,
//                             ),
//                             const CustomText(
//                               text: "Venue Address: ",
//                               textColor: pinkColor,
//                               textSize: 10,
//                               fontWeight: FontWeight.w400,
//                             ),
//                             CustomText(
//                               text: buildYourEventController
//                                       .eventInfoModel.value.venueAddressLine1 ??
//                                   eventInfo?.venueAddressLine1 ??
//                                   "",
//                               textColor: whiteColor,
//                               textSize: 10,
//                               fontWeight: FontWeight.w400,
//                             ),
//                             SizedBox(
//                               height: 0.5.h,
//                             ),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Row(
//                                     children: [
//                                       const CustomText(
//                                         text: "Start Date: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text:
//                                             CustomWidgets.formattedStringDateYy(
//                                                 buildYourEventController
//                                                         .eventInfoModel
//                                                         .value
//                                                         .eventStart ??
//                                                     eventInfo?.eventStart ??
//                                                     ""),
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Row(
//                                     children: [
//                                       const CustomText(
//                                         text: "End Date: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text:
//                                             CustomWidgets.formattedStringDateYy(
//                                                 buildYourEventController
//                                                         .eventInfoModel
//                                                         .value
//                                                         .eventEnd ??
//                                                     eventInfo?.eventEnd ??
//                                                     ""),
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ])),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   const CustomText(
//                     text: "Contact Information",
//                     fontWeight: FontWeight.w400,
//                     textAlign: TextAlign.center,
//                     textColor: whiteColor,
//                     textSize: 13,
//                   ),
//                   SizedBox(
//                     height: 0.5.h,
//                   ),
//                   Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                           border: Border.all(color: const Color(0xffD175B6)),
//                           borderRadius: BorderRadius.circular(5)),
//                       child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Name: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text:
//                                             "${buildYourEventController.contactInfoModel.value.firstName ?? contactInfo?.firstName ?? ""} ${buildYourEventController.contactInfoModel.value.lastName ?? contactInfo?.lastName ?? ""}",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Email: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text: buildYourEventController
//                                                 .contactInfoModel.value.email ??
//                                             contactInfo?.email ??
//                                             "",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(
//                               height: 0.5.h,
//                             ),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Phone: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text: buildYourEventController
//                                                 .contactInfoModel
//                                                 .value
//                                                 .mobile ??
//                                             contactInfo?.mobile ??
//                                             "",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       const CustomText(
//                                         text: "Company Name: ",
//                                         textColor: pinkColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                       CustomText(
//                                         text: buildYourEventController
//                                                 .contactInfoModel
//                                                 .value
//                                                 .company ??
//                                             contactInfo?.company ??
//                                             "",
//                                         textColor: whiteColor,
//                                         textSize: 10,
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ])),
//                   SizedBox(
//                     height: 1.5.h,
//                   ),
//                   const Center(
//                     child: CustomText(
//                       text: "Session",
//                       fontWeight: FontWeight.w400,
//                       textAlign: TextAlign.center,
//                       textColor: whiteColor,
//                       textSize: 13,
//                     ),
//                   ),
//                   SizedBox(
//                     height: 1.5.h,
//                   ),
//                   ListView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: buildYourEventController.sessionsList.length,
//                       itemBuilder: (context, index) {
//                         SessionInfoModel model =
//                             buildYourEventController.sessionsList[index];
//                         int positionCount = 0;

//                         for (SessionPosition position in model.position ?? []) {
//                           positionCount += (position.positionData ??
//                                   sessionInfo?.position ??
//                                   [])
//                               .length;
//                         }

//                         return InkWell(
//                           onTap: () {
//                             buildYourEventController.sessionInfoModel.value =
//                                 model;
//                             buildYourEventController.positionDataList.clear();
//                             for (SessionPosition position
//                                 in model.position ?? []) {
//                               buildYourEventController.positionDataList
//                                   .addAll(position.positionData ?? []);
//                             }
//                             buildYourEventController.sessionIndex.value = 4;
//                           },
//                           child: Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.all(15),
//                             margin: const EdgeInsets.only(bottom: 10),
//                             decoration: BoxDecoration(
//                                 border: Border.all(color: pinkColor),
//                                 borderRadius: BorderRadius.circular(5)),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Flexible(
//                                       child: CustomText(
//                                         text: model.sessionName ??
//                                             sessionInfo?.sessionName ??
//                                             "",
//                                         textColor: whiteColor,
//                                         textSize: 13,
//                                       ),
//                                     ),
//                                     SizedBox(
//                                       width: 2.w,
//                                     ),
//                                     Padding(
//                                       padding: const EdgeInsets.only(top: 4.0),
//                                       child: Image(
//                                         image: const AssetImage(
//                                             "assets/images/ic_star.png"),
//                                         height: 2.h,
//                                       ),
//                                     ),
//                                     SizedBox(
//                                       width: 2.w,
//                                     ),
//                                     CustomText(
//                                       text: "$positionCount Positions",
//                                       textColor: pinkColor,
//                                       fontWeight: FontWeight.w300,
//                                       textSize: 12,
//                                     ),
//                                   ],
//                                 ),
//                                 SizedBox(
//                                   height: 0.5.h,
//                                 ),
//                                 CustomText(
//                                   text:
//                                       "Start from ${CustomWidgets.formattedStringDateYy((model.sessionStart ?? sessionInfo?.sessionStart) ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy((model.sessionEnd ?? sessionInfo?.sessionEnd) ?? '')}",
//                                   textColor: whiteColor,
//                                   fontWeight: FontWeight.w300,
//                                   textSize: 9,
//                                 ),
//                                 SizedBox(
//                                   height: 1.5.h,
//                                 ),
//                                 Row(
//                                   children: [
//                                     InkWell(
//                                       onTap: () {
//                                         _showEditSessionDialog(model);
//                                       },
//                                       child: Image(
//                                         image: const AssetImage(
//                                             "assets/images/ic_edit_admin.png"),
//                                         height: 3.5.h,
//                                       ),
//                                     ),
//                                     SizedBox(
//                                       width: 2.w,
//                                     ),
//                                     InkWell(
//                                       onTap: () {
//                                         _showDeleteSessionDialog(model, index);
//                                       },
//                                       child: Image(
//                                         image: const AssetImage(
//                                             "assets/images/ic_delete_admin.png"),
//                                         height: 3.5.h,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }),
//                   SizedBox(
//                     height: 1.h,
//                   ),
//                   // Center(
//                   //   child: Row(
//                   //     mainAxisAlignment: MainAxisAlignment.center,
//                   //     mainAxisSize: MainAxisSize.min,
//                   //     children: [
//                   //       Image(
//                   //         image: const AssetImage(
//                   //             "assets/images/ic_pink_check_box.png"),
//                   //         height: 2.5.h,
//                   //       ),
//                   //       SizedBox(
//                   //         width: 2.w,
//                   //       ),
//                   //       CustomText(
//                   //         text: "Lorem ipsum dolor sit amet",
//                   //         textColor: whiteColor,
//                   //         textSize: 12,
//                   //         fontWeight: FontWeight.w300,
//                   //       ),
//                   //     ],
//                   //   ),
//                   // ),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: CustomButton(
//                             onTap: () {
//                               /*isCreatingEvent
//                                   ? Get.back()
//                                   :*/
//                               pageController.jumpToPage(2);
//                             },
//                             color: whiteColor,
//                             title: 'Back',
//                             textColor: pinkColor,
//                           ),
//                         ),
//                         SizedBox(
//                           width: 4.w,
//                         ),
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               if (buildYourEventController
//                                       .sessionsList.isEmpty &&
//                                   _isSessionInfoFilled() == false) {
//                                 CustomWidgets.errorSnackBar(
//                                     content:
//                                         "Please create one session and one position.");
//                                 return;
//                               }
//                               if (buildYourEventController
//                                       .positionDataList.isEmpty &&
//                                   _isPositionInfoFilled() == false) {
//                                 CustomWidgets.errorSnackBar(
//                                     content:
//                                         "Please create one session and one position.");
//                                 return;
//                               }
//                               // check if all session has position
//                               if (_isAllSessionHasPosition() == false) {
//                                 CustomWidgets.errorSnackBar(
//                                     content:
//                                         "Please add position in all session.");
//                                 return;
//                               }
//                               hitSubmitEventApi();
//                             },
//                             child: SizedBox(
//                               height: 5.5.h,
//                               child: Container(
//                                 decoration: const BoxDecoration(
//                                   image: DecorationImage(
//                                     image: AssetImage(
//                                         "assets/images/ic_gredient_btn.png"),
//                                     fit: BoxFit.fill,
//                                   ),
//                                 ),
//                                 child: const Center(
//                                   child: CustomText(
//                                     text: "Submit",
//                                     textColor: whiteColor,
//                                     textSize: 12,
//                                     fontWeight: FontWeight.w400,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(
//                     height: 2.h,
//                   ),
//                 ],
//               ),
//             );
//     });
//   }

//   // Pop Up - Event has been created successfully - Ok Button
//   void _showEventCreatedDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: const Color(0xff2D2F41),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Image(
//               //   image: const AssetImage("assets/images/ic_success.png"),
//               //   height: 10.h,
//               // ),
//               // SizedBox(
//               //   height: 2.h,
//               // ),
//               const CustomText(
//                 text: "Event has been created successfully",
//                 textColor: whiteColor,
//                 textSize: 14,
//                 fontWeight: FontWeight.w400,
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(
//                 height: 2.h,
//               ),
//               CustomButton(
//                 onTap: () {
//                   Get.back();
//                   Get.back();
//                   Get.find<Storage>().clearCreateEventInfo();
//                   Get.offAllNamed(Routes.clientMainScreen);
//                 },
//                 color: pinkColor,
//                 title: "Ok",
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   hitSubmitEventApi() async {
//     CustomWidgets.showLoader();
//     await DioClient().patch(
//         "${ApiUrls.submitEventV3}?eventId=${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
//         {}).then((value) async {
//       Get.back();
//       if (value != null) {
//         var response = SingleResponse<EventInfoModel>.fromJson(
//           value.data,
//           (json) => EventInfoModel.fromJson(json),
//         );
//         if (response.success ?? false) {
//           UserModel userModel = Get.find<Storage>().restoreUserData();
//           await DioClient().put(
//               "${ApiUrls.addLog}/${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
//               {
//                 "actionById": userModel.id,
//                 "description": "${eventInfo?.eventName ?? ''} event is added",
//               });
//           Get.back();
//           _showEventCreatedDialog();
//           Get.find<Storage>().clearCreateEventInfo();
//         } else {
//           CustomWidgets.errorSnackBar(content: response.message.toString());
//         }
//       }
//     });
//   }

//   void _showPasswordDialog(SessionInfoModel model, int index) {
//     final passwordController = TextEditingController();
//     var isPasswordOn = false.obs;
//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: SingleChildScrollView(
//           child: Container(
//             width: double.infinity,
//             margin: const EdgeInsets.all(15),
//             decoration: BoxDecoration(
//               color: blackColor,
//               borderRadius: BorderRadius.circular(6),
//               border: Border.all(color: pinkColor, width: 1),
//             ),
//             padding: const EdgeInsets.all(15),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const CustomText(
//                   text: "Please enter the password to confirm",
//                   textColor: whiteColor,
//                   textAlign: TextAlign.center,
//                   textSize: 12,
//                 ),
//                 SizedBox(height: 2.5.h),
//                 Obx(() {
//                   return CustomTextField(
//                     controller: passwordController,
//                     heading: "Password",
//                     hintText: "Enter password here",
//                     password: !isPasswordOn.value,
//                     maxLines: 1,
//                     textInputAction: TextInputAction.done,
//                     surfixIconColor: whiteColor,
//                     onTapSurfix: () {
//                       isPasswordOn.value = !isPasswordOn.value;
//                     },
//                     suffixIcon: isPasswordOn.value
//                         ? "assets/images/ic_password_off.png"
//                         : "assets/images/ic_password_on.png",
//                     prefixIcon: "assets/images/ic_password.png",
//                   );
//                 }),
//                 SizedBox(height: 2.5.h),
//                 CustomButton(
//                   onTap: () async {
//                     Get.back();
//                     CustomWidgets.showLoader();
//                     await DioClient().patch(
//                       "${ApiUrls.deleteSession}/${model.sId ?? ""}",
//                       {"confirmationPassword": passwordController.text},
//                     ).then((value) async {
//                       // Get.back();
//                       CustomWidgets.hideLoader();

//                       if (value != null) {
//                         if (value.statusCode == 200) {
//                           buildYourEventController.sessionsList.removeAt(index);
//                           buildYourEventController.sessionsList.refresh();
//                           buildYourEventController.hitGetSessionsApi(
//                               hideLoader: true);
//                         }
//                       }
//                     });
//                   },
//                   color: pinkColor,
//                   title: "Submit",
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   final List<TextEditingController> startDateControllers = [];
//   final List<TextEditingController> timeInControllers = [];
//   final List<TextEditingController> timeEndControllers = [];
//   final List<TextEditingController> quantityControllers = [];

//   void _initializeControllers() {
//     for (var i = 0; i < _positionsList.length; i++) {
//       startDateControllers.add(TextEditingController());
//       timeInControllers.add(TextEditingController());
//       timeEndControllers.add(TextEditingController());
//       quantityControllers.add(TextEditingController());
//     }
//   }

//   void _showManagePositionsDialog(BuildContext context) {
//     _positionsList.clear();
//     startDateControllers.clear();
//     timeInControllers.clear();
//     timeEndControllers.clear();
//     quantityControllers.clear();

//     for (var pos in buildYourEventController.selectedPositions) {
//       for (var item in _fieldsList) {
//         _positionsList.add({
//           "position": pos.positionName,
//           "isBackupPosition": pos.isBackupPosition,
//           "sId": pos.sId,
//           "date": item['startDateController'].text,
//           'quantity': item['quantityController'].text,
//           'timeIn': item['timeInController'].text,
//           'timeOut': item['timeEndController'].text,
//           "mealOption": (-1).obs, // Separate Obs for each position
//           "isOvernight": false.obs, // Separate RxBool for each position
//         });
//       }
//     }

//     _initializeControllers();

//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         insetPadding: EdgeInsets.zero,
//         shape: RoundedRectangleBorder(
//           side: const BorderSide(color: pinkColor),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Container(
//           // width: double.infinity,
//           padding: const EdgeInsets.all(16.0),
//           decoration: BoxDecoration(
//             color: appColor,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Center(
//                 child: CustomText(
//                   text: "Manage Positions",
//                   textColor: whiteColor,
//                 ),
//               ),
//               Expanded(
//                 child: Obx(
//                   () => ListView.builder(
//                     shrinkWrap: true,
//                     itemCount: _positionsList.length,
//                     itemBuilder: (context, index) {
//                       return _buildFieldManagePositions(index);
//                     },
//                   ),
//                 ),
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                     child: CustomStrokeBtn(
//                         onTap: () {
//                           // buildYourEventController.sessionIndex.value = 2;
//                           startDateControllers.clear();
//                           timeInControllers.clear();
//                           timeEndControllers.clear();
//                           quantityControllers.clear();
//                           Get.back();
//                         },
//                         title: "Close"),
//                   ),
//                   SizedBox(
//                     width: 2.w,
//                   ),
//                   Expanded(
//                     child: CustomButton(
//                         onTap: () {
//                           // buildYourEventController.sessionIndex.value = 2;
//                           hitAddPositionFromManagePositionApi(_positionsList);
//                         },
//                         color: pinkColor,
//                         title: "Add Position"),
//                   ),
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showEditMultiplePositionDialog(
//       List<PositionInfoDataModel> model, SessionInfoModel data) {
//     // positionStartDateEditController.text =
//     //     CustomWidgets.formattedStringDateYy(data.sessionStart ?? "");
//     // timeInEditController.text =
//     //     CustomWidgets.formattedStringTime(model.timeIn ?? "");
//     // timeEndEditController.text =
//     //     CustomWidgets.formattedStringTime(model.timeOut ?? "");
//     // quantityEditController.text = (model.quantity ?? 0).toString();
//     // buildYourEventController.complexityEdit.value = model.complexity ?? "";

//     // log(model.selectOption ?? "");

//     // if ((model.selectOption ?? "").contains("meal") ||
//     //     (model.selectOption ?? "").contains("Meal")) {
//     //   buildYourEventController.radioOptionEdit.value = 0;
//     // } else {
//     //   buildYourEventController.radioOptionEdit.value = 1;
//     // }
//     // buildYourEventController.attireEdit.value = model.attire ?? "";
//     // additionalEditCommentController.text = model.additionalComments ?? "";
//     positionStartDateEditController.clear();
//     timeInEditController.clear();
//     timeEndEditController.clear();
//     buildYourEventController.complexityEdit.value = "None";
//     buildYourEventController.attireEdit.value = "";
//     buildYourEventController.radioOptionEdit.value = (-1);
//     buildYourEventController.isOverNightShift(false);
//     showDialog(
//       context: Get.context!,
//       builder: (_) => AlertDialog(
//         contentPadding: EdgeInsets.zero,
//         insetPadding: EdgeInsets.zero,
//         backgroundColor: Colors.black,
//         content: Obx(() {
//           String positionNames;
//           String positionName;
//           if (model.length > 2) {
//             positionNames =
//                 '${model.take(2).map((pos) => pos.positionName ?? "").join(', ')} and other ${model.length - 2}';
//           } else {
//             positionNames =
//                 model.map((pos) => pos.positionName ?? "").join(', ');
//           }
//           positionName = model.map((pos) => pos.positionName ?? "").join(', ');

//           return Container(
//             width: double.infinity,
//             height: 80.h,
//             margin: const EdgeInsets.all(15),
//             decoration: BoxDecoration(
//                 color: blackColor,
//                 borderRadius: BorderRadius.circular(6),
//                 border: Border.all(color: pinkColor, width: 1)),
//             padding: const EdgeInsets.all(15),
//             child: Center(
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     const Center(
//                       child: CustomText(
//                         text: "Edit Multiple Position",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 14,
//                       ),
//                     ),
//                     SizedBox(
//                       height: 1.5.h,
//                     ),
//                     // SizedBox(
//                     //   width: double.infinity,
//                     //   child: AbsorbPointer(
//                     //     absorbing: true,
//                     //     child: CustomSearchableDropdown(
//                     //       items: onboardingController.positionsList,
//                     //       selectedPositionModel:
//                     //           Positions(positionName: model.positionName ?? ""),
//                     //       onChanged: (value) {
//                     //         buildYourEventController.selectedPositions.value =
//                     //             value;
//                     //       },
//                     //       isDisableText: true,
//                     //     ),
//                     //   ),
//                     // ),

//                     Center(
//                       child: CustomText(
//                         text: "($positionNames)" ?? "",
//                         fontWeight: FontWeight.w400,
//                         textAlign: TextAlign.center,
//                         textColor: whiteColor,
//                         textSize: 12,
//                       ),
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     InkWell(
//                       onTap: () {
//                         _selectDatePositionEdit(
//                           context,
//                           true,
//                         );
//                       },
//                       child: CustomTextField(
//                         heading: "Start Date  ",
//                         controller: positionStartDateEditController,
//                         hintText: "Type here...",
//                         suffixIcon: 'assets/images/ic_calender.png',
//                         textInputType: TextInputType.text,
//                         textInputAction: TextInputAction.next,
//                         enabled: false,
//                       ),
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                             child: InkWell(
//                           onTap: () {
//                             _selectTimeEdit(context, true);
//                           },
//                           child: CustomTextField(
//                               controller: timeInEditController,
//                               enabled: false,
//                               heading: "Time In ",
//                               hintText: "Select Time",
//                               suffixIcon: "assets/images/ic_white_clock.png"),
//                         )),
//                         SizedBox(
//                           width: 3.w,
//                         ),
//                         Expanded(
//                             child: InkWell(
//                           onTap: () {
//                             _selectTimeEdit(context, false);
//                           },
//                           child: CustomTextField(
//                               controller: timeEndEditController,
//                               heading: "Time End ",
//                               enabled: false,
//                               hintText: "Select Time",
//                               suffixIcon: "assets/images/ic_white_clock.png"),
//                         )),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     Row(
//                       children: [
//                         // Expanded(
//                         //     child: CustomTextField(
//                         //   controller: quantityEditController,
//                         //   heading: "Quantity",
//                         //   textInputType: TextInputType.number,
//                         //   hintText: "0",
//                         //   enabled: false,
//                         //   isDisableText: true,
//                         // )),
//                         // SizedBox(
//                         //   width: 3.w,
//                         // ),
//                         Expanded(
//                             child: CustomDropdownButton(
//                           items: const ["None", "Low", "Medium", "High"],
//                           onChanged: (value) {
//                             buildYourEventController.complexityEdit.value =
//                                 value ?? "";
//                           },
//                           heading: "Complexity",
//                           selectedValue:
//                               buildYourEventController.complexityEdit.value,
//                         )),
//                       ],
//                     ),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const CustomText(
//                             text: "OverNight",
//                             textSize: 12,
//                             textColor: whiteColor),
//                         Transform.scale(
//                           scale: 1.2,
//                           child: Obx(
//                             () => Checkbox(
//                               shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(5)),
//                               visualDensity: VisualDensity.compact,
//                               side: const BorderSide(color: pinkColor),
//                               activeColor: pinkColor,
//                               checkColor: whiteColor,
//                               value: buildYourEventController
//                                   .isOverNightShift.value,
//                               onChanged: (value) {
//                                 buildYourEventController
//                                     .isOverNightShift.value = value!;
//                               },
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     const CustomText(
//                       text: "Select An Option",
//                       textSize: 12,
//                       fontWeight: FontWeight.w300,
//                       textColor: whiteColor,
//                     ),
//                     SizedBox(
//                       height: 1.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               buildYourEventController.radioOptionEdit.value =
//                                   0;
//                             },
//                             child: Row(
//                               children: [
//                                 Container(
//                                     height: 2.2.h,
//                                     width: 2.2.h,
//                                     decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5)),
//                                     child: Container(
//                                       height: 2.h,
//                                       width: 2.h,
//                                       decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOptionEdit.value ==
//                                                   0
//                                               ? pinkColor
//                                               : Colors.transparent),
//                                     )),
//                                 CustomText(
//                                   text: "  Meal Provided",
//                                   textSize: 12,
//                                   fontWeight: FontWeight.w300,
//                                   textColor: buildYourEventController
//                                               .radioOptionEdit.value ==
//                                           0
//                                       ? pinkColor
//                                       : whiteColor,
//                                 )
//                               ],
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           height: 1.h,
//                         ),
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               buildYourEventController.radioOptionEdit.value =
//                                   1;
//                             },
//                             child: Row(
//                               children: [
//                                 Container(
//                                     height: 2.2.h,
//                                     width: 2.2.h,
//                                     decoration: BoxDecoration(
//                                         shape: BoxShape.circle,
//                                         border: Border.all(
//                                             color: whiteColor, width: 1.5)),
//                                     child: Container(
//                                       height: 2.h,
//                                       width: 2.h,
//                                       decoration: BoxDecoration(
//                                           shape: BoxShape.circle,
//                                           color: buildYourEventController
//                                                       .radioOptionEdit.value ==
//                                                   1
//                                               ? pinkColor
//                                               : Colors.transparent),
//                                     )),
//                                 CustomText(
//                                   text: "  1 Hour Walkaway",
//                                   textSize: 12,
//                                   fontWeight: FontWeight.w300,
//                                   textColor: buildYourEventController
//                                               .radioOptionEdit.value ==
//                                           1
//                                       ? pinkColor
//                                       : whiteColor,
//                                 )
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     CustomDropdownButton(
//                       items: const [
//                         "Blacks (Shorts OK)",
//                         "Tech Blacks",
//                         "Dress Blacks",
//                         "Show Blacks"
//                       ],
//                       onChanged: (value) {
//                         buildYourEventController.attireEdit.value = value ?? "";
//                       },
//                       heading: "Attire",
//                       selectedValue: buildYourEventController.attireEdit.value,
//                       suggestion: 'Select Attire',
//                     ),
//                     SizedBox(
//                       height: 0.5.h,
//                     ),
//                     CustomTextField(
//                       controller: additionalEditCommentController,
//                       heading: "Additional Comment",
//                       hintText: "Type here...",
//                       textInputAction: TextInputAction.next,
//                       maxLength: 100,
//                     ),
//                     SizedBox(
//                       height: 1.5.h,
//                     ),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: CustomButton(
//                               onTap: () {
//                                 // Get.back();
//                                 // hitUpdatePositionApi(model, model.sId ?? "",
//                                 //     model.positionName ?? "", index, data.sId!);
//                                 for (var pos in model) {
//                                   if (timeEndEditController.text
//                                           .trim()
//                                           .isNotEmpty &&
//                                       timeInEditController.text
//                                           .trim()
//                                           .isNotEmpty) {
//                                   } else if (pos.timeIn!.contains("TBD") ||
//                                       pos.timeOut!.contains("TBD")) {
//                                     CustomWidgets.errorSnackBar(
//                                         content:
//                                             "Time in and time out are required with a TBD position!");
//                                     return;
//                                   }
//                                 }
//                                 hitUpdateMultiplePositionApi(
//                                     model, "", positionName, data.sId!);
//                               },
//                               color: pinkColor,
//                               title: "Save"),
//                         ),
//                         SizedBox(
//                           width: 2.w,
//                         ),
//                         Expanded(
//                           child: CustomStrokeBtn(
//                               onTap: () {
//                                 positionStartDateEditController.clear();
//                                 timeInEditController.clear();
//                                 timeEndEditController.clear();
//                                 buildYourEventController.complexityEdit.value =
//                                     "None";
//                                 buildYourEventController.radioOptionEdit.value =
//                                     (-1);

//                                 buildYourEventController.positionsSelection
//                                     .clear();
//                                 buildYourEventController
//                                     .isAllPositionEnable(false);
//                                 buildYourEventController
//                                     .isOverNightShift(false);
//                                 // buildYourEventController
//                                 //     .isAllSessionEnable(false);
//                                 buildYourEventController
//                                     .positionsSelectionCreatEvent
//                                     .clear();
//                                 Get.back();
//                               },
//                               title: "Cancel"),
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }

//   hitUpdateMultiplePositionApi(List<PositionInfoDataModel> model,
//       String positionId, String positionName, String sid) async {
//     /// On Update Time this should be not required.
//     /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
//       log("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
//       CustomWidgets.errorSnackBar(content: "Please select position");
//       return;
//     }*/
//     // if (positionStartDateEditController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select start date");
//     //   return;
//     // }
//     // if (timeInEditController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select time in");
//     //   return;
//     // }
//     // if (timeEndEditController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please select time end");
//     //   return;
//     // }
//     // if (quantityEditController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please enter quantity");
//     //   return;
//     // }
//     // if (additionalEditCommentController.text.trim().isEmpty) {
//     //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
//     //   return;
//     // }

//     String eventTimezone =
//         buildYourEventController.eventInfoModel.value.eventTimezone ?? "";

//     String? startDate;

//     if (positionStartDateEditController.text.isNotEmpty) {
//       startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
//           .parse(positionStartDateEditController.text.trim()));
//     }

//     String? timeIn;
//     String? timeOut;
//     if (timeInEditController.text.isNotEmpty) {
//       timeIn = CustomWidgets.convertToUtc(
//           timeInEditController.text.trim(),
//           DateTime.parse(startDate ?? DateTime.now().toString()),
//           eventTimezone);
//     }
//     if (timeEndEditController.text.isNotEmpty) {
//       timeOut = CustomWidgets.convertToUtc(
//           timeEndEditController.text.trim(),
//           DateTime.parse(startDate ?? DateTime.now().toString()),
//           eventTimezone);
//     }

//     // String timeIn = CustomWidgets.combineDateAndTime(
//     //     startDate, timeInEditController.text.toString());
//     // String timeOut = CustomWidgets.combineDateAndTime(
//     //     startDate, timeEndEditController.text.toString());

//     // var map = {
//     //   "id": model.sId ?? "",
//     //   "positionId": model.positionId ?? "",
//     //   "positionName": model.positionName ?? "",
//     //   "startDate": startDate,
//     //   "timeIn": timeIn,
//     //   "timeOut": timeOut,
//     //   "quantity": int.parse(quantityEditController.text.trim()),
//     //   "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
//     //   "selectOption": buildYourEventController.radioOptionEdit.value == 0
//     //       ? "meal provided"
//     //       : "1 hour walk away",
//     //   "additionalComments": additionalEditCommentController.text.trim(),
//     //   "attire": buildYourEventController.attireEdit.value
//     // };
//     // List<dynamic> fieldToUpdate = [];
//     // List<dynamic> ids = [];
//     List<dynamic> positionIds = [];
//     List positions = [];

//     for (var item in model) {
//       // ids.add({"id": item.sId, "sessionId": sid});
//       positionIds.add(item.positionId);
//     }

//     // fieldToUpdate.add({"fieldToUpdate": "startDate", "newValue": startDate});
//     // if (timeIn != null) {
//     //   fieldToUpdate.add({"fieldToUpdate": "timeIn", "newValue": timeIn});
//     // }
//     // if (timeOut != null) {
//     //   fieldToUpdate.add({"fieldToUpdate": "timeOut", "newValue": timeOut});
//     // }
//     // fieldToUpdate.add({
//     //   "fieldToUpdate": "complexity",
//     //   "newValue": buildYourEventController.complexityEdit.value.toLowerCase()
//     // });
//     // fieldToUpdate.add({
//     //   "fieldToUpdate": "selectOption",
//     //   "newValue": buildYourEventController.radioOptionEdit.value == 0
//     //       ? "meal provided"
//     //       : "1 hour walk away"
//     // });
//     for (var data in model) {
//       String? sessionId;

//       for (var session in buildYourEventController.sessionsList) {
//         for (var position in session.position ?? []) {
//           if (position.positionData?.any((p) => p.sId == data.sId) ?? false) {
//             sessionId = session.sId;
//             break;
//           }
//         }
//         if (sessionId != null) break;
//       }
//       positions.add(({
//         if (buildYourEventController.isAllSessionEnable.value == true)
//           "sessionId": sessionId,
//         "id": data.sId ?? "",
//         "positionName": data.positionName ?? "",
//         "startDate": startDate ?? data.startDate,
//         // "numberOfHours": submittedEventsController.isTBDEnable.value == true
//         //     ? numberOfHoursController.text.trim()
//         //     : null,
//         "timeIn": timeIn ?? data.timeIn,
//         "timeOut": timeOut ?? data.timeOut,
//         "complexity": buildYourEventController.complexity.isEmpty
//             ? data.complexity
//             : buildYourEventController.complexity.value.toLowerCase(),
//         "selectOption": buildYourEventController.radioOption.value == -1
//             ? data.selectOption
//             : buildYourEventController.radioOption.value == 0
//                 ? "meal provided"
//                 : "1 hour walk away",
//         "additionalComments": additionalCommentController.text.isEmpty
//             ? ""
//             : additionalCommentController.text.trim(),
//         "attire": buildYourEventController.attireEdit.value.isEmpty
//             ? data.attire
//             : buildYourEventController.attireEdit.value,
//         "overNightShift":
//             buildYourEventController.isOverNightShift.value == false
//                 ? data.overNightShift
//                 : buildYourEventController.isOverNightShift.value
//       }));
//       // log(data);
//     }
//     var map = {
//       // "fieldsToUpdate": fieldToUpdate,
//       // "ids": ids,
//       "positions": positions,
//     };

//     String url = buildYourEventController.isAllSessionEnable.value == true
//         ? "${ApiUrls.updateMulSessionMulPositions}/?eventId=${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId ?? buildYourEventController.eventId.value ?? ""}"
//         : "${ApiUrls.updateMultiplePositions}/?sessionId=${buildYourEventController.sessionInfoModel.value.sId ?? sid}";

//     CustomWidgets.showLoader();
//     await DioClient().put(url, map).then((value) async {
//       Get.back();
//       if (value != null) {
//         UserModel userModel = Get.find<Storage>().restoreUserData();

//         await DioClient().put(
//           "${ApiUrls.addEditLog}/${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId ?? buildYourEventController.eventId.value ?? ""}",
//           {
//             "actionById": userModel.id,
//             "description": "$positionName position(s)  are  edited.",
//             "extraValues": {"editingMultiplePositions": true},
//             "positionIds": positionIds,
//             "previousValues": {},
//             "updatedValues": {}
//           },
//         );

//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           buildYourEventController.hitGetSessionsApi();
//           Get.back();
//         });
//         Get.back();
//         buildYourEventController.positionsSelection.clear();
//         buildYourEventController.isAllPositionEnable(false);
//         buildYourEventController.isAllSessionEnable(false);
//         buildYourEventController.positionsSelectionCreatEvent.clear();
//         buildYourEventController.isOverNightShift(false);

//         await Future.delayed(const Duration(milliseconds: 400));
//         CustomWidgets.successSnackBar(content: "Position's updated");
//         positionStartDateEditController.clear();
//         timeInEditController.clear();
//         timeEndEditController.clear();
//         buildYourEventController.complexityEdit.value = "None";
//         buildYourEventController.radioOptionEdit.value = (-1);
//         updatePositionDataList(value.data["updatedPositions"]);
//       }
//     });
//   }

//   void updatePositionDataList(List<dynamic> apiResponse) {
//     for (var responseItem in apiResponse) {
//       // Extracting the ID and updated fields
//       String updatedId = responseItem['id'];
//       Map<String, dynamic> updatedFields = responseItem['updatedFields'];

//       // Find the index of the item in the existing list
//       int index = buildYourEventController.positionDataList
//           .indexWhere((item) => item.sId == updatedId);

//       if (index != -1) {
//         // Update the item fields in the list
//         var updatedModel = buildYourEventController.positionDataList[index];

//         updatedModel.positionName = updatedFields['positionName'];
//         updatedModel.startDate = updatedFields['startDate'];
//         updatedModel.timeIn = updatedFields['timeIn'];
//         updatedModel.timeOut = updatedFields['timeOut'];
//         updatedModel.quantity = updatedFields['quantity'];
//         updatedModel.complexity = updatedFields['complexity'];
//         updatedModel.selectOption = updatedFields['selectOption'];
//         // updatedModel.firstBreak = updatedFields['firstBreak'];
//         // updatedModel.secondBreak = updatedFields['secondBreak'];
//         // updatedModel.afterFirstBreakIn = updatedFields['afterFirstBreakIn'];
//         // updatedModel.afterSecondBreakIn = updatedFields['afterSecondBreakIn'];
//         // updatedModel.PPE_Requirements = updatedFields['PPE_Requirements'];
//         updatedModel.attire = updatedFields['attire'];
//         updatedModel.isDeleted = updatedFields['isDeleted'];
//         // updatedModel.isClientApproved = updatedFields['isClientApproved'];
//         // updatedModel.isClientReApproved = updatedFields['isClientReApproved'];
//         updatedModel.updatedAt = updatedFields['updatedAt'];

//         // Update the list at the specific index
//         buildYourEventController.positionDataList[index] = updatedModel;
//       }
//     }

//     // Refresh the list to update UI
//     buildYourEventController.positionDataList.refresh();
//   }
// }

// class StepBar extends StatelessWidget {
//   final buildYourEventController = Get.put(BuildYourEventController());

//   StepBar({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: <Widget>[
//           StepIcon(
//             icon: 'assets/images/ic_user.png',
//             isActive: buildYourEventController.pageIndex.value >= 0,
//           ),
//           const Expanded(child: StepConnector()),
//           StepIcon(
//             icon: 'assets/images/ic_calender.png',
//             isActive: buildYourEventController.pageIndex.value >= 1,
//           ),
//           const Expanded(child: StepConnector()),
//           StepIcon(
//             icon: "assets/images/ic_clock.png",
//             isActive: buildYourEventController.pageIndex.value >= 2,
//           ),
//           const Expanded(child: StepConnector()),
//           StepIcon(
//             icon: 'assets/images/ic_password_on.png',
//             isActive: buildYourEventController.pageIndex.value >= 3,
//           ),
//         ],
//       );
//     });
//   }
// }

// class StepIcon extends StatelessWidget {
//   final String icon;
//   final bool isActive;

//   const StepIcon({super.key, required this.icon, required this.isActive});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//         height: 4.5.h,
//         padding: const EdgeInsets.all(9.0),
//         decoration: BoxDecoration(
//           color: isActive ? pinkColor : Colors.transparent,
//           shape: BoxShape.circle,
//           border: Border.all(
//             color: pinkColor,
//             width: 2.0,
//           ),
//         ),
//         child: Image(
//           image: AssetImage(icon),
//           height: 2.h,
//           color: isActive ? Colors.white : pinkColor,
//         ));
//   }
// }

// class StepConnector extends StatelessWidget {
//   const StepConnector({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 2.0,
//       color: pinkColor,
//     );
//   }
// }
