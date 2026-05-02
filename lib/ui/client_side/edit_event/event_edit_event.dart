import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/manage_client_tab.dart';
import 'package:showphaze/ui/admin/widget/session_information_widget.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class EventDialogEvent extends StatefulWidget {
  final dynamic eventModel;
  final int index;
  final dynamic dialog;

  const EventDialogEvent(
      {super.key,
      required this.eventModel,
      required this.index,
      required this.dialog});

  @override
  State<EventDialogEvent> createState() => _EventDialogEventState();
}

class _EventDialogEventState extends State<EventDialogEvent>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final submittedEventsController = Get.put(SubmittedEventsController());

  late TextEditingController nameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController numberController;
  late TextEditingController companyController;
  late TextEditingController eventNameController;
  late TextEditingController startDateController;
  late TextEditingController endDateController;
  late TextEditingController venueController;
  // late TextEditingController poNumberController;
  late TextEditingController venueAddress1Controller;
  late TextEditingController venueAddress2Controller;
  late TextEditingController venueCityController;
  late TextEditingController venueStateController;
  late TextEditingController venueZipCodeController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    nameController = TextEditingController(
        text: widget.eventModel.contactInformation?.firstName ?? "");
    lastNameController = TextEditingController(
        text: widget.eventModel.contactInformation?.lastName ?? "");
    emailController = TextEditingController(
        text: widget.eventModel.contactInformation?.email ?? "");
    numberController = TextEditingController(
        text: widget.eventModel.contactInformation?.mobile ?? "");
    companyController = TextEditingController(
        text: widget.eventModel.contactInformation?.company ?? "");
    eventNameController =
        TextEditingController(text: widget.eventModel.eventName ?? "");
    startDateController = TextEditingController(
        text: CustomWidgets.formattedStringDateYy(
            widget.eventModel.eventStart ?? ""));
    endDateController = TextEditingController(
        text: CustomWidgets.formattedStringDateYy(
            widget.eventModel.eventEnd ?? ""));
    venueController =
        TextEditingController(text: widget.eventModel.venue ?? "");
    // poNumberController =
    //     TextEditingController(text: widget.eventModel.poNumber ?? "");
    venueAddress1Controller =
        TextEditingController(text: widget.eventModel.venueAddressLine1 ?? "");
    venueAddress2Controller =
        TextEditingController(text: widget.eventModel.venueAddressLine2 ?? "");
    venueCityController =
        TextEditingController(text: widget.eventModel.venueCity ?? "");
    venueStateController =
        TextEditingController(text: widget.eventModel.venueState ?? "");
    venueZipCodeController =
        TextEditingController(text: widget.eventModel.venueZipCode ?? "");
  }

  @override
  void dispose() {
    tabController.dispose();
    nameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    numberController.dispose();
    companyController.dispose();
    eventNameController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    venueController.dispose();
    // poNumberController.dispose();
    venueAddress1Controller.dispose();
    venueAddress2Controller.dispose();
    venueCityController.dispose();
    venueStateController.dispose();
    venueZipCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Container(
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Edit Event",
                textColor: Colors.white,
              ),
              SizedBox(height: 2.5.h),
              Container(
                height: 5.5.h,
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TabBar(
                  controller: tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(
                    fontSize: isTab() ? 8.sp : 10.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Kanit",
                  ),
                  dividerColor: Colors.transparent,
                  indicator: const BoxDecoration(
                    color: pinkColor,
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white,
                  isScrollable: isTab() ? false : true,
                  tabAlignment:
                      isTab() ? TabAlignment.fill : TabAlignment.start,
                  tabs: const [
                    Tab(text: 'Edit Contact Information'),
                    Tab(text: 'Edit Event'),
                    Tab(text: 'Manage Client'),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: tabController,
                  children: [
                    contactInfoForm(widget.eventModel),
                    editEventForm(widget.eventModel),
                    ManageClientTab(
                      id: widget.eventModel.userId is String
                          ? widget.eventModel.userId ?? ""
                          : widget.eventModel.userId.id ?? "",
                      eventId: widget.eventModel.sId!,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  hitUpdateContactInfoApi(EventsEstimate eventModel) async {
    final userModel = Get.find<Storage>().restoreUserData() ?? UserModel();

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
    if (numberController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }
    // if (companyController.text.trim().isEmpty &&
    //     nameController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter company name");
    //   return false;
    // }

    var map = {
      "eventId": eventModel.sId,
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "mobile": numberController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "company": companyController.text.trim()
    };
    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updateContactInformation}/${eventModel.contactInformation?.sId ?? ""}",
            map)
        .then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<EventsEstimate>.fromJson(
          value.data,
          (json) => EventsEstimate.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          if (userModel?.userRole == "client") {
            submittedEventsController.hitGetEventsApi();
            // submittedEventsController.hitGetNewRequestApi();
          } else {
            // submittedEventsController.hitNewRequestsSuperAdminApi();
            submittedEventsController.hitGetActionRequiredApi();
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Widget contactInfoForm(dynamic eventModel) {
    return SingleChildScrollView(
      child: Column(
        children: [
          CustomTextField(
            controller: nameController,
            hintText: "Type here",
            heading: "First Name",
            textInputType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          CustomTextField(
            controller: lastNameController,
            hintText: "Type here",
            heading: "Last Name",
            textInputType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          CustomTextField(
            controller: numberController,
            heading: "Phone Number",
            hintText: "Type here",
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
            height: 0.5.h,
          ),
          CustomTextField(
            controller: emailController,
            heading: "Email",
            hintText: "abc@xyz.com",
            textInputType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            // enabled: false,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          CustomTextField(
            controller: companyController,
            hintText: "Type here",
            heading: "Company Name",
            textInputType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                      Get.back();
                    },
                    title: "Close"),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: CustomButton(
                    onTap: () {
                      Get.back();
                      hitUpdateContactInfoApi(eventModel);
                    },
                    color: pinkColor,
                    title: "Submit"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  hitUpdateEventApi(EventsEstimate eventModel) async {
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
        DateFormat('E MM/dd/yyyy').parse(startDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy').parse(endDateController.text.trim()));

    var map = {
      "userId": userModel.id,
      "eventName": eventNameController.text.trim(),
      "eventStart": startDate,
      "eventEnd": endDate,
      "venue": venueController.text.trim(),
      // "poNumber": poNumberController.text.trim(),
      "venueAddressLine1": venueAddress1Controller.text.trim(),
      "venueAddressLine2": venueAddress2Controller.text.trim(),
      "venueCity": venueCityController.text.trim(),
      "venueState": venueStateController.text.trim(),
      "venueZipCode": venueZipCodeController.text.trim(),
      "location": {
        "latitude": submittedEventsController.lat.value,
        "longitude": submittedEventsController.long.value
      }
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateEvent}/${eventModel.sId ?? ""}", map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventsEstimate>.fromJson(
          value.data,
          (json) => EventsEstimate.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          if (userModel.userRole == "client") {
            submittedEventsController.hitGetEventsApi();
            // submittedEventsController.hitGetNewRequestApi();
          } else {
            // submittedEventsController.hitNewRequestsSuperAdminApi();
            submittedEventsController.hitGetActionRequiredApi();
          }
          // submittedEventsController.hitGetEventsApi();
          // submittedEventsController.hitGetActionRequiredApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Widget editEventForm(dynamic eventModel) {
    DateTime selectedDate = DateTime.now();
    DateTime endDate = DateTime.now();

    Future<void> selectDate(BuildContext context, bool fromDate) async {
      final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: fromDate
              ? DateTime(1900)
              : startDateController.text.isNotEmpty
                  ? DateFormat('EEE MM/dd/yyyy')
                      .parse(startDateController.text.trim())
                  : DateTime.now(),
          lastDate: DateTime(3000));
      if (picked != null && picked != selectedDate) {
        setState(() {
          if (fromDate) {
            selectedDate = picked;
            startDateController.text = CustomWidgets.formattedStringDateYy(
                selectedDate.toIso8601String());
          } else {
            endDate = picked;
            endDateController.text =
                CustomWidgets.formattedStringDateYy(endDate.toIso8601String());
          }
        });
      }
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          // SizedBox(
          //   height: 1.h,
          // ),
          // CustomTextField(
          //   controller: poNumberController,
          //   heading: "PO Number",
          //   hintText: "Type here...",
          //   textInputType: TextInputType.text,
          //   textInputAction: TextInputAction.next,
          //   maxLength: 10,
          // ),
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
              border: Border.all(color: Colors.white),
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
            isLatLngRequired: true,
            getPlaceDetailWithLatLng: (Prediction prediction) async {
              submittedEventsController.lat.value = prediction.lat ?? "";
              submittedEventsController.long.value = prediction.lng ?? "";
              List<Placemark> p = await placemarkFromCoordinates(
                  double.parse(submittedEventsController.lat.value),
                  double.parse(submittedEventsController.long.value));

              if (p.isNotEmpty) {
                Placemark place = p[0];
                venueCityController.text =
                    place.locality ?? place.administrativeArea ?? "";
                if (place.country == 'Saudi Arabia') {
                  venueCityController.text = 'Riyadh';
                }
                // venueStateController.text = place.administrativeArea ?? "";
                String? shortState =
                    await getStateShortName(prediction.placeId!);

                venueStateController.text =
                    shortState ?? place.administrativeArea ?? "";
                venueZipCodeController.text = place.postalCode ?? "";
              }
            },
            // itemClick: (Prediction prediction) async {
            //   venueAddress1Controller.text = prediction.description ?? "";
            //   venueAddress1Controller.selection = TextSelection.fromPosition(
            //       TextPosition(offset: (prediction.description ?? "").length));
            // },
            itemClick: (Prediction prediction) async {
              List<Placemark> p = await placemarkFromCoordinates(
                  double.parse(submittedEventsController.lat.value),
                  double.parse(submittedEventsController.long.value));
              Placemark place = p[0];
              final fullAddress = prediction.description ?? "";
              final parts = fullAddress.split(',');

              // Set Address Line 1 to the first part of the address.
              venueAddress1Controller.text =
                  parts.isNotEmpty ? parts[0].trim() : "";

              // If there are additional parts, combine them for Address Line 2.
              if (parts.length > 1) {
                List<String> addressParts =
                    parts.sublist(1).map((p) => p.trim()).toList();

                List<String> excludeKeywords = [
                  "County",
                  "City",
                  "State",
                  "Province",
                  "${place.country}"
                ];

                addressParts.removeWhere((part) =>
                    excludeKeywords.any((keyword) => part.contains(keyword)));

                venueAddress2Controller.text = addressParts.join(', ').trim();
              } else {
                venueAddress2Controller.text = "";
              }

              // Optionally, update the selection of the text in Address Line 1.
              venueAddress1Controller.selection = TextSelection.fromPosition(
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
            hintText: "Type here...(Optional)",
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
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: CustomStrokeBtn(onTap: () => Get.back(), title: "Close"),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: CustomButton(
                    onTap: () {
                      Get.back();
                      hitUpdateEventApi(eventModel);
                    },
                    color: pinkColor,
                    title: "Submit"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
