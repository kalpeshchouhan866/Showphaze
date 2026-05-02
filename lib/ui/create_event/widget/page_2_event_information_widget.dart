import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../network/client/api_url.dart';

class Page2EventInformationWidget extends StatelessWidget {
  final TextEditingController eventNameController;
  final TextEditingController startDateController;
  final TextEditingController endDateController;
  final TextEditingController venueController;
  final TextEditingController poNumberController;
  final TextEditingController venueAddress1Controller;
  final BuildYourEventController buildYourEventController;
  final TextEditingController venueCityController;
  final TextEditingController venueStateController;
  final TextEditingController venueZipCodeController;
  final TextEditingController venueAddress2Controller;
  final Function hitAddEventApi;
  final PageController pageController;
  final Future<void> Function(BuildContext context, bool fromDate) selectDate;
  const Page2EventInformationWidget(
      {super.key,
      required this.eventNameController,
      required this.startDateController,
      required this.endDateController,
      required this.venueController,
      required this.poNumberController,
      required this.venueAddress1Controller,
      required this.buildYourEventController,
      required this.venueCityController,
      required this.venueStateController,
      required this.venueZipCodeController,
      required this.venueAddress2Controller,
      required this.hitAddEventApi,
      required this.pageController,
      required this.selectDate});

  @override
  Widget build(BuildContext context) {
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
                const Center(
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
                          selectDate(context, true);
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
                          selectDate(context, false);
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
                  googleAPIKey: ApiUrls.googleBaseUrl,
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
                    // log("placeDetails$prediction");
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
                      // venueStateController.text =
                      //     place.administrativeArea ?? "";
                      String? shortState =
                          await getStateShortName(prediction.placeId!);

                      venueStateController.text =
                          shortState ?? place.administrativeArea ?? "";
                      venueZipCodeController.text = place.postalCode ?? "";
                    }
                  },
                  itemClick: (Prediction prediction) async {
                    final fullAddress = prediction.description ?? "";
                    final parts = fullAddress.split(',');

                    // Set Address Line 1 to the first part of the address.
                    venueAddress1Controller.text =
                        parts.isNotEmpty ? parts[0].trim() : "";

                    // If there are additional parts, combine them for Address Line 2.
                    if (parts.length > 1) {
                      venueAddress2Controller.text =
                          parts.sublist(1).join(',').trim();
                    } else {
                      venueAddress2Controller.text = "";
                    }

                    // Optionally, update the selection of the text in Address Line 1.
                    venueAddress1Controller.selection =
                        TextSelection.fromPosition(
                      TextPosition(offset: venueAddress1Controller.text.length),
                    );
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
                        child: const Center(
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
}

// page2() {
//   return SingleChildScrollView(
//     child: Column(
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
//               Center(
//                 child: CustomText(
//                   text: "Event Information",
//                   fontWeight: FontWeight.w400,
//                   textAlign: TextAlign.center,
//                   textColor: whiteColor,
//                   textSize: 14,
//                 ),
//               ),
//               SizedBox(
//                 height: 1.5.h,
//               ),
//               CustomTextField(
//                 controller: eventNameController,
//                 heading: "Event Name",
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
//                         _selectDate(context, true);
//                       },
//                       child: CustomTextField(
//                         heading: "Event Start  ",
//                         controller: startDateController,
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
//                         _selectDate(context, false);
//                       },
//                       child: CustomTextField(
//                         heading: "Event End ",
//                         controller: endDateController,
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
//                 controller: venueController,
//                 heading: "Venue",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 maxLines: 1,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: poNumberController,
//                 heading: "PO Number",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 maxLength: 10,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               Text(
//                 "Venue Address Line 1",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w300,
//                   fontSize: 12.sp,
//                 ),
//               ),
//               SizedBox(height: .5.h),
//               GooglePlaceAutoCompleteTextField(
//                 boxDecoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(5),
//                   border: Border.all(color: whiteColor),
//                 ),
//                 isCrossBtnShown: false,
//                 textEditingController: venueAddress1Controller,
//                 googleAPIKey: ApiUrls.googleBaseUrl,
//                 inputDecoration: InputDecoration(
//                   border: InputBorder.none,
//                   hintText: "Type here...",
//                   hintStyle: TextStyle(
//                     color: Colors.grey,
//                     fontSize: isTab() ? 8.sp : 12.sp,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//                 containerHorizontalPadding: 15,
//                 textStyle: TextStyle(
//                   color: Colors.white,
//                   fontSize: isTab() ? 8.sp : 12.sp,
//                   fontWeight: FontWeight.w400,
//                 ),
//
//                 debounceTime: 800,
//                 // default 600 ms,
//                 isLatLngRequired: true,
//                 getPlaceDetailWithLatLng: (Prediction prediction) async {
//                   log("placeDetails$prediction");
//                   buildYourEventController.lat.value = prediction.lat ?? "";
//                   buildYourEventController.long.value = prediction.lng ?? "";
//                   List<Placemark> p = await placemarkFromCoordinates(
//                       double.parse(buildYourEventController.lat.value),
//                       double.parse(buildYourEventController.long.value));
//
//                   if (p.isNotEmpty) {
//                     Placemark place = p[0];
//                     venueCityController.text =
//                         place.locality ?? place.administrativeArea ?? "";
//                     if (place.country == 'Saudi Arabia') {
//                       venueCityController.text = 'Riyadh';
//                     }
//                     venueStateController.text =
//                         place.administrativeArea ?? "";
//                     venueZipCodeController.text = place.postalCode ?? "";
//                   }
//                 },
//                 itemClick: (Prediction prediction) async {
//                   venueAddress1Controller.text = prediction.description ?? "";
//                   venueAddress1Controller.selection =
//                       TextSelection.fromPosition(TextPosition(
//                           offset: (prediction.description ?? "").length));
//                 },
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: venueAddress2Controller,
//                 heading: "Venue Address Line 2",
//                 hintText: "Type here...",
//                 textInputType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//               CustomTextField(
//                 controller: venueCityController,
//                 heading: "Venue City",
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
//                     child: CustomTextField(
//                       heading: "Venue State ",
//                       controller: venueStateController,
//                       hintText: "Type here...",
//                       textInputType: TextInputType.text,
//                       textInputAction: TextInputAction.next,
//                     ),
//                   ),
//                   SizedBox(
//                     width: 1.5.h,
//                   ),
//                   Expanded(
//                     child: CustomTextField(
//                       heading: "Venue Zip Code",
//                       controller: venueZipCodeController,
//                       hintText: "Type here...",
//                       textInputType: TextInputType.text,
//                       textInputAction: TextInputAction.done,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(
//                 height: 1.h,
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 3.h,
//         ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Row(
//             children: [
//               Expanded(
//                 child: CustomButton(
//                   onTap: () {
//                     pageController.jumpToPage(0);
//                   },
//                   color: whiteColor,
//                   title: 'Back',
//                   textColor: pinkColor,
//                 ),
//               ),
//               SizedBox(
//                 width: 4.w,
//               ),
//               Expanded(
//                 child: InkWell(
//                   onTap: () {
//                     hitAddEventApi();
//                   },
//                   child: SizedBox(
//                     height: 5.5.h,
//                     child: Container(
//                       decoration: const BoxDecoration(
//                         image: DecorationImage(
//                           image:
//                           AssetImage("assets/images/ic_gredient_btn.png"),
//                           fit: BoxFit.fill,
//                         ),
//                       ),
//                       child: Center(
//                         child: CustomText(
//                           text: "Next",
//                           textColor: whiteColor,
//                           textSize: 12,
//                           fontWeight: FontWeight.w400,
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(
//           height: 2.h,
//         ),
//       ],
//     ),
//   );
// }
