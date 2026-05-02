import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/create_event/controller/event_download_upload_controller.dart';
import 'package:showphaze/ui/create_event/widget/address_and_billing_section.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_three_option_menu.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/ui/admin/create_event/create_event_preview_dialog.dart';
import 'package:showphaze/ui/admin/create_event/widget/build_additional_field_widget.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/common_model_multiplepositions.dart';
import 'package:showphaze/widgets/custom_calendar_dropdown.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../network/model/event_info_model.dart';
import '../../../network/model/position_info_data_model.dart';
import '../../../network/model/position_info_model.dart';
import '../../../network/model/positions_model.dart';
import '../../../network/model/session_info_model.dart';
import '../../../network/model/user_model.dart';
import '../../../storage/get_storage.dart';
import '../../../widgets/colors.dart';
// import '../../../widgets/common_heading_client_login.dart';
import '../../../widgets/common_toolbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_dropdown.dart';
import '../../../widgets/custom_model_dropdown.dart';
import '../../../widgets/custom_storke_btn.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_widgets.dart';
import '../../../widgets/phone_formatter.dart';
import '../../create_event/controller/build_your_event_controller.dart';
import '../../onboarding_contractor/controller/onboarding_controller.dart';
import 'dart:math' as math;

class AdminNewEventScreen extends StatefulWidget {
  final void Function() onBackTap;
  const AdminNewEventScreen({super.key, required this.onBackTap});

  @override
  State<AdminNewEventScreen> createState() => _AdminNewEventScreenState();
}

class _AdminNewEventScreenState extends State<AdminNewEventScreen> {
  TextEditingController nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyController = TextEditingController();
  final companyAddressController = TextEditingController();
  final coiAddressController = TextEditingController();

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

  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final address1EditController = TextEditingController();
  final address2EditController = TextEditingController();
  final cityEditController = TextEditingController();
  final stateEditController = TextEditingController();
  final zipCodeEditController = TextEditingController();

  final numberOfHoursController = TextEditingController();

  final positionStartDateEditController = TextEditingController();
  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();

  final pageController = PageController();

  final buildYourEventController = Get.put(BuildYourEventController());

  final onboardingController = Get.put(OnboardingController());

  final bool isCreatingEvent = Get.arguments is Map
      ? Get.arguments['isCreatingEvent'] ?? false
      : Get.arguments ?? false;
  late dynamic contactInfo;
  late dynamic eventInfo;

  late dynamic sessionInfo;
  late dynamic positionInfo;
  final RxList<Map<String, dynamic>> _fieldsList = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _additionalEntriesList =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _positionsList =
      <Map<String, dynamic>>[].obs;

  bool isCOIAddressEnable = true;
  bool isBillingAddressEnable = true;
  bool isCheckboxesDisabled = false;
  List<Map<String, String>> estimateProfiles = [];
  List<Map<String, String>> depositInvoiceProfiles = [];
  List<Map<String, String>> invoiceProfiles = [];
  bool isClientSelectedFromDropdown = false;
  bool sendEmailToClient = true;

  List<FocusNode> numberOfHoursFocusNodes = [];
  List<FocusNode> commentsFocusNodes = [];

  UserModel? userModel;
  DateTime selectedDate = DateTime.now();
  DateTime endDate = DateTime.now();
  String? clientId;
  String? eventId;
  bool? isFromSavedDraft;
  final FocusNode sessionNameFocusNode = FocusNode();

  List<Map<String, dynamic>> initialPositions = [];
  void saveInitialPositions() {
    initialPositions = _positionsList.map((position) {
      return {
        'timeIn': position['timeIn'].value,
        'timeOut': position['timeOut'].value,
        'mealOption': position['mealOption'].value,
        'complexity': position['complexity'].value,
        'attire': position['attire'].value,
        'comments': position['comments'],
        'numberOfHours': position['numberOfHours'],
        'isOvernight': position['isOvernight'].value,
        'date': position['date'],
      };
    }).toList();
  }

  bool hasDataChanged() {
    // Check if positions were added/removed
    if (initialPositions.length != _positionsList.length) return true;

    // Check each position's fields
    for (int i = 0; i < _positionsList.length; i++) {
      final current = _positionsList[i];
      final initial = initialPositions[i];

      if (current['timeIn'].value != initial['timeIn'] ||
          current['timeOut'].value != initial['timeOut'] ||
          current['mealOption'].value != initial['mealOption'] ||
          current['complexity'].value != initial['complexity'] ||
          current['attire'].value != initial['attire'] ||
          current['comments'] != initial['comments'] ||
          current['numberOfHours'] != initial['numberOfHours'] ||
          current['isOvernight'].value != initial['isOvernight'] ||
          current['date'] != initial['date']) {
        return true;
      }
    }
    return false;
  }

  void _initializeControllers(int index) {
    while (startDateControllers.length <= index) {
      startDateControllers.add(TextEditingController());
    }
    while (timeInControllers.length <= index) {
      timeInControllers.add(TextEditingController());
    }
    while (timeEndControllers.length <= index) {
      timeEndControllers.add(TextEditingController());
    }
    while (numberOfHoursControllers.length <= index) {
      numberOfHoursControllers.add(TextEditingController());
    }
    while (additionalComment.length <= index) {
      additionalComment.add(TextEditingController());
    }
    while (numberOfHoursFocusNodes.length <= index) {
      numberOfHoursFocusNodes.add(FocusNode());
    }
    while (commentsFocusNodes.length <= index) {
      commentsFocusNodes.add(FocusNode());
    }
    while (isEditingComments.length <= index) {
      isEditingComments.add(false.obs);
    }
    while (isEditingNumberOfHours.length <= index) {
      isEditingNumberOfHours.add(false.obs);
    }
  }

  @override
  void initState() {
    final arguments = Get.arguments;
    if (arguments != null && arguments['isFromSavedDraft'] != null) {
      isFromSavedDraft = arguments['isFromSavedDraft'];
    } else {
      isFromSavedDraft = false;
    }
    if (arguments != null && arguments['eventId'] != null) {
      eventId = arguments['eventId'];
    }

    if (arguments != null && arguments['contactInfo'] != null) {
      contactInfo = arguments['contactInfo'];
    } else {
      contactInfo = Get.find<Storage>().restoreContactInfo();
    }
    if (arguments != null && arguments['eventInfo'] != null) {
      eventInfo = arguments['eventInfo'];
    } else {
      eventInfo = Get.find<Storage>().restoreEventInfo();
    }
    if (arguments != null && arguments['sessionInfo'] != null) {
      sessionInfo = arguments['sessionInfo'];
    } else {
      sessionInfo = Get.find<Storage>().restoreSessionInfo();
    }
    if (arguments != null && arguments['positionInfo'] != null) {
      positionInfo = arguments['positionInfo'];
    } else {
      positionInfo = Get.find<Storage>().restorePositionInfo();
    }
    super.initState();
    userModel = Get.find<Storage>().restoreUserData();
    buildYourEventController.isPickTimeEnables1.clear();
    buildYourEventController.isTBDEnables1.clear();
    buildYourEventController.isAdditionalTBDEnables1.clear();
    buildYourEventController.isAdditionalPickTimeEnables1.clear();
    buildYourEventController.isTBDEnables.clear();
    buildYourEventController.isPickTimeEnables.clear();

    nameController.text = contactInfo?.firstName ?? "";
    lastNameController.text = contactInfo?.lastName ?? "";
    emailController.text = contactInfo?.email ?? "";
    String formattedNumber =
        PhoneNumberFormatter.formattedPhoneNumber(contactInfo?.mobile ?? "");
    numberController.text = formattedNumber ?? "";
    companyController.text = contactInfo?.company ?? "";
    // Check if contactInfo has clientDetails property (dynamic type check)
    companyAddressController.text = (contactInfo?.clientDetails != null)
        ? (contactInfo.clientDetails?.companyAddress ?? "")
        : "";
    coiAddressController.text = (contactInfo?.clientDetails != null)
        ? (contactInfo.clientDetails?.cOIAddress ?? "")
        : "";

    // Auto-fill billing profiles from contactInfo clientDetails
    if (contactInfo?.clientDetails?.emails != null) {
      // Populate estimateProfiles
      if (contactInfo.clientDetails?.emails?.estimateEmails != null) {
        estimateProfiles = contactInfo.clientDetails!.emails!.estimateEmails!
            .map<Map<String, String>>((email) => <String, String>{
                  'name': email.name ?? '',
                  'email': email.estimateEmail ?? '',
                  'phone': email.estimateMobile ?? '',
                })
            .toList();
      }

      // Populate depositInvoiceProfiles
      if (contactInfo.clientDetails?.emails?.depositInvoiceEmails != null) {
        depositInvoiceProfiles =
            contactInfo.clientDetails!.emails!.depositInvoiceEmails!
                .map<Map<String, String>>((email) => <String, String>{
                      'name': email.name ?? '',
                      'email': email.depositInvoiceEmail ?? '',
                      'phone': email.depositInvoiceMobile ?? '',
                    })
                .toList();
      }

      // Populate invoiceProfiles
      if (contactInfo.clientDetails?.emails?.invoiceEmails != null) {
        invoiceProfiles = contactInfo.clientDetails!.emails!.invoiceEmails!
            .map<Map<String, String>>((email) => <String, String>{
                  'name': email.name ?? '',
                  'email': email.invoiceEmail ?? '',
                  'phone': email.invoiceMobile ?? '',
                })
            .toList();
      }
    }

    if (eventInfo != null) {
      eventNameController.text = eventInfo?.eventName ?? "";
      startDateController.text =
          CustomWidgets.formattedStringDated(eventInfo?.eventStart ?? "");
      endDateController.text =
          CustomWidgets.formattedStringDated(eventInfo?.eventEnd ?? "");
      venueController.text = eventInfo?.venue ?? "";
      // poNumberController.text = eventInfo?.poNumber ?? "";
      venueAddress1Controller.text = eventInfo?.venueAddressLine1 ?? "";
      venueAddress2Controller.text = eventInfo?.venueAddressLine2 ?? "";
      venueCityController.text = eventInfo?.venueCity ?? "";
      venueStateController.text = eventInfo?.venueState ?? "";
      venueZipCodeController.text = eventInfo?.venueZipCode ?? "";
    }

    if (sessionInfo != null) {
      if (sessionInfo?.sessionStart != '' && sessionInfo?.sessionEnd != '') {
        selectedDate = DateTime.parse(
            sessionInfo?.sessionStart ?? sessionStartDateController.text);
        endDate = DateTime.parse(
            sessionInfo?.sessionEnd ?? sessionEndDateController.text);
      }
      sessionNameController.text = sessionInfo?.sessionName ?? "";
      sessionStartDateController.text =
          CustomWidgets.formattedStringDated(sessionInfo?.sessionStart ?? "");
      sessionEndDateController.text =
          CustomWidgets.formattedStringDated(sessionInfo?.sessionEnd ?? "");
      sessionPointOfContact.text = sessionInfo?.sessionContactPoint ?? "";
      sessionContactPhoneController.text = sessionInfo?.mobile ?? "";
    } else if (eventInfo != null) {
      selectedDate = DateTime.parse(eventInfo.eventStart);
      endDate = DateTime.parse(eventInfo.eventEnd);
    }

    sessionCheckInLocation.text = sessionInfo?.meetingLocation ?? "";
    if (isFromSavedDraft == true) {
      for (var session in buildYourEventController.sessionsList) {
        buildYourEventController.addSessionPointOfContact(
            session.sessionContactPoint ??
                sessionInfo?.sessionContactPoint ??
                sessionPointOfContact.text ??
                "${nameController.text} ${lastNameController.text}" ??
                "",
            session.mobile ??
                sessionInfo?.mobile ??
                sessionContactPhoneController.text ??
                numberController.text);
      }
    }
    buildYourEventController.addSessionPointOfContact(
        sessionInfo?.sessionContactPoint ??
            "${nameController.text} ${lastNameController.text}" ??
            sessionPointOfContact.text,
        sessionInfo?.mobile ??
            numberController.text ??
            sessionContactPhoneController.text);

    // buildYourEventController.addSessionPointOfContact(
    //   buildYourEventController.sessionsList.isNotEmpty
    //       ? buildYourEventController.sessionsList[0].sessionContactPoint ?? ""
    //       : sessionInfo?.sessionContactPoint ?? "",

    //     sessionInfo?.mobile ?? sessionContactPhoneController.text);
    if (positionInfo != null) {
      positionStartDateController.text = CustomWidgets.formattedStringDateYy(
          positionInfo?.positionData?.first.startDate ?? "");
      timeInController.text = CustomWidgets.utcToTimezone(
          positionInfo?.positionData?.first.timeIn ?? "",
          buildYourEventController.eventInfoModel.value.eventTimezone ??
              buildYourEventController.eventInfoModel.value.eventTimezone ??
              eventInfo?.eventTimezone ??
              "");
      timeEndController.text = CustomWidgets.utcToTimezone(
          positionInfo?.positionData?.first.timeOut ?? "",
          buildYourEventController.eventInfoModel.value.eventTimezone ??
              eventInfo?.eventTimezone ??
              "");
      quantityController.text =
          positionInfo?.positionData?.first.quantity.toString() ?? "";
      attireController.text = positionInfo?.positionData?.first.attire ?? "";
      additionalCommentController.text =
          positionInfo?.positionData?.first.additionalComments ?? "";
    }

    buildYourEventController.sessionsList.clear();
    buildYourEventController.positionDataList.clear();
    buildYourEventController.sessionIndex.value = 0;
    buildYourEventController.pageIndex.value = 0;
    onboardingController.hitGetPositionsApi();
    // if (userModel!.userRole != "coordinator") {
    //   buildYourEventController.hitGetAllClientApi();
    // }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isFromSavedDraft == true) {
        buildYourEventController.hitGetSessionsApi(
            hideLoader: true, eventsId: eventId);
        pageController.jumpToPage(3);
      } else {
        if (_isSessionInfoFilled()) {
          log('Navigating to page 2');
          if (_isPositionInfoFilled()) {
            log('Navigating to page 3');
            buildYourEventController.hitGetSessionsApi(hideLoader: true);
            buildYourEventController.sessionIndex.value = 1;
            pageController.jumpToPage(2);
          } else {
            buildYourEventController.sessionIndex.value = 2;
            pageController.jumpToPage(2);
          }
        } else if (_isEventInfoFilled()) {
          log('Navigating to page 2');
          pageController.jumpToPage(2);
        } else if (_isContactInfoFilled()) {
          log('Navigating to page 1');
          pageController.jumpToPage(1);
        } else {
          log('Navigating to page 0');
          pageController.jumpToPage(0);
        }
      }
    });
    // _addNewField();
    _clearAllDates();
    _clearFields();
    quantityController.clear();
    numberOfHoursController.clear();
    overnight = false;
    buildYourEventController.isPickTimeEnable(true);
    buildYourEventController.isTBDEnable(false);
    timeInController.clear();
    timeEndController.clear();
    buildYourEventController.isAllPositionEnable.value = false;
    sessionNameFocusNode.addListener(() => setState(() {}));

    // buildYourEventController.initializeFields(_fieldsList.length);
  }

  bool _isContactInfoFilled() {
    // Retrieve contact info from storage

    bool isFilled = contactInfo != null &&
        contactInfo?.firstName != null &&
        contactInfo?.email != null;
    log('Is Contact Info Filled: $isFilled');
    return isFilled;
  }

  bool _isEventInfoFilled() {
    // Retrieve event info from storage
    bool isFilled = eventInfo != null &&
        eventInfo?.eventName != null &&
        eventInfo?.eventStart != null &&
        eventInfo?.eventEnd != null;
    log('Is Event Info Filled: $isFilled');
    if (isFromSavedDraft == true) {
      buildYourEventController.savedEventInfoModel.value = eventInfo;
    } else if (eventInfo != null) {
      buildYourEventController.eventInfoModel.value = eventInfo;
    }
    return isFilled;
  }

  bool _isSessionInfoFilled() {
    // Retrieve session info from storage
    if (isFromSavedDraft == true) {
      return true;
    }
    bool isFilled = sessionInfo != null &&
        sessionInfo?.sessionName != null &&
        sessionInfo?.sessionStart != null;
    log('Is Session Info Filled: $isFilled');
    if (sessionInfo != null) {
      buildYourEventController.sessionInfoModel.value = sessionInfo!;
    }

    return isFilled;
  }

  bool _isPositionInfoFilled() {
    // Retrieve session info from storage
    if (isFromSavedDraft == true) {
      return true;
    }
    bool isFilled = positionInfo != null &&
        positionInfo?.positionData?.first.positionName != null &&
        positionInfo?.positionData?.first.startDate != null;
    log('Is Session Info Filled: $isFilled');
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
  void dispose() {
    buildYourEventController.isAllSessionEnable.value = false;
    buildYourEventController.sessionPointOfContactList.clear();
    buildYourEventController.dispose();
    for (final node in numberOfHoursFocusNodes) {
      node.dispose();
    }
    for (final node in commentsFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool overnight = false;
  // Add this method to check if all session dates are selected
  bool _areAllSessionDatesSelected() {
    // Handle null cases
    if (buildYourEventController.sessionInfoModel.value.sessionStart == null ||
        buildYourEventController.sessionInfoModel.value.sessionEnd == null) {
      return false;
    }

    // Safely parse dates
    final sessionStart = DateTime.tryParse(
      buildYourEventController.sessionInfoModel.value.sessionStart!,
    );
    final sessionEnd = DateTime.tryParse(
      buildYourEventController.sessionInfoModel.value.sessionEnd!,
    );

    if (sessionStart == null || sessionEnd == null) return false;

    // Generate session dates (normalize to midnight)
    final sessionDates = <DateTime>[];
    DateTime currentDate =
        DateTime(sessionStart.year, sessionStart.month, sessionStart.day);
    final normalizedEnd =
        DateTime(sessionEnd.year, sessionEnd.month, sessionEnd.day);

    while (!currentDate.isAfter(normalizedEnd)) {
      sessionDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Check if all dates are selected (ignore time)
    return sessionDates.every((sessionDate) {
      return buildYourEventController.selectedDates.any(
        (selectedDate) =>
            selectedDate.year == sessionDate.year &&
            selectedDate.month == sessionDate.month &&
            selectedDate.day == sessionDate.day,
      );
    });
  }

  void _handleCalendarDates(List<DateTime> dates) {
    final newDates = dates.toSet().toList();

    // Remove fields that are no longer selected
    _fieldsList.removeWhere((field) => !newDates.contains(field['date']));

    // Add new fields for selected dates
    for (DateTime date in newDates) {
      if (!_fieldsList.any((field) => field['date'] == date)) {
        _addNewField(date: date);
      }
    }
    // // Update the checkbox state based on selection
    buildYourEventController.addAllDatesofSession.value =
        _areAllSessionDatesSelected();

    buildYourEventController.selectedDates.refresh();
    buildYourEventController.addAllDatesofSession.refresh(); // Add this line

    setState(() {});
  }

  void _selectAllDatesInSession(
      DateTime sessionStartDate, DateTime sessionEndDate) {
    // Clear existing selected dates
    buildYourEventController.selectedDates.clear();

    // Add all dates in the session range to selectedDates
    DateTime currentDate = sessionStartDate;
    while (currentDate.isBefore(sessionEndDate) ||
        currentDate.isAtSameMomentAs(sessionEndDate)) {
      buildYourEventController.selectedDates.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }
    _handleCalendarDates(buildYourEventController.selectedDates);

    // Trigger UI update
    buildYourEventController.selectedDates.refresh();
  }

  void _clearAllDates() {
    // Clear all selected dates
    buildYourEventController.selectedDates.clear();
    _handleCalendarDates(buildYourEventController.selectedDates);
    // Trigger UI update
    buildYourEventController.selectedDates.refresh();
  }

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
        child: CustomBackgroundContainer(
            child: SafeArea(
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isTab() ? 40 : 10),
              child: Column(children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xffD175B6)),
                        borderRadius: BorderRadius.circular(5)),
                    child: StepBar(
                      onResetTap: hitReset,
                      sessionCheckInLocationEditController:
                          sessionCheckInLocationEditController,
                      sessionContactPhoneEditController:
                          sessionContactPhoneEditController,
                      sessionEndDateEditController:
                          sessionEndDateEditController,
                      sessionNameEditController: sessionNameController,
                      sessionPointOfContactEditController:
                          sessionPointOfContactEditController,
                      sessionStartDateEditController:
                          sessionStartDateEditController,
                      endDateController: endDateController,
                      startDateController: startDateController,
                      address1EditController: address1EditController,
                      poNumberController: poNumberController,
                      address2EditController: address2EditController,
                      cityEditController: cityEditController,
                      stateEditController: stateEditController,
                      zipCodeEditController: zipCodeEditController,
                      pageController: pageController,
                      eventInfo: eventInfo,
                      contactInfo: contactInfo,
                      sessionInfo: sessionInfo,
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
    buildYourEventController.clearData();
    eventInfo = null;
    isFromSavedDraft = false;

    buildYourEventController.sessionsList.clear();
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
    companyAddressController.clear();
    coiAddressController.clear();
    eventNameController.clear();
    startDateController.clear();
    endDateController.clear();
    venueController.clear();
    poNumberController.clear();
    venueAddress1Controller.clear();
    venueAddress2Controller.clear();
    address1Controller.clear();
    address2Controller.clear();
    cityController.clear();
    stateController.clear();
    zipCodeController.clear();
    venueCityController.clear();
    venueStateController.clear();
    venueZipCodeController.clear();
    sessionNameController.clear();
    sessionStartDateController.clear();
    sessionEndDateController.clear();
    sessionPointOfContact.clear();
    sessionContactPhoneController.clear();
    sessionCheckInLocation.clear();
    sessionNameEditController.clear();
    sessionStartDateEditController.clear();
    sessionEndDateEditController.clear();
    sessionPointOfContactEditController.clear();
    sessionContactPhoneEditController.clear();
    sessionCheckInLocationEditController.clear();
    positionStartDateController.clear();
    timeInController.clear();
    timeEndController.clear();
    quantityController.clear();
    numberOfHoursController.clear();
    attireController.clear();
    additionalCommentController.clear();
    positionStartDateEditController.clear();
    timeInEditController.clear();
    timeEndEditController.clear();
    quantityEditController.clear();
    attireEditController.clear();
    additionalEditCommentController.clear();
    buildYourEventController.sessionPointOfContactList.clear();
    isCOIAddressEnable = true;
    isBillingAddressEnable = true;
    coiAddressController.clear();
    estimateProfiles.clear();
    depositInvoiceProfiles.clear();
    invoiceProfiles.clear();
    _clearAllDates();
    _clearFields();
  }

  hitSessionControllersReset() {
    address1Controller.clear();
    address2Controller.clear();
    cityController.clear();
    stateController.clear();
    zipCodeController.clear();
    poNumberController.clear();

    sessionNameController.clear();
    // sessionCheckInLocation.clear();
    sessionPointOfContact.clear();
    sessionContactPhoneController.clear();
    sessionStartDateController.clear();
    sessionEndDateController.clear();
    buildYourEventController.isSameAddressAsEvent(true);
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
                const Center(
                  child: CustomText(
                    text: "Contact Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                ),
                SizedBox(
                  height: 2.h,
                ),
                if (userModel!.userRole != "coordinator")
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Search Client To Fill Contact Information",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w300,
                          fontSize: isTab() ? 10.sp : 12.sp,
                        ),
                      ),
                      SizedBox(
                        height: .5.h,
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: CustomSearchableDropdown2(
                          items: buildYourEventController.getAllAdminClientList,
                          onChanged: (value) {
                            setState(() {
                              clientId = value.sId;
                              nameController.text = value.firstName ?? "";
                              lastNameController.text = value.lastName ?? "";
                              String formattedNumber =
                                  PhoneNumberFormatter.formattedPhoneNumber(
                                      value.mobile ?? "");
                              numberController.text = formattedNumber;
                              emailController.text = value.email ?? "";
                              companyController.text = value.companyName ?? "";
                              isClientSelectedFromDropdown = true;
                              // Disable checkboxes and set isCOIAddressEnable to false
                              isCheckboxesDisabled = true;
                              isCOIAddressEnable = false;
                            });
                          },
                          onClear: () {
                            setState(() {
                              nameController.clear();
                              lastNameController.clear();
                              emailController.clear();
                              numberController.clear();
                              companyController.clear();
                              companyAddressController.clear();
                              coiAddressController.clear();
                              clientId = "";
                              isClientSelectedFromDropdown = false;
                              isCOIAddressEnable = true;

                              // Re-enable checkboxes
                              isCheckboxesDisabled = false;
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                    ],
                  ),
                if (userModel!.userRole != "coordinator")
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: whiteColor,
                          height: 1,
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      const CustomText(
                        text: "OR",
                        textColor: whiteColor,
                        textSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      const Expanded(
                        child: Divider(
                          color: whiteColor,
                          height: 1,
                        ),
                      ),
                    ],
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Company Address",
                      style: TextStyle(
                        color: whiteColor,
                        fontWeight: FontWeight.w300,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    GooglePlaceAutoCompleteTextField(
                      boxDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: whiteColor),
                      ),
                      isCrossBtnShown: false,
                      textEditingController: companyAddressController,
                      googleAPIKey: ApiUrls.googleBaseUrl,
                      inputDecoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Type company address",
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: isTab() ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
                        constraints: const BoxConstraints(maxHeight: 48),
                      ),
                      containerHorizontalPadding: 15,
                      textStyle: TextStyle(
                        color: whiteColor,
                        fontSize: isTab() ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      debounceTime: 800,
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (prediction) async {
                        companyAddressController.text =
                            prediction.description ?? '';
                      },
                      itemClick: (prediction) {
                        companyAddressController.selection =
                            TextSelection.fromPosition(
                          TextPosition(
                              offset: companyAddressController.text.length),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                AddressAndBillingSection(
                  isCOIAddressEnable: isCOIAddressEnable,
                  onCOIAddressChanged: (value) =>
                      setState(() => isCOIAddressEnable = value),
                  isBillingAddressEnable: isBillingAddressEnable,
                  onBillingAddressChanged: (value) =>
                      setState(() => isBillingAddressEnable = value),
                  coiAddressController: coiAddressController,
                  googleAPIKey: ApiUrls.googleBaseUrl,
                  estimateProfiles: estimateProfiles,
                  depositInvoiceProfiles: depositInvoiceProfiles,
                  invoiceProfiles: invoiceProfiles,
                  onEstimateProfilesChanged: (list) =>
                      setState(() => estimateProfiles = list),
                  onDepositInvoiceProfilesChanged: (list) =>
                      setState(() => depositInvoiceProfiles = list),
                  onInvoiceProfilesChanged: (list) =>
                      setState(() => invoiceProfiles = list),
                  isCheckboxesDisabled: isCheckboxesDisabled,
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
                            Get.back();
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
                          child: const Center(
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

  String? contactInfoId;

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

    if (numberController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }
    // if (companyController.text.trim().isEmpty &&
    //     (nameController.text.trim().isEmpty ||
    //         lastNameController.text.trim().isEmpty)) {
    //   CustomWidgets.errorSnackBar(content: "Please enter company name");
    //   return false;
    // }
    Map<String, dynamic> buildEmailsObject() {
      return {
        "estimateEmails": estimateProfiles.map((profile) {
          return {
            "name": profile['name'],
            "estimateEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "estimateMobile": profile['phone']?.replaceAll('-', '').trim(),
          };
        }).toList(),
        "invoiceEmails": invoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "invoiceEmail": CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "invoiceMobile": profile['phone']?.replaceAll('-', '').trim(),
          };
        }).toList(),
        "depositInvoiceEmails": depositInvoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "depositInvoiceEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "depositInvoiceMobile":
                profile['phone']?.replaceAll('-', '').trim(),
          };
        }).toList(),
      };
    }

    // Determine COI address based on checkbox

    var map = {
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "mobile": numberController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "company": companyController.text.trim(),
      "isClientSelectedFromDropdown": isClientSelectedFromDropdown,
      "isSameAddress": isCOIAddressEnable,
    };

    // Add clientDetails only if billing is not using contact information
    if (!isBillingAddressEnable) {
      map["clientDetails"] = {
        "emails": buildEmailsObject(),
        "companyAddress": companyAddressController.text.trim(),
        "COIAddress": coiAddressController.text.trim(),
      };
    }
    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addContactInformation, map).then((value) {
      // Get.back();
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<ContactInformationId>.fromJson(
          value.data,
          (json) => ContactInformationId.fromJson(json),
        );
        if (response.success ?? false) {
          ContactInformationId contactInfoModel =
              response.data ?? ContactInformationId();
          contactInfoId = response.data?.id;

          buildYourEventController.contactInfoModel.value = contactInfoModel;
          // Store data in GetStorage
          Get.find<Storage>().storeContactInfo(contactInfoModel);
          buildYourEventController.addSessionPointOfContact(
              "${nameController.text} ${lastNameController.text}",
              numberController.text);
          // buildYourEventController.sessionPointOfContactList.add({
          //   "name": "${nameController.text} ${lastNameController.text}",
          //   "phone": numberController.text
          // });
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
                  focusNode: null,
                  heading: "Venue",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  maxLines: 1,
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
                    log("placeDetails$prediction");
                    buildYourEventController.lat.value = prediction.lat ?? "";
                    buildYourEventController.long.value = prediction.lng ?? "";
                    List<Placemark> p = await placemarkFromCoordinates(
                        double.parse(buildYourEventController.lat.value),
                        double.parse(buildYourEventController.long.value));

                    if (p.isNotEmpty) {
                      Placemark place = p[0];
                      buildYourEventController.place.value = place;

                      if (place.locality.toString().isNotEmpty) {
                        venueCityController.text = place.locality ?? "";
                      } else {
                        venueCityController.text =
                            place.administrativeArea ?? "";
                      }
                      if (place.country == 'Saudi Arabia') {
                        venueCityController.text = 'Riyadh';
                      }
                      String? shortState =
                          await getStateShortName(prediction.placeId!);

                      venueStateController.text =
                          shortState ?? place.administrativeArea ?? "";

                      venueZipCodeController.text = place.postalCode ?? "";
                    }
                  },
                  itemClick: (Prediction prediction) async {
                    // List<Placemark> p = await placemarkFromCoordinates(
                    //     double.parse(buildYourEventController.lat.value),
                    //     double.parse(buildYourEventController.long.value));
                    Placemark place = buildYourEventController.place.value;

                    final fullAddress = prediction.description ?? "";
                    final parts = fullAddress.split(',');

                    // Set Address Line 1 to the first part of the address.
                    venueAddress1Controller.text =
                        parts.isNotEmpty ? parts[0].trim() : "";

                    // If there are additional parts, filter out state, county, and city names.
                    if (parts.length > 1) {
                      List<String> addressParts =
                          parts.sublist(1).map((p) => p.trim()).toList();

                      // List of known state, county, and city names to exclude (You may need to expand this list)
                      List<String> excludeKeywords = [
                        "County",
                        "City",
                        "State",
                        "Province",
                        "${place.country}"
                      ];

                      // Filter out unwanted address components
                      addressParts.removeWhere((part) => excludeKeywords
                          .any((keyword) => part.contains(keyword)));

                      venueAddress2Controller.text =
                          addressParts.join(', ').trim();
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
                      var eventInfoData;
                      if (isFromSavedDraft == true) {
                        eventInfoData = eventInfo ??
                            buildYourEventController.savedEventInfoModel.value;
                        if (eventInfoData.id != null) {
                          hitUpdateEventApi(eventInfoData);
                        } else {
                          hitAddEventApi();
                        }
                      } else {
                        eventInfoData = eventInfo ??
                            buildYourEventController.eventInfoModel.value;
                        if (eventInfoData.sId != null) {
                          hitUpdateEventApi(eventInfoData);
                        } else {
                          hitAddEventApi();
                        }
                      }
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

  Future<void> _selectDate(BuildContext context, bool fromDate) async {
    DateTime firstDate = fromDate
        ? DateTime(1900)
        : startDateController.text.isNotEmpty
            ? DateFormat('EEE MM/dd/yyyy')
                .parse(startDateController.text.trim())
            : DateTime.now();

    DateTime initialDate =
        DateTime.now().isBefore(firstDate) ? firstDate : DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(3000),
    );

    if (picked != null) {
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

  bool isDateInFormat(String date) {
    try {
      // Attempt to parse the date strictly in E MM/dd/yyyy format
      DateFormat format = DateFormat('yyyy-MM-dd');
      DateTime parsedDate = format.parseStrict(date);

      // If no exception, return true (date is in correct format)
      return true;
    } catch (e) {
      return false; // Parsing failed, meaning format is incorrect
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
    // String startDate = "";
    // String endDate = "";

    // startDate = DateFormat('yyyy-MM-dd').format(
    //     DateFormat('E MM/dd/yyyy').parse(startDateController.text.trim()));
    // endDate = DateFormat('yyyy-MM-dd')
    //     .format(DateFormat('E MM/dd/yyyy').parse(endDateController.text.trim()));
    String startDateInput = startDateController.text.trim();
    String endDateInput = endDateController.text.trim();

    String startDate = isDateInFormat(startDateInput)
        ? startDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(startDateInput));

    String endDate = isDateInFormat(endDateInput)
        ? endDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(endDateInput));

    final localContactInfoId = isFromSavedDraft == true
        ? contactInfo?.id
        : contactInfoId ??
            buildYourEventController.contactInfoModel.value.id ??
            contactInfo?.sId ??
            "";
    var map = {
      "contactInformationId": localContactInfoId,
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
      },
      if (clientId != null) "userId": clientId,
    };

    // if ((userModel.id ?? "").isNotEmpty) {
    //   map["userId"] = userModel.id ?? "";
    // }

    if (venueAddress2Controller.text.trim().isNotEmpty) {
      map["venueAddressLine2"] = venueAddress2Controller.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addEvent, map).then((value) {
      CustomWidgets.hideLoader();
      // Get.back();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventInfoModel eventInfoModel = response.data ?? EventInfoModel();
          buildYourEventController.eventInfoModel.value = eventInfoModel;
          sessionCheckInLocation.text = eventInfoModel.venue ?? "";
          Get.find<Storage>().storeEventInfo(eventInfoModel);
          buildYourEventController.isSameAddressAsEvent(true);
          buildYourEventController.selectedPositions.clear();
          pageController.jumpToPage(2);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitUpdateEventApi(dynamic eventModel) async {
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

    String startDateInput = startDateController.text.trim();
    String endDateInput = endDateController.text.trim();

    String startDate = isDateInFormat(startDateInput)
        ? startDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(startDateInput));

    String endDate = isDateInFormat(endDateInput)
        ? endDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(endDateInput));

    final contactInfo = Get.find<Storage>().restoreContactInfo();

    var map = {
      "contactInformationId":
          buildYourEventController.contactInfoModel.value.id ??
              contactInfo?.id ??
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

    if (venueAddress2Controller.text.trim().isNotEmpty) {
      map["venueAddressLine2"] = venueAddress2Controller.text.trim();
    }
    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updateEvent}/${(isFromSavedDraft ?? false) ? eventModel.id : eventModel.sId ?? ""}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          EventInfoModel eventInfoModel = response.data ?? EventInfoModel();
          buildYourEventController.eventInfoModel.value = eventInfoModel;
          sessionCheckInLocation.text = eventInfoModel.venue!;
          Get.find<Storage>().storeEventInfo(eventInfoModel);
          buildYourEventController.isSameAddressAsEvent(true);
          buildYourEventController.selectedPositions.clear();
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
                      onTap: () async {
                        if (buildYourEventController.sessionsList.isEmpty) {
                          await hitSkipSessionApi(isFromDelete: true);
                          if (buildYourEventController.sessionsList.isEmpty) {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "Please add session first to continue");
                            return;
                          }
                        }
                        // buildYourEventController.sessionIndex.value == 1;
                        // buildYourEventController.update();
                        if (buildYourEventController.sessionIndex.value == 1) {
                          pageController.jumpToPage(3);
                        } else {
                          onPositionAdded();
                        }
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
              const CustomText(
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
                            isFromSavedDraft == true
                                ? await buildYourEventController
                                    .hitGetSessionsApi(
                                        hideLoader: true, eventsId: eventId)
                                : await buildYourEventController
                                    .hitGetSessionsApi();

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
                  if (buildYourEventController.sessionsList.isEmpty)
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
                        _selectDateSession(context, true, createSession: true);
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
                        _selectDateSession(context, false, createSession: true);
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
                controller: poNumberController,
                heading: "PO Number",
                focusNode: null,
                showOptional: true,
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                focusNode: sessionNameFocusNode,
                controller: sessionPointOfContact,
                heading: "Session Point Of Contact",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLines: 1,
              ),
              if (sessionNameFocusNode.hasFocus)
                Container(
                  decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: pinkColor),
                  ),
                  child: ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: buildYourEventController
                          .sessionPointOfContactList.length,
                      itemBuilder: (context, index) {
                        final name = buildYourEventController
                            .sessionPointOfContactList[index]['name'];
                        return GestureDetector(
                          onTap: () {
                            sessionPointOfContact.text = name;
                            sessionContactPhoneController.text =
                                buildYourEventController
                                    .sessionPointOfContactList[index]['phone'];
                            sessionNameFocusNode.unfocus();
                          },
                          child: ListTile(
                            title: CustomText(
                              text: name,
                              textSize: 11,
                              textColor: whiteColor,
                            ),
                          ),
                        );
                      }),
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
                heading: "Meeting Location",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              if (!buildYourEventController.isSameAddressAsEvent.value)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 1.h,
                    ),
                    Text(
                      "Address Line 1",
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
                      textEditingController: address1Controller,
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
                        log("placeDetails$prediction");
                        buildYourEventController.lat.value =
                            prediction.lat ?? "";
                        buildYourEventController.long.value =
                            prediction.lng ?? "";
                        List<Placemark> p = await placemarkFromCoordinates(
                            double.parse(buildYourEventController.lat.value),
                            double.parse(buildYourEventController.long.value));

                        if (p.isNotEmpty) {
                          Placemark place = p[0];
                          buildYourEventController.place.value = place;
                          cityController.text =
                              place.locality ?? place.administrativeArea ?? "";
                          if (place.country == 'Saudi Arabia') {
                            cityController.text = 'Riyadh';
                          }
                          // stateController.text = place.administrativeArea ?? "";
                          String? shortState =
                              await getStateShortName(prediction.placeId!);

                          stateController.text =
                              shortState ?? place.administrativeArea ?? "";
                          zipCodeController.text = place.postalCode ?? "";
                        }
                      },
                      // itemClick: (Prediction prediction) async {
                      //   address1Controller.text = prediction.description ?? "";
                      //   address1Controller.selection =
                      //       TextSelection.fromPosition(TextPosition(
                      //           offset: (prediction.description ?? "").length));
                      // },
                      itemClick: (Prediction prediction) async {
                        // List<Placemark> p = await placemarkFromCoordinates(
                        //     double.parse(buildYourEventController.lat.value),
                        //     double.parse(buildYourEventController.long.value));
                        Placemark place = buildYourEventController.place.value;

                        final fullAddress = prediction.description ?? "";
                        final parts = fullAddress.split(',');

                        // Set Address Line 1 to the first part of the address.
                        address1Controller.text =
                            parts.isNotEmpty ? parts[0].trim() : "";

                        // If there are additional parts, filter out state, county, and city names.
                        if (parts.length > 1) {
                          List<String> addressParts =
                              parts.sublist(1).map((p) => p.trim()).toList();

                          // List of known state, county, and city names to exclude (You may need to expand this list)
                          List<String> excludeKeywords = [
                            "County",
                            "City",
                            "State",
                            "Province",
                            "${place.country}"
                          ];

                          // Filter out unwanted address components
                          addressParts.removeWhere((part) => excludeKeywords
                              .any((keyword) => part.contains(keyword)));

                          address2Controller.text =
                              addressParts.join(', ').trim();
                        } else {
                          address2Controller.text = "";
                        }

                        // Optionally, update the selection of the text in Address Line 1.
                        address1Controller.selection =
                            TextSelection.fromPosition(
                          TextPosition(offset: address1Controller.text.length),
                        );
                      },
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    CustomTextField(
                      controller: address2Controller,
                      heading: "Address Line 2",
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    CustomTextField(
                      controller: cityController,
                      heading: "City",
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
                            heading: "State ",
                            controller: stateController,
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
                            heading: "Zip Code",
                            controller: zipCodeController,
                            hintText: "Type here...",
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Obx(
                    () => Checkbox(
                      visualDensity: VisualDensity.compact,
                      semanticLabel: "Same as event address",
                      checkColor: blackColor,
                      side: const BorderSide(color: whiteColor),
                      value:
                          buildYourEventController.isSameAddressAsEvent.value,
                      onChanged: (value) {
                        setState(() {
                          buildYourEventController.isSameAddressAsEvent.value =
                              value ?? true;
                        });
                      },
                      activeColor: whiteColor,
                    ),
                  ),
                  SizedBox(
                    width: 0.01.w,
                  ),
                  const Expanded(
                    child: CustomText(
                      text: "Use same address as added in event details",
                      textColor: whiteColor,
                      textSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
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
                      buildYourEventController.addSessionPointOfContact(
                          sessionPointOfContact.text,
                          sessionContactPhoneController.text);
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

  void addSessionDialogue() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        poNumberController.clear();
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(
              color: pinkColor,
            ),
          ),
          backgroundColor: blackColor,
          child: Obx(
            () => Container(
              width: double.infinity,
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    const CustomText(
                      text: "Add Session",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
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
                              _selectDateSession(context, true,
                                  createSession: true);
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
                              _selectDateSession(context, false,
                                  createSession: true);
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
                    CustomTextField(
                      focusNode: sessionNameFocusNode,
                      controller: sessionPointOfContact,
                      heading: "Session Point Of Contact",
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLines: 1,
                    ),
                    if (sessionNameFocusNode.hasFocus)
                      Container(
                        decoration: BoxDecoration(
                          color: blackColor,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: pinkColor),
                        ),
                        child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: buildYourEventController
                                .sessionPointOfContactList.length,
                            itemBuilder: (context, index) {
                              final name = buildYourEventController
                                  .sessionPointOfContactList[index]['name'];
                              return GestureDetector(
                                onTap: () {
                                  sessionPointOfContact.text = name;
                                  sessionContactPhoneController.text =
                                      buildYourEventController
                                              .sessionPointOfContactList[index]
                                          ['phone'];
                                  sessionNameFocusNode.unfocus();
                                },
                                child: ListTile(
                                  title: CustomText(
                                    text: name,
                                    textSize: 11,
                                    textColor: whiteColor,
                                  ),
                                ),
                              );
                            }),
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
                      heading: "Meeting Location",
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    if (!buildYourEventController.isSameAddressAsEvent.value)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 1.h,
                          ),
                          Text(
                            "Address Line 1",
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
                            textEditingController: address1Controller,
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
                            getPlaceDetailWithLatLng:
                                (Prediction prediction) async {
                              log("placeDetails$prediction");
                              buildYourEventController.lat.value =
                                  prediction.lat ?? "";
                              buildYourEventController.long.value =
                                  prediction.lng ?? "";
                              List<Placemark> p =
                                  await placemarkFromCoordinates(
                                      double.parse(
                                          buildYourEventController.lat.value),
                                      double.parse(
                                          buildYourEventController.long.value));

                              if (p.isNotEmpty) {
                                Placemark place = p[0];
                                buildYourEventController.place.value = place;
                                cityController.text = place.locality ??
                                    place.administrativeArea ??
                                    "";
                                if (place.country == 'Saudi Arabia') {
                                  cityController.text = 'Riyadh';
                                }
                                String? shortState = await getStateShortName(
                                    prediction.placeId!);

                                stateController.text = shortState ??
                                    place.administrativeArea ??
                                    "";
                                zipCodeController.text = place.postalCode ?? "";
                              }
                            },
                            // itemClick: (Prediction prediction) async {
                            //   address1Controller.text = prediction.description ?? "";
                            //   address1Controller.selection =
                            //       TextSelection.fromPosition(TextPosition(
                            //           offset: (prediction.description ?? "").length));
                            // },
                            itemClick: (Prediction prediction) async {
                              // List<Placemark> p = await placemarkFromCoordinates(
                              //     double.parse(buildYourEventController.lat.value),
                              //     double.parse(buildYourEventController.long.value));
                              Placemark place =
                                  buildYourEventController.place.value;

                              final fullAddress = prediction.description ?? "";
                              final parts = fullAddress.split(',');

                              // Set Address Line 1 to the first part of the address.
                              address1Controller.text =
                                  parts.isNotEmpty ? parts[0].trim() : "";

                              // If there are additional parts, filter out state, county, and city names.
                              if (parts.length > 1) {
                                List<String> addressParts = parts
                                    .sublist(1)
                                    .map((p) => p.trim())
                                    .toList();

                                // List of known state, county, and city names to exclude (You may need to expand this list)
                                List<String> excludeKeywords = [
                                  "County",
                                  "City",
                                  "State",
                                  "Province",
                                  "${place.country}"
                                ];

                                // Filter out unwanted address components
                                addressParts.removeWhere((part) =>
                                    excludeKeywords.any(
                                        (keyword) => part.contains(keyword)));

                                address2Controller.text =
                                    addressParts.join(', ').trim();
                              } else {
                                address2Controller.text = "";
                              }

                              // Optionally, update the selection of the text in Address Line 1.
                              address1Controller.selection =
                                  TextSelection.fromPosition(
                                TextPosition(
                                    offset: address1Controller.text.length),
                              );
                            },
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          CustomTextField(
                            controller: address2Controller,
                            heading: "Address Line 2",
                            hintText: "Type here...",
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          CustomTextField(
                            controller: cityController,
                            heading: "City",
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
                                  heading: "State ",
                                  controller: stateController,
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
                                  heading: "Zip Code",
                                  controller: zipCodeController,
                                  hintText: "Type here...",
                                  textInputType: TextInputType.text,
                                  textInputAction: TextInputAction.done,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Obx(
                          () => Checkbox(
                            visualDensity: VisualDensity.compact,
                            semanticLabel: "Same as event address",
                            checkColor: blackColor,
                            side: const BorderSide(color: whiteColor),
                            value: buildYourEventController
                                .isSameAddressAsEvent.value,
                            onChanged: (value) {
                              setState(() {
                                buildYourEventController
                                    .isSameAddressAsEvent.value = value ?? true;
                              });
                            },
                            activeColor: whiteColor,
                          ),
                        ),
                        SizedBox(
                          width: 0.01.w,
                        ),
                        const Expanded(
                          child: CustomText(
                            text: "Use same address as added in event details",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: CustomButton(
                            onTap: () {
                              hitAddSessionApi(true);
                              buildYourEventController.addSessionPointOfContact(
                                  sessionPointOfContact.text,
                                  sessionContactPhoneController.text);
                            },
                            color: pinkColor,
                            title: 'Add Session',
                            textColor: whiteColor,
                          ),
                        ),
                        SizedBox(
                          width: 1.5.w,
                        ),
                        Flexible(
                          child: CustomButton(
                            onTap: () {
                              Get.back();
                            },
                            color: pinkColor,
                            title: 'Close',
                            textColor: whiteColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();

  bool isCanEditPosition(String userRole, [bool isAddPosition = false]) {
    if (userRole == "superAdmin") {
      return true;
    } else if (userRole == "admin") {
      return isAddPosition;
    } else if (userRole == "coordinator") {
      return isAddPosition;
    }
    return false;
  }

  Future<void> _selectDateSession(BuildContext context, bool fromDate,
      {bool createSession = false}) async {
    // DateTime dateSessionStart;
    // DateTime dateSessionEnd;

    final eventStart = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventStart ?? ""
          : buildYourEventController.eventInfoModel.value.eventStart ?? "",
    );
    final eventEnd = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventEnd ?? ""
          : buildYourEventController.eventInfoModel.value.eventEnd ?? "",
    );
    final DateTime? picked;
    if (createSession) {
      picked = await showDatePicker(
        context: context,
        initialDate: eventStart,
        firstDate: eventStart,
        lastDate: eventEnd,
      );
    } else {
      picked = await showDatePicker(
        context: context,
        initialDate: eventStart,
        firstDate: eventStart,
        lastDate: eventEnd,
      );
    }
    //else {
    //   if (isFromSavedDraft == true) {
    //     dateSessionStart = DateTime.parse(sessionStart ?? "");
    //     dateSessionEnd = DateTime.parse(sessionEnd ?? "");
    //   } else {
    //     dateSessionStart = DateTime.parse(
    //         buildYourEventController.sessionInfoModel.value.sessionStart ??
    //             sessionInfo?.sessionStart ??
    //             "");
    //     dateSessionEnd = DateTime.parse(
    //         buildYourEventController.sessionInfoModel.value.sessionEnd ??
    //             sessionInfo?.sessionEnd ??
    //             "");
    //   }
    //   picked = await showDatePicker(
    //     context: context,
    //     initialDate: dateSessionStart.isBefore(DateTime.now())
    //         ? DateTime.now()
    //         : dateSessionStart,
    //     firstDate: dateSessionStart,
    //     lastDate: dateSessionEnd,
    //   );
    // }

    if (picked != null) {
      // Determine the valid date range for the event
      final DateTime minEventDate =
          eventStart.isBefore(eventEnd) ? eventStart : eventEnd;
      final DateTime maxEventDate =
          eventStart.isBefore(eventEnd) ? eventEnd : eventStart;

      // Check if the selected date is within the event's date range
      if (picked.isBefore(minEventDate) || picked.isAfter(maxEventDate)) {
        CustomWidgets.errorSnackBar(
            content:
                "Session start should be between event start and event end dates");
        return;
      }

      setState(() {
        if (fromDate) {
          selectedDateSession = picked!;
          sessionStartDateController.text = CustomWidgets.formattedStringDate(
            selectedDateSession.toIso8601String(),
          );
        } else {
          selectedDateSessionEnd = picked!;
          sessionEndDateController.text = CustomWidgets.formattedStringDate(
            selectedDateSessionEnd.toIso8601String(),
          );
        }
      });
    }
  }

  hitAddSessionApi([bool isPage3 = false]) async {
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
      if (sessionContactPhoneController.text.replaceAll("-", "").trim().length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (!buildYourEventController.isSameAddressAsEvent.value) {
      if (address1Controller.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }
    // String startDate = DateFormat('yyyy-MM-dd').format(
    //     DateFormat('E MM/dd/yyyy').parse(sessionStartDateController.text.trim()));
    // String endDate = DateFormat('yyyy-MM-dd').format(
    //     DateFormat('E MM/dd/yyyy').parse(sessionEndDateController.text.trim()));
    String startDateInput = sessionStartDateController.text.trim();
    String endDateInput = sessionEndDateController.text.trim();

    String startDate = isDateInFormat(startDateInput)
        ? startDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(startDateInput));

    String endDate = isDateInFormat(endDateInput)
        ? endDateInput // Keep as is if already in E MM/dd/yyyy
        : DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(endDateInput));

    var map = {
      "eventId": eventId ??
          buildYourEventController.eventInfoModel.value.sId ??
          eventInfo?.sId ??
          "",
      "sessionName": sessionNameController.text.trim(),
      "sameLocAsEvent": buildYourEventController.isSameAddressAsEvent.value,
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.replaceAll("-", "").trim(),
      "meetingLocation": sessionCheckInLocation.text.trim(),
      "venue": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venue ??
              eventInfo?.venue
          : sessionCheckInLocation.text ?? "",
      "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueAddressLine1 ??
              eventInfo?.venueAddressLine1
          : address1Controller.text ?? "",
      "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueAddressLine2 ??
              eventInfo?.venueAddressLine2
          : address2Controller.text ?? "",
      "venueCity": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueCity ??
              eventInfo?.venueCity
          : cityController.text ?? "",
      "venueState": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueState ??
              eventInfo?.venueState
          : stateController.text ?? "",
      "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueZipCode ??
              eventInfo?.venueZipCode
          : zipCodeController.text ?? "",
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      // CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (isPage3) {
            Get.back();
            buildYourEventController.sessionInfoModel.value = response.data!;
          } else {
            buildYourEventController.sessionInfoModel.value =
                response.data ?? SessionInfoModel();
          }
          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi();
          SessionInfoModel sessionInfoModel =
              response.data ?? SessionInfoModel();
          Get.find<Storage>().storeSessionInfo(sessionInfoModel);
          buildYourEventController.sessionInfoModel.value = sessionInfoModel;
          buildYourEventController.sessionIndex.value = 2;
          buildYourEventController.selectedPositions.clear();
          scrollController.jumpTo(scrollController.position.minScrollExtent);
          _clearAllDates();
          _clearFields();
          quantityController.clear();
          numberOfHoursController.clear();
          overnight = false;
          buildYourEventController.isPickTimeEnable(true);
          buildYourEventController.isTBDEnable(false);
          timeInController.clear();
          timeEndController.clear();
          buildYourEventController.complexity.value = "None";
          buildYourEventController.attire.value = "";
          numberController.clear();
          hitSessionControllersReset();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitSkipSessionApi({bool isFromDelete = false}) async {
    var eventModal;
    if (isFromSavedDraft == true) {
      eventModal = buildYourEventController.savedEventInfoModel;
    } else {
      eventModal = buildYourEventController.eventInfoModel;
    }
    var map = {
      "eventId": eventId ?? eventModal.value.sId ?? eventInfo.sId ?? "",
      "eventName": eventModal.value.eventName ?? eventInfo.eventName ?? "",
      "isSessionSkipped": true,
      "sameLocAsEvent": buildYourEventController.isSameAddressAsEvent.value,
      "eventStart": eventModal.value.eventStart ?? eventInfo.eventStart ?? "",
      "eventEnd": eventModal.value.eventEnd ?? eventInfo.eventEnd ?? "",
      "venue": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venue ?? eventInfo.venue ?? ""
          : sessionCheckInLocation.text,
      "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venueAddressLine1 ??
              eventInfo.venueAddressLine1 ??
              ""
          : address1Controller.text ?? "",
      "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venueAddressLine2 != null
              ? eventModal.value.venueAddressLine2 ??
                  eventInfo.venueAddressLine2 ??
                  ""
              : address2Controller.text ?? ""
          : "",
      "venueCity": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venueCity ?? eventInfo.venueCity ?? ""
          : cityController.text ?? "",
      "venueState": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venueState ?? eventInfo.venueState ?? ""
          : stateController.text ?? "",
      "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
          ? eventModal.value.venueZipCode ?? eventInfo.venueZipCode ?? ""
          : zipCodeController.text ?? "",
      "firstName": buildYourEventController.contactInfoModel.value.firstName ??
          contactInfo.firstName ??
          "",
      "lastName": buildYourEventController.contactInfoModel.value.lastName ??
          contactInfo.lastName ??
          "",
      "mobile": buildYourEventController.contactInfoModel.value.mobile ??
          contactInfo.mobile ??
          "",
    };

    // log("map $map");

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSkippedSession, map).then((value) async {
      CustomWidgets.hideLoader();
      // Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          await DioClient().patch(
            "${ApiUrls.addSessionIdToEvent}/${response.data?.eventId ?? ""}",
            {"sessionId": response.data?.sId},
          ).then((value) {
            if (value != null) {
              if (value.data["success"] == true) {
                if (buildYourEventController.sessionsList.isEmpty &&
                    isFromDelete) {
                  CustomWidgets.successSnackBar(
                      content:
                          "A new session has been added because no sessions were available.");
                }
              }
            }
          });
          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi();
          SessionInfoModel sessionInfoModel =
              response.data ?? SessionInfoModel();
          Get.find<Storage>().storeSessionInfo(sessionInfoModel);
          buildYourEventController.selectedPositions.clear();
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
                  const Center(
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
              ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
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
                        buildYourEventController.sessionInfoModel.value = model;
                        buildYourEventController.positionDataList.clear();
                        for (SessionPosition position in model.position ?? []) {
                          buildYourEventController.positionDataList
                              .addAll(position.positionData ?? []);
                        }
                        buildYourEventController.sortPositionsByDate();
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
                                  text:
                                      "${model.positionsCount} Positions | ${model.shiftCount} Shifts",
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
                                  "Start from ${CustomWidgets.formattedStringDates(model.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDates(model.sessionEnd ?? '')}",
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
                                    _showDeleteSessionDialog(
                                      model,
                                      index,
                                    );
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
                      sessionCheckInLocation.text = eventInfo?.venue ??
                          buildYourEventController.eventInfoModel.value.venue ??
                          "";
                      buildYourEventController.isSameAddressAsEvent(true);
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

  void _showEditSessionDialog(SessionInfoModel model, [bool isPage3 = false]) {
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
        model.meetingLocation ?? sessionInfo?.meetingLocation ?? "";

    address1EditController.text = model.venueAddressLine1 ?? "";
    address2EditController.text = model.venueAddressLine2 ?? "";
    cityEditController.text = model.venueCity ?? "";
    stateEditController.text = model.venueState ?? "";
    zipCodeEditController.text = model.venueZipCode ?? "";
    poNumberController.text = model.poNumber ?? "";

    buildYourEventController.isSameAddressAsEvent.value =
        model.sameLocAsEvent ?? false;
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);
        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 66.h,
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
                  const Center(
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
                    height: .5.h,
                  ),
                  CustomTextField(
                    controller: poNumberController,
                    heading: "PO Number",
                    focusNode: null,
                    showOptional: true,
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: sessionPointOfContactEditController,
                    heading: "Session Point Of Contact",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                sessionPointOfContactEditController.text = name;
                                sessionContactPhoneEditController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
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
                    heading: "Meeting Location",
                    hintText: "Type here",
                    textInputAction: TextInputAction.done,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Obx(
                    () => !buildYourEventController.isSameAddressAsEvent.value
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Address Line 1",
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
                                textEditingController: address1EditController,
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
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  log("placeDetails$prediction");
                                  buildYourEventController.lat.value =
                                      prediction.lat ?? "";
                                  buildYourEventController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(buildYourEventController
                                              .lat.value),
                                          double.parse(buildYourEventController
                                              .long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];

                                    buildYourEventController.place.value =
                                        place;

                                    cityEditController.text = place.locality ??
                                        place.administrativeArea ??
                                        "";
                                    if (place.country == 'Saudi Arabia') {
                                      cityEditController.text = 'Riyadh';
                                    }
                                    // stateEditController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateEditController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    zipCodeEditController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                itemClick: (Prediction prediction) async {
                                  // List<Placemark> p =
                                  //     await placemarkFromCoordinates(
                                  //         double.parse(
                                  //             buildYourEventController.lat.value),
                                  //         double.parse(buildYourEventController
                                  //             .long.value));
                                  Placemark place =
                                      buildYourEventController.place.value;

                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  address1EditController.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, filter out state, county, and city names.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    // List of known state, county, and city names to exclude (You may need to expand this list)
                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    // Filter out unwanted address components
                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    address2EditController.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    address2EditController.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  address1EditController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset:
                                            address1EditController.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: address2EditController,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: cityEditController,
                                heading: "City",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                heading: "State ",
                                controller: stateEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                width: 1.5.h,
                              ),
                              CustomTextField(
                                heading: "Zip Code",
                                controller: zipCodeEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.done,
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: buildYourEventController
                              .isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              buildYourEventController
                                  .isSameAddressAsEvent.value = value ?? true;
                            });
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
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
                            onTap: () async {
                              hitUpdateSessionApi(model, isPage3);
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
        );
      }),
    );
  }

  void _showDeleteSessionDialog(
    SessionInfoModel model,
    int index, {
    bool isPage3 = false,
  }) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Wrap(
          children: [
            Container(
              width: double.infinity,
              // height: 23.h,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  const CustomText(
                    text: "Delete",
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  const CustomText(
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
                                _showPasswordDialog(model, index,
                                    isPage3: isPage3);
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
          ],
        ),
      ),
    );
  }

  void _showUpdatePositionDialog(PositionInfoDataModel model, int index) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");
    // timeInEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeIn ?? "");
    // timeEndEditController.text =
    //     CustomWidgets.utcToTimezone(model.timeOut ?? "");
    timeInEditController.text = CustomWidgets.utcToTimezone(
        model.timeIn ?? "",
        buildYourEventController.eventInfoModel.value.eventTimezone ??
            eventInfo?.eventTimezone ??
            "");
    timeEndEditController.text = CustomWidgets.utcToTimezone(
        model.timeOut ?? "",
        buildYourEventController.eventInfoModel.value.eventTimezone ??
            eventInfo?.eventTimezone ??
            "");
    quantityEditController.text = (model.quantity ?? 0).toString();
    buildYourEventController.complexityEdit.value = model.complexity ?? "";

    log(model.selectOption ?? "");

    if ((model.selectOption ?? "").contains("NA") ||
        (model.selectOption ?? "").contains("na")) {
      buildYourEventController.radioOptionEdit.value = -1;
    } else if ((model.selectOption ?? "").contains("meal") ||
        (model.selectOption ?? "").contains("Meal")) {
      buildYourEventController.radioOptionEdit.value = 0;
    } else {
      buildYourEventController.radioOptionEdit.value = 1;
    }

    buildYourEventController.attireEdit.value = model.attire ?? "";
    additionalEditCommentController.text = model.additionalComments ?? "";
    buildYourEventController.isOverNightShift.value =
        model.overNightShift ?? false;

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
                    const Center(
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
                          isFromEditPosition: true,
                          items: onboardingController.positionsList,
                          selectedPositionModel:
                              Positions(positionName: model.positionName ?? ""),
                          onChanged: (value) {
                            WidgetsBinding.instance
                                .addPostFrameCallback((_) async {
                              buildYourEventController.selectedPositions.value =
                                  value;
                            });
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                            text: "OverNight",
                            textSize: 12,
                            textColor: whiteColor),
                        Transform.scale(
                          scale: 1.4,
                          child: Obx(
                            () => Checkbox(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              visualDensity: VisualDensity.compact,
                              side: const BorderSide(color: pinkColor),
                              activeColor: pinkColor,
                              checkColor: whiteColor,
                              value: buildYourEventController
                                  .isOverNightShift.value,
                              onChanged: (value) {
                                buildYourEventController
                                    .isOverNightShift.value = value!;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    const CustomText(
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
                                  text: "  Meal Provided",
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
                                // Get.back();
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
      log("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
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

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(positionStartDateEditController.text.trim()));
    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInEditController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndEditController.text.toString());
    String timeIn = CustomWidgets.convertToUtc(
        timeInEditController.text.trim(),
        DateTime.parse(startDate),
        buildYourEventController.eventInfoModel.value.eventTimezone ??
            eventInfo?.eventTimezone ??
            "");
    String timeOut = CustomWidgets.convertToUtc(
        timeEndEditController.text.trim(),
        DateTime.parse(startDate),
        buildYourEventController.eventInfoModel.value.eventTimezone ??
            eventInfo?.eventTimezone ??
            "");

    List positions = [];
    positions.add({
      "id": model.sId ?? "",
      "positionId": model.positionId ?? "",
      "positionName": model.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityEditController.text.trim()),
      "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOptionEdit.value == -1
          ? "NA"
          : buildYourEventController.radioOptionEdit.value == 0
              ? "meal provided"
              : "1 hour walk away",
      "additionalComments": additionalEditCommentController.text.trim(),
      "attire": buildYourEventController.attireEdit.value,
      "overNightShift": buildYourEventController.isOverNightShift.value
    });

    var map = {
      // "id": model.sId ?? "",
      // "positionId": model.positionId ?? "",
      // "positionName": model.positionName ?? "",
      // "startDate": startDate,
      // "timeIn": timeIn,
      // "timeOut": timeOut,
      // "quantity": int.parse(quantityEditController.text.trim()),
      // "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      // "selectOption": buildYourEventController.radioOptionEdit.value == 0
      //     ? "meal provided"
      //     : "1 hour walk away",
      // "additionalComments": additionalEditCommentController.text.trim(),
      // "attire": buildYourEventController.attireEdit.value,
      // "overNightShift": isOverNightShift.value
      "positions": positions,
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updateMultiplePositions}/?sessionId=${buildYourEventController.sessionInfoModel.value.sId}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();

      // Get.back();
      if (value != null) {
        Get.back();

        CustomWidgets.successSnackBar(content: "Position updated");
        model.positionName = model.positionName;
        model.startDate = positionStartDateEditController.text.trim();
        model.timeIn = timeInEditController.text.trim();
        model.timeOut = timeEndEditController.text.trim();
        model.quantity = int.parse(quantityEditController.text.trim());
        model.complexity = buildYourEventController.complexityEdit.value;
        model.selectOption = buildYourEventController.radioOptionEdit.value == 0
            ? "Meal Provided"
            : "1 Hour Walkaway";
        model.additionalComments = additionalEditCommentController.text.trim();
        model.attire = buildYourEventController.attireEdit.value;
        buildYourEventController.positionDataList[index] = model;

        updatePositionDataList(value.data["updatedPositions"]);
        buildYourEventController.sortPositionsByDate();
        buildYourEventController.positionDataList.refresh();
        buildYourEventController.attireEdit.value = "";
        isFromSavedDraft == true
            ? await buildYourEventController.hitGetSessionsApi(
                hideLoader: true, eventsId: eventId)
            : WidgetsBinding.instance.addPostFrameCallback((_) {
                buildYourEventController.hitGetSessionsApi();
                Get.back();
              });
      }
    });
  }

  void _showDeletePositionDialog(PositionInfoDataModel model, int index) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () async {
        CustomWidgets.showLoader();
        var map = {
          "positions": [
            {
              "sessionId":
                  "${buildYourEventController.sessionInfoModel.value.sId}",
              "id": "${model.sId ?? ""}"
            }
          ],
          "anyway": false
        };
        print(buildYourEventController.eventInfoModel.value.sId ??
            eventInfo?.sId ??
            buildYourEventController.eventId.value ??
            "");
        await DioClient()
            .put(
                "${ApiUrls.deleteMultiplePositions}?eventId=${buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId ?? buildYourEventController.eventId.value ?? ""}",
                map)
            .then((value) async {
          Get.back();
          if (value != null) {
            buildYourEventController.positionDataList
                .removeWhere((element) => element.sId == model.sId);
            isFromSavedDraft == true
                ? await buildYourEventController.hitGetSessionsApi(
                    hideLoader: true, eventsId: eventId)
                : await buildYourEventController.hitGetSessionsApi();
            buildYourEventController.positionDataList.refresh();
          }
        });
      },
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
    return Obx(() {
      // WidgetsBinding.instance.addPostFrameCallback((_) {
      //   buildYourEventController.sortPositionsByDate();
      // });
      final groupedPositions = buildYourEventController
          .groupByDate(buildYourEventController.positionDataList);
      List<String> sortedDates = groupedPositions.keys.toList()..sort();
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Center(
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
                                  textSize: 12,
                                ),
                              ],
                            ),
                          ),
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
                // CustomText(
                //   text: "Positions",
                //   fontWeight: FontWeight.w400,
                //   textAlign: TextAlign.center,
                //   textColor: whiteColor,
                //   textSize: 14,
                // ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 2.8.w,
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              // buildYourEventController.isAllPositionEnable.value =
                              //     !buildYourEventController
                              //         .isAllPositionEnable.value;
                              bool newValue = !buildYourEventController
                                  .isAllPositionEnable.value;
                              buildYourEventController
                                  .isAllPositionEnable.value = newValue;

                              // Update all positions
                              if (newValue) {
                                buildYourEventController
                                    .positionsSelectionCreatEvent
                                    .addAll(buildYourEventController
                                        .positionDataList
                                        .where((e) => !buildYourEventController
                                            .positionsSelectionCreatEvent
                                            .contains(e)));
                              } else {
                                buildYourEventController
                                    .positionsSelectionCreatEvent
                                    .clear();
                              }
                            });
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // sortedPositionsDetailsList
                              //             .where((e) => buildYourEventController
                              //                 .positionsSelection
                              //                 .contains(e))
                              //             .isNotEmpty
                              (buildYourEventController
                                      .isAllPositionEnable.value)
                                  ? Image(
                                      image: const AssetImage(
                                          "assets/images/ic_pink_check_box.png"),
                                      height: 2.h,
                                    )
                                  : Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                              SizedBox(
                                width: 2.w,
                              ),
                            ],
                          ),
                        ),
                        const CustomText(
                          text: "Positions",
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 14,
                        ),
                      ],
                    ),
                    if (buildYourEventController.isAllPositionEnable.value ||
                        buildYourEventController.positionDataList
                            .where((e) => buildYourEventController
                                .positionsSelectionCreatEvent
                                .contains(e))
                            .isNotEmpty)
                      Row(
                        children: [
                          ManagePositions(
                            listOfPositions: buildYourEventController
                                    .positionsSelectionCreatEvent
                                as List<PositionInfoDataModel>,
                            listOfSessions:
                                buildYourEventController.sessionsList,
                            // onTap: () {},
                            eventId: eventId ??
                                buildYourEventController
                                    .eventInfoModel.value.sId ??
                                eventInfo?.sId,
                            eventStartDate: eventInfo.eventStart ??
                                buildYourEventController
                                    .eventInfoModel.value.eventStart ??
                                "",
                            eventEndDate: eventInfo.eventEnd ??
                                buildYourEventController
                                    .eventInfoModel.value.eventEnd ??
                                "",

                            isFromSavedDraft: isFromSavedDraft,
                            eventTimeZone: buildYourEventController
                                    .eventInfoModel.value.eventTimezone ??
                                eventInfo?.eventTimezone,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          InkWell(
                            onTap: () async {
                              CustomAlertDialog.showDelayedDeleteDialog(
                                  onTap: () {
                                    // Get.back();
                                    hitDeletePositionApi(
                                        buildYourEventController
                                            .positionsSelectionCreatEvent);
                                  },
                                  title: "Warning",
                                  subTitle:
                                      "Are you sure, you want to delete these selected positions?");
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: whiteColor),
                              child: Image(
                                image: const AssetImage(
                                  "assets/images/ic_delete_admin.png",
                                ),
                                height: 4.0.h,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                SizedBox(
                  height: 0.5.h,
                ),
                buildYourEventController.positionDataList.isEmpty
                    ? const CustomText(
                        text: "No positions added yet",
                        textColor: whiteColor,
                        textSize: 12,
                      )
                    : ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: sortedDates.length,
                        itemBuilder: (context, index) {
                          String currentDate = sortedDates[index];
                          List<PositionInfoDataModel> positions =
                              groupedPositions[currentDate] ?? [];

                          // List<PositionInfoDataModel> positions = groupByDate(
                          //         buildYourEventController
                          //             .positionDataList)[currentDate] ??
                          //     [];
                          PositionInfoDataModel model =
                              buildYourEventController.positionDataList[index];
                          // bool isSelected = buildYourEventController
                          //     .positionsSelectionCreatEvent
                          //     .contains(model);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: CustomWidgets
                                    .formattedStringDateMonthDayYear(
                                        currentDate),
                                textSize: 11,
                                textColor: whiteColor,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              for (var model in positions)
                                Builder(builder: (context) {
                                  // bool isSelected = buildYourEventController
                                  //     .positionsSelectionCreatEvent
                                  //     .contains(model);

                                  return Container(
                                    key: ValueKey(model.positionId),
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: whiteColor),
                                        color: model.isBackupPosition == true
                                            ? highlightedColor.withOpacity(0.5)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Column(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            bool isExpand =
                                                model.isExpand ?? false;
                                            isExpand = !isExpand;
                                            model.isExpand = isExpand;
                                            buildYourEventController
                                                .positionDataList
                                                .refresh();
                                          },
                                          child: Row(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5),
                                                child: InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      // Toggle selection for the specific model
                                                      if (buildYourEventController
                                                          .positionsSelectionCreatEvent
                                                          .contains(model)) {
                                                        buildYourEventController
                                                            .positionsSelectionCreatEvent
                                                            .remove(model);
                                                      } else {
                                                        buildYourEventController
                                                            .positionsSelectionCreatEvent
                                                            .add(model);
                                                      }

                                                      // Update "All Positions" state
                                                      buildYourEventController
                                                          .isAllPositionEnable(
                                                              buildYourEventController
                                                                      .selectedPositions
                                                                      .length ==
                                                                  buildYourEventController
                                                                      .positionDataList
                                                                      .length);
                                                    });
                                                  },
                                                  child: Row(
                                                    children: [
                                                      buildYourEventController
                                                              .positionsSelectionCreatEvent
                                                              .contains(model)
                                                          ? Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_pink_check_box.png"),
                                                              height: 2.h,
                                                            )
                                                          : Container(
                                                              height: 2.h,
                                                              width: 2.h,
                                                              decoration: BoxDecoration(
                                                                  border: Border
                                                                      .all(
                                                                          color:
                                                                              pinkColor),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4)),
                                                            ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                  child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CustomText(
                                                    text:
                                                        "${model.positionName ?? ""}"
                                                        "${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                  ),
                                                  if (model.timeIn == "TBD" ||
                                                      model.timeOut == "TBD")
                                                    CustomText(
                                                      text:
                                                          "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    )
                                                  else
                                                    CustomText(
                                                      text:
                                                          "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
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
                                                            text: "MP/WA: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: model.selectOption ==
                                                                    "meal provided"
                                                                ? "MP"
                                                                : model.selectOption ==
                                                                        "1 hour walk away"
                                                                    ? "WA"
                                                                    : "NA",
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxlines: 1,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          )
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: "Quantity: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                "${model.quantity ?? 0} Seats",
                                                            textColor:
                                                                whiteColor,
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
                                                    angle: (model.isExpand ??
                                                            false)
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
                                                          const CustomText(
                                                            text:
                                                                "Date Start: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateYy(
                                                                    model.startDate ??
                                                                        ""),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        InkWell(
                                                          onTap: () {
                                                            for (Positions position
                                                                in onboardingController
                                                                    .positionsList) {
                                                              if (position
                                                                      .sId ==
                                                                  model
                                                                      .positionId) {
                                                                buildYourEventController
                                                                        .positionData
                                                                        .value =
                                                                    position;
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
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 2.h,
                                                ),
                                                if (model.timeIn == "TBD" ||
                                                    model.timeOut == "TBD")
                                                  Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "TBD: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                        textColor: whiteColor,
                                                        textSize: 8,
                                                      ),
                                                    ],
                                                  )
                                                else
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text: "Time In: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.utcToTimezone(
                                                                  (model.timeIn ??
                                                                      ""),
                                                                  buildYourEventController
                                                                          .eventInfoModel
                                                                          .value
                                                                          .eventTimezone ??
                                                                      eventInfo
                                                                          ?.eventTimezone ??
                                                                      ""),
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text:
                                                                  "Time Out: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.utcToTimezone(
                                                                  (model.timeOut ??
                                                                      ""),
                                                                  buildYourEventController
                                                                          .eventInfoModel
                                                                          .value
                                                                          .eventTimezone ??
                                                                      eventInfo
                                                                          ?.eventTimezone ??
                                                                      ""),
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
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
                                                          const CustomText(
                                                            text:
                                                                "Complexity: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: model
                                                                    .complexity ??
                                                                "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "Attire: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                model.attire ??
                                                                    "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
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
                                                    const CustomText(
                                                      text: "Meal Option: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          model.selectOption ??
                                                              "",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                                    const CustomText(
                                                      text: "Comment: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: model
                                                                .additionalComments ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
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
                                height: 1.5.h,
                              ),
                            ],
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
                          _clearAllDates();
                          quantityController.clear();
                          numberOfHoursController.clear();
                          overnight = false;
                          buildYourEventController.isPickTimeEnable(true);
                          buildYourEventController.isTBDEnable(false);
                          timeInController.clear();
                          timeEndController.clear();
                          buildYourEventController.complexity.value = "None";
                          buildYourEventController.attire.value = "";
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
    });
  }

  Widget customSwitch(bool value, Function(bool) onChanged) {
    return Transform.scale(
      scale: 0.90,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: pinkColor,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        activeTrackColor: whiteColor,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.white,
      ),
    );
  }

  hitUpdateSessionApi(SessionInfoModel model, [bool isPage3 = false]) async {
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
      if (sessionContactPhoneEditController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (buildYourEventController.isSameAddressAsEvent.value == false) {
      // if (address1EditController.text.trim().isEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please enter venue");
      //   return;
      // }
      if (address1EditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sameLocAsEvent": buildYourEventController.isSameAddressAsEvent.value,
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "mobile":
          sessionContactPhoneEditController.text.replaceAll("-", "").trim(),
      "meetingLocation": sessionCheckInLocationEditController.text.trim(),
      "venue": buildYourEventController.eventInfoModel.value.venue ?? "",
      "venueAddressLine1": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueAddressLine1 ??
              eventInfo?.venueAddressLine1
          : address1EditController.text.trim(),
      "venueAddressLine2": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueAddressLine2 ??
              eventInfo?.venueAddressLine2
          : address2EditController.text.trim(),
      "venueCity": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueCity ??
              eventInfo?.venueCity
          : cityEditController.text.trim(),
      "venueState": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueState ??
              eventInfo?.venueState
          : stateEditController.text.trim(),
      "venueZipCode": buildYourEventController.isSameAddressAsEvent.value
          ? buildYourEventController.eventInfoModel.value.venueZipCode ??
              eventInfo?.venueZipCode
          : zipCodeEditController.text.trim(),
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();

          if (isPage3 == true) {
            // Assign the response data to the sessionInfoModel
            buildYourEventController.sessionInfoModel.value =
                response.data ?? SessionInfoModel();
          } else {
            buildYourEventController.sessionInfoModel.value =
                SessionInfoModel();
          }
          await Future.delayed(Durations.medium1);
          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitCloneSessionApi(
      SessionInfoModel model, bool isPage3, bool addPositions) async {
    CustomWidgets.showLoader();
    await DioClient().post(
        "${ApiUrls.cloneSession}?sessionId=${model.sId}&addPositions=$addPositions",
        {}).then((value) async {
      CustomWidgets.hideLoader();

      if (value != null) {
        var originalJson = value.data;

        var modifiedJson = {
          'success': originalJson['success'],
          'message': originalJson['message'],
          'data': originalJson['responseData'],
        };
        var response = SingleResponse<SessionInfoModel>.fromJson(
          modifiedJson,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          CustomWidgets.successSnackBar(content: response.message.toString());

          if (isPage3 == true) {
            // Assign the response data to the sessionInfoModel
            buildYourEventController.sessionInfoModel.value =
                response.data ?? SessionInfoModel();
          } else {
            buildYourEventController.sessionInfoModel.value =
                SessionInfoModel();
          }

          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi();

          int index = buildYourEventController.sessionsList.indexWhere(
              (element) =>
                  element.sId ==
                  buildYourEventController.sessionInfoModel.value.sId);
          if (index != -1) {
            buildYourEventController.sessionInfoModel.value =
                buildYourEventController.sessionsList[index];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  DateTime _parseDateSafe(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) {
      return DateTime.now();
    }
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      debugPrint("Invalid date format: $dateStr");
      return DateTime.now();
    }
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
              CustomButton(
                  onTap: () {
                    buildYourEventController.sessionIndex.value = 1;
                  },
                  color: pinkColor,
                  title: "View Sessions"),
              SizedBox(
                height: 1.5.h,
              ),
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: CustomText(
                            text: "Sessions",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          ),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          trailing: GestureDetector(
                            onTap: () {
                              // Add Logic here
                              _showEditSessionDialog(
                                  buildYourEventController
                                      .sessionInfoModel.value,
                                  true);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: blackColor,
                                  shape: BoxShape.rectangle,
                                  border:
                                      Border.all(color: pinkColor, width: 2),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit.png"),
                                color: pinkColor,
                                height: 2.5.h,
                              ),
                            ),
                          ),
                          title: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: CustomText(
                                  text: buildYourEventController
                                          .sessionInfoModel.value.sessionName ??
                                      "",
                                  fontWeight: FontWeight.w500,
                                  textAlign: TextAlign.justify,
                                  textColor: whiteColor,
                                  textSize: 12,
                                  overflow: TextOverflow.fade,
                                ),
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
                                    "${buildYourEventController.sessionInfoModel.value.positionsCount} Positions - ${buildYourEventController.sessionInfoModel.value.shiftCount} Shifts",
                                textColor: /*isSelected ? whiteColor :*/
                                    pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              )
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const CustomText(
                                    text: "Location: ",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  ),
                                  CustomText(
                                    text: buildYourEventController
                                            .sessionInfoModel.value.venue ??
                                        "NA",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  )
                                ],
                              ),
                              Row(
                                children: [
                                  const CustomText(
                                    text: "Date: ",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 12,
                                  ),
                                  CustomText(
                                    text:
                                        "${CustomWidgets.formattedStringDateTimeWithFormatIOS(buildYourEventController.sessionInfoModel.value.sessionStart ?? "", "E MM/dd/yyyy")} - ${CustomWidgets.formattedStringDateTimeWithFormatIOS(buildYourEventController.sessionInfoModel.value.sessionEnd ?? "", "E MM/dd/yyyy")}",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 10,
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 10),
                            decoration: BoxDecoration(
                              color: blackColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: pinkColor, width: 2),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              // mainAxisSize: MainAxisSize.min,
                              children: [
                                // SizedBox(width: 3.w),
                                _iconButton('assets/images/mi_switch.png',
                                    onTap: () {
                                  // Add Logic here
                                  buildYourEventController.sessionIndex.value =
                                      1;
                                }),
                                // SizedBox(width: 4.w),
                                _iconButton('assets/images/ic_plus.png',
                                    onTap: () {
                                  // Add Logic here
                                  addSessionDialogue();
                                }),
                                // SizedBox(width: 4.w),
                                _iconButton('assets/images/copy-01.png',
                                    onTap: () {
                                  // Add Logic here
                                  RxBool isAddPosition = RxBool(false);
                                  CustomAlertDialog.showAlertDialog(
                                      onTap: () async {
                                        await hitCloneSessionApi(
                                            buildYourEventController
                                                .sessionInfoModel.value,
                                            true,
                                            isAddPosition.value);
                                      },
                                      title: "Alert",
                                      subTitle:
                                          "Are you sure, you want to clone this session?",
                                      btnText: "Clone Session",
                                      additionalWidgets: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 12),
                                          child: Row(children: [
                                            Obx(
                                              () => customSwitch(
                                                  isAddPosition.value, (value) {
                                                isAddPosition.value = value;
                                              }),
                                            ),
                                            const CustomText(
                                              text:
                                                  "Add positions of this session",
                                              textColor: whiteColor,
                                              textSize: 12,
                                              fontWeight: FontWeight.w300,
                                            ),
                                          ]),
                                        ),
                                      ]);
                                }),
                                // SizedBox(width: 4.w),
                                _iconButton('assets/images/delete_icon.png',
                                    isDark: true, onTap: () {
                                  // Add Logic here
                                  int sessionIndex = buildYourEventController
                                      .sessionsList
                                      .indexOf(buildYourEventController
                                          .sessionInfoModel.value);
                                  // log(sessionIndex);
                                  _showDeleteSessionDialog(
                                    buildYourEventController
                                        .sessionInfoModel.value,
                                    sessionIndex,
                                    isPage3: true,
                                  );
                                }),
                                // SizedBox(width: 4.w),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 1.5.h,
                        )
                      ],
                    ),
                  ),
                  // InkWell(
                  //   onTap: () {
                  //     buildYourEventController.sessionIndex.value = 1;
                  //   },
                  //   child: Image(
                  //     image: const AssetImage("assets/images/ic_back.png"),
                  //     height: 4.h,
                  //   ),
                  // ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                width: double.infinity,
                child: CustomSearchableDropdown(
                  showAddPosition: isCanEditPosition(
                      userModel!.userRole!, userModel!.canPositionEdit!),
                  items: onboardingController.positionsList,
                  onChanged: (value) {
                    buildYourEventController.selectedPositions.value = value;
                  },
                ),
              ),
              SizedBox(
                height: 0.8.h,
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.start,
              //   children: [
              //     Transform.scale(
              //       scale: 1.2,
              //       child: Checkbox(
              //           shape: RoundedRectangleBorder(
              //               borderRadius: BorderRadius.circular(5)),
              //           visualDensity: VisualDensity.compact,
              //           side: const BorderSide(color: pinkColor),
              //           activeColor: pinkColor,
              //           checkColor: whiteColor,
              //           value:
              //               buildYourEventController.addAllDatesofSession.value,
              //           onChanged: (value) {
              //             buildYourEventController.addAllDatesofSession.value =
              //                 value ?? false;
              //             if (value != true) {
              //               _clearFields();
              //             } else {
              //               _clearFields();
              //             }
              //           }),
              //     ),
              //     CustomText(
              //       text: "Add positions for each date of the session.",
              //       textColor: whiteColor,
              //       textSize: 10,
              //     )
              //   ],
              // ),
              // SizedBox(
              //   height: 1.h,
              // ),
              // if (buildYourEventController.addAllDatesofSession.value)
              //   CustomText(
              //     text: "All session dates:",
              //     textSize: 11,
              //     textColor: whiteColor,
              //   ),
              // if (buildYourEventController.addAllDatesofSession.value)
              //   CustomText(
              //     text:
              //         "Date ${CustomWidgets.formattedStringDateYy(buildYourEventController.sessionInfoModel.value.sessionStart ?? sessionInfo?.sessionStart ?? "")} - ${CustomWidgets.formattedStringDateYy(buildYourEventController.sessionInfoModel.value.sessionEnd ?? sessionInfo?.sessionEnd ?? "")}",
              //     textSize: 11,
              //     textColor: whiteColor,
              //   ),
              // if (buildYourEventController.addAllDatesofSession.value)
              //   SizedBox(
              //     height: 1.h,
              //   ),

              Container(
                decoration: BoxDecoration(
                    border: Border.all(width: 1, color: pinkColor),
                    // color: whiteColor.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8)),
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(width: 1, color: pinkColor),
                      color: blackColor,
                      borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        color: blackColor,
                        child: CustomCalendarDropdown(
                          initialDate: _parseDateSafe(
                            buildYourEventController
                                    .sessionInfoModel.value.sessionStart ??
                                sessionInfo?.sessionStart ??
                                eventInfo?.eventStart ??
                                buildYourEventController
                                    .eventInfoModel.value.eventStart,
                          ),
                          showRange: buildYourEventController
                              .addAllDatesofSession.value,
                          sessionStartDate: _parseDateSafe(
                              buildYourEventController
                                      .sessionInfoModel.value.sessionStart ??
                                  sessionInfo?.sessionStart ??
                                  ""), // Pass session start date
                          sessionEndDate: _parseDateSafe(
                              buildYourEventController
                                      .sessionInfoModel.value.sessionEnd ??
                                  sessionInfo?.sessionStart ??
                                  ""), // Pass session end date
                          onDatesSelected: _handleCalendarDates,
                          additionalWidget: Column(
                            children: [
                              if (buildYourEventController
                                  .isCalendarVisible.value)
                                if (buildYourEventController
                                    .selectedDates.isNotEmpty)
                                  Obx(() => buildYourEventController
                                          .isCalendarVisible.value
                                      ? SizedBox(
                                          width: double.infinity,
                                          child: Wrap(
                                            spacing: 2.0,
                                            runSpacing: 8.0,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.start,
                                            children: buildYourEventController
                                                .selectedDates
                                                .map((date) {
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 4),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                        0xFFD175B6), // Pink background (#D175B6)
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15.5), // Rounded corners
                                                    border: Border.all(
                                                      color: Colors
                                                          .white, // White border
                                                      width: 1, // Border width
                                                    ),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        CustomText(
                                                          text: buildYourEventController
                                                              .getFormattedDate(
                                                                  date),
                                                          textColor: Colors
                                                              .white, // White text
                                                          textSize: 9.5,
                                                        ),
                                                        const SizedBox(
                                                            width:
                                                                8), // Space between text and icon
                                                        GestureDetector(
                                                          onTap: () {
                                                            buildYourEventController.removeDate(
                                                                date,
                                                                sessionStart: buildYourEventController
                                                                        .sessionInfoModel
                                                                        .value
                                                                        .sessionStart ??
                                                                    sessionInfo
                                                                        ?.sessionStart ??
                                                                    "",
                                                                sessionEnd: buildYourEventController
                                                                        .sessionInfoModel
                                                                        .value
                                                                        .sessionEnd ??
                                                                    sessionInfo
                                                                        ?.sessionStart ??
                                                                    "");
                                                            buildYourEventController
                                                                .selectedDates
                                                                .refresh();
                                                            if (buildYourEventController
                                                                .selectedDates
                                                                .isEmpty) {
                                                              quantityController
                                                                  .clear();
                                                            }
                                                            _fieldsList.removeWhere(
                                                                (field) =>
                                                                    field[
                                                                        'date'] ==
                                                                    date);
                                                          },
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                                border: Border.all(
                                                                    color:
                                                                        whiteColor),
                                                                shape: BoxShape
                                                                    .circle),
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(2),
                                                            child: const Icon(
                                                              fill: 0.5,

                                                              Icons
                                                                  .close_sharp, // Close icon
                                                              color: Colors
                                                                  .white, // White icon
                                                              size:
                                                                  12, // Icon size
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        )
                                      : const SizedBox.shrink()),
                            ],
                          ),
                        ),
                      ),
                      if (buildYourEventController.isCalendarVisible.value)
                        // if (buildYourEventController.selectedDates.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                              border: Border(
                            top: BorderSide(color: pinkColor),
                          )),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (buildYourEventController
                                  .isCalendarVisible.value)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Transform.scale(
                                      scale: 1.4,
                                      child: Checkbox(
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          visualDensity: VisualDensity.compact,
                                          side: const BorderSide(
                                              color: pinkColor),
                                          activeColor: pinkColor,
                                          checkColor: whiteColor,
                                          value: buildYourEventController
                                              .addAllDatesofSession.value,
                                          onChanged: (value) {
                                            setState(() {
                                              // Update the checkbox state
                                              buildYourEventController
                                                  .addAllDatesofSession
                                                  .value = value ?? false;

                                              if (value == true) {
                                                // Set showRange to true and select all dates in the session range
                                                // session start date
                                                DateTime sessionstart =
                                                    DateTime.parse(
                                                        buildYourEventController
                                                                .sessionInfoModel
                                                                .value
                                                                .sessionStart ??
                                                            sessionInfo
                                                                ?.sessionStart ??
                                                            "");
                                                // session end date
                                                DateTime sessionend =
                                                    DateTime.parse(
                                                        buildYourEventController
                                                                .sessionInfoModel
                                                                .value
                                                                .sessionEnd ??
                                                            sessionInfo
                                                                ?.sessionEnd ??
                                                            "");
                                                buildYourEventController
                                                    .showRange = true;
                                                _selectAllDatesInSession(
                                                    sessionstart, sessionend);
                                                // timeEndController.clear();
                                                // timeInController.clear();
                                                // quantityController.clear();
                                                // numberOfHoursController.clear();
                                                // overnight = false;

                                                // _clearFields();
                                              } else {
                                                // Set showRange to false and clear all selected dates
                                                buildYourEventController
                                                    .showRange = false;
                                                _clearAllDates();

                                                _clearFields();
                                              }
                                            });
                                            // if (value != true) {
                                            //   _clearFields();
                                            // } else {
                                            //   _clearFields();
                                            // }
                                          }),
                                    ),
                                    const CustomText(
                                      text:
                                          "Add positions for each date of the session.",
                                      textColor: whiteColor,
                                      textSize: 10,
                                    )
                                  ],
                                ),
                              if (buildYourEventController
                                  .selectedDates.isNotEmpty)
                                if (buildYourEventController
                                    .isPickTimeEnable.value)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            // Handle Time Picker
                                            _selectTime(context, true, 0, false,
                                                isFromCaledarPick: true);
                                          },
                                          child: CustomTextField(
                                            controller:
                                                timeInController, //field['timeInController'],
                                            enabled: false,
                                            heading: "Time In",
                                            suffixHeadingWidget: TextButton(
                                              onPressed: () {
                                                buildYourEventController
                                                    .isPickTimeEnable(false);
                                                buildYourEventController
                                                    .isTBDEnable(true);
                                                timeInController.text = "";
                                                timeEndController.text = "";
                                                _fieldsList
                                                    .asMap()
                                                    .forEach((index, _) {
                                                  togglePickTimeTBD(index,
                                                      isFromCaledarPick: true);
                                                });
                                              },
                                              //togglePickTimeTBD(index),
                                              child: const CustomText(
                                                text: "TBD?",
                                                textColor: pinkColor,
                                                fontWeight: FontWeight.w600,
                                                textSize: 11,
                                              ),
                                            ),
                                            hintText: "Select Time",
                                            suffixIcon:
                                                "assets/images/ic_white_clock.png",
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 3.w),
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            // Handle Time Picker
                                            _selectTime(
                                                context, false, 0, false,
                                                isFromCaledarPick: true);
                                          },
                                          child: CustomTextField(
                                            controller:
                                                timeEndController, //field['timeEndController'],
                                            heading: "Time End",
                                            suffixHeadingWidget:
                                                const TextButton(
                                              onPressed: null,
                                              child: CustomText(
                                                text: "",
                                                textSize: 11,
                                              ),
                                            ),
                                            enabled: false,
                                            hintText: "Select Time",
                                            suffixIcon:
                                                "assets/images/ic_white_clock.png",
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                else if (buildYourEventController
                                    .isTBDEnable.value) //showTBD
                                  Row(
                                    children: [
                                      Expanded(
                                          child: CustomTextField(
                                        controller:
                                            numberOfHoursController, //field['numberOfHoursController'],
                                        onChanged: (value) {
                                          for (var field in _fieldsList) {
                                            field['numberOfHoursController']
                                                .text = value;
                                          }
                                          return value;
                                        },
                                        enabled: true,
                                        heading: "No of Hours ",
                                        suffixHeadingWidget: TextButton(
                                          onPressed: () {
                                            buildYourEventController
                                                .isPickTimeEnable(true);
                                            buildYourEventController
                                                .isTBDEnable(false);
                                            numberOfHoursController.text = "";

                                            _fieldsList
                                                .asMap()
                                                .forEach((index, _) {
                                              togglePickTimeTBD(index,
                                                  isFromCaledarPick: true);
                                            });
                                          },
                                          // togglePickTimeTBD(index),
                                          child: const CustomText(
                                            text: "PickTime?",
                                            textColor: pinkColor,
                                            fontWeight: FontWeight.w600,
                                            textSize: 11,
                                          ),
                                        ),
                                        hintText: "10",
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly
                                        ],
                                        // suffixIcon: "assets/images/ic_white_clock.png",
                                      )),
                                      SizedBox(
                                        width: 3.w,
                                      ),
                                    ],
                                  ),
                              if (buildYourEventController
                                  .selectedDates.isNotEmpty)
                                IntrinsicHeight(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: CustomTextField(
                                          controller: quantityController,
                                          heading: "Quantity",
                                          onChanged: (value) {
                                            for (var field in _fieldsList) {
                                              field['quantityController'].text =
                                                  value;
                                            }
                                            return value;
                                          },
                                          textInputType: TextInputType.number,
                                          hintText: "0",
                                        ),
                                      ),
                                      SizedBox(
                                        width: 3.w,
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: Row(
                                            children: [
                                              Transform.scale(
                                                scale: 1.6,
                                                alignment: Alignment.center,
                                                child: Checkbox(
                                                  materialTapTargetSize:
                                                      MaterialTapTargetSize
                                                          .padded,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  side: const BorderSide(
                                                      color: pinkColor),
                                                  activeColor: pinkColor,
                                                  checkColor: whiteColor,
                                                  value:
                                                      overnight, // Use observable value if needed
                                                  onChanged: (value) {
                                                    if (value != null) {
                                                      for (var field
                                                          in _fieldsList) {
                                                        field['isOvernight']
                                                            .value = value;
                                                      }
                                                      overnight = value;
                                                      setState(() {});
                                                    }
                                                  },
                                                ),
                                              ),
                                              const CustomText(
                                                text: "OverNight",
                                                textSize: 12,
                                                textColor: whiteColor,
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: _fieldsList.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: _buildField(index),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              if (_additionalEntriesList.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "Additional entries:",
                      textSize: 11,
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: _additionalEntriesList.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: BuildAdditionalFieldWidget(
                          index: index,
                          additionalFieldList: _additionalEntriesList,
                          selectTime: _selectTime,
                          selectDatePosition: _selectAdditionalDatePosition,
                          addNewAdditionalField: _addNewAdditionalField,
                        ),
                      ),
                    ),
                  ],
                ),

              // From Here to Below
              // Row(
              //   children: [
              //     Expanded(
              //       child: InkWell(
              //         onTap: () {
              //           _selectDatePosition(context, true);
              //         },
              //         child: CustomTextField(
              //           heading: "Start Date  ",
              //           controller: positionStartDateController,
              //           hintText: "Type here...",
              //           suffixIcon: 'assets/images/ic_calender.png',
              //           textInputType: TextInputType.text,
              //           textInputAction: TextInputAction.next,
              //           enabled: false,
              //         ),
              //       ),
              //     ),
              //     SizedBox(
              //       width: 3.w,
              //     ),
              //     Expanded(
              //         child: CustomTextField(
              //       controller: quantityController,
              //       heading: "Quantity",
              //       textInputType: TextInputType.number,
              //       hintText: "0",
              //     )),
              //   ],
              // ),
              // SizedBox(
              //   height: 0.9.h,
              // ),
              // Row(
              //   children: [
              //     Expanded(
              //         child: InkWell(
              //       onTap: () {
              //         _selectTime(context, true);
              //       },
              //       child: CustomTextField(
              //           controller: timeInController,
              //           enabled: false,
              //           heading: "Time In ",
              //           hintText: "Select Time",
              //           suffixIcon: "assets/images/ic_white_clock.png"),
              //     )),
              //     SizedBox(
              //       width: 3.w,
              //     ),
              //     Expanded(
              //         child: InkWell(
              //       onTap: () {
              //         _selectTime(context, false);
              //       },
              //       child: CustomTextField(
              //           controller: timeEndController,
              //           heading: "Time End ",
              //           enabled: false,
              //           hintText: "Select Time",
              //           suffixIcon: "assets/images/ic_white_clock.png"),
              //     )),
              //   ],
              // ),
              // SizedBox(
              //   height: 0.9.h,
              // ),
              // Row(
              //   crossAxisAlignment: CrossAxisAlignment.center,
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     // SizedBox(
              //     //   width: 3.w,
              //     // ),
              //     Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         CustomText(
              //             text: "OverNight",
              //             textSize: 12,
              //             textColor: whiteColor),
              //         Transform.scale(
              //           scale: 1.2,
              //           child: Checkbox(
              //               shape: RoundedRectangleBorder(
              //                   borderRadius: BorderRadius.circular(5)),
              //               visualDensity: VisualDensity.compact,
              //               side: BorderSide(color: pinkColor),
              //               activeColor: pinkColor,
              //               checkColor: whiteColor,
              //               value: buildYourEventController.isOverNight.value,
              //               onChanged: (value) {
              //                 buildYourEventController.isOverNight.value =
              //                     value ?? false;
              //               }),
              //         ),
              //       ],
              //     ),
              //     Row(
              //       children: [
              //         InkWell(
              //           onTap: () {
              //             // _showDeleteSessionDialog(model, index);
              //           },
              //           child: Image(
              //             image:
              //                 const AssetImage("assets/images/ic_square.png"),
              //             height: 5.2.h,
              //           ),
              //         ),
              //         SizedBox(
              //           width: 3.w,
              //         ),
              //         InkWell(
              //           onTap: () {
              //             // _showDeleteSessionDialog(model, index);
              //           },
              //           child: Image(
              //             image: const AssetImage(
              //                 "assets/images/ic_delete_admin.png"),
              //             height: 5.2.h,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ],
              // ),

              //till here we need to make Dynamic
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  // Expanded(
                  //     child: CustomTextField(
                  //   controller: quantityController,
                  //   heading: "Quantity",
                  //   textInputType: TextInputType.number,
                  //   hintText: "0",
                  // )),
                  // SizedBox(
                  //   width: 3.w,
                  // ),

                  Obx(() =>
                      buildYourEventController.selectedPositions.isNotEmpty
                          ? //if ()
                          Expanded(
                              child: TextButton(
                                onPressed: () {
                                  _showManagePositionsDialog(context);
                                },
                                child: const CustomText(
                                  underline: true,
                                  text: "Manage Positions In Depth", //in Depth
                                  textColor: pinkColor,
                                  textSize: 13,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : const SizedBox.shrink())
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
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
                        _fieldsList.asMap().forEach((index, field) {
                          field['mealOption'] =
                              buildYourEventController.radioOption.value;
                        });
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
                            text: "  Meal Provided",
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
                        _fieldsList.asMap().forEach((index, field) {
                          field['mealOption'] =
                              buildYourEventController.radioOption.value;
                        });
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
                items: const ["None", "Low", "Medium", "High"],
                onChanged: (value) {
                  buildYourEventController.complexity.value = value ?? "";
                  _fieldsList.asMap().forEach((index, field) {
                    field['complexity'] = value;
                  });
                },
                heading: "Complexity",
                selectedValue: buildYourEventController.complexity.value,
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
                  _fieldsList.asMap().forEach((index, field) {
                    field['attire'] = value;
                  });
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
                onChanged: (value) {
                  _fieldsList.asMap().forEach((index, field) {
                    field['comments'] = value;
                  });
                  return value;
                },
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
                                  hitAddPositionApi(_fieldsList,
                                      additionalEntries:
                                          _additionalEntriesList);
                                },
                                child: const CustomText(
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

  void _addNewField({Map<String, dynamic>? fieldData, DateTime? date}) {
    setState(() {
      DateTime fieldDate = date ?? DateTime.now();

      // Check if date is already in the list to avoid duplicates
      bool alreadyExists =
          _fieldsList.any((field) => field['date'] == fieldDate);
      if (alreadyExists) return;
      // Capture current values from main controllers and state
      String currentTimeIn = timeInController.text;
      String currentTimeEnd = timeEndController.text;
      String currentQuantity = quantityController.text;
      String currentNumberOfHours = numberOfHoursController.text;
      bool currentOvernight = overnight; // Your main checkbox state

      _fieldsList.add({
        'date': fieldDate,
        'startDateController': TextEditingController(
          text: fieldData?['startDateController']?.text ??
              CustomWidgets.formattedStringDateYy(fieldDate.toIso8601String()),
        ),
        'quantityController': TextEditingController(
          text: fieldData?['quantityController']?.text ?? currentQuantity,
        ),
        'timeInController': TextEditingController(
          text: fieldData?['timeInController']?.text ?? currentTimeIn,
        ),
        'numberOfHoursController': TextEditingController(
          text: fieldData?['numberOfHoursController']?.text ??
              currentNumberOfHours,
        ),
        'timeEndController': TextEditingController(
          text: fieldData?['timeEndController']?.text ?? currentTimeEnd,
        ),
        'isOvernight':
            RxBool(fieldData?['isOvernight']?.value ?? currentOvernight),
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": additionalCommentController.text,
        "mealOption": buildYourEventController.radioOption.value,
      });

      int currentIndex = _fieldsList.length - 1;

      // Inherit time mode state from main UI
      if (fieldData == null) {
        buildYourEventController.isPickTimeEnables1
            .add(buildYourEventController.isPickTimeEnable.value);
        buildYourEventController.isTBDEnables1
            .add(buildYourEventController.isTBDEnable.value);
      } else {
        // Copy from previous field if duplicating
        bool previousPickTimeEnable =
            buildYourEventController.isPickTimeEnables1[currentIndex - 1];
        bool previousTBDEnable =
            buildYourEventController.isTBDEnables1[currentIndex - 1];

        buildYourEventController.isPickTimeEnables1.add(previousPickTimeEnable);
        buildYourEventController.isTBDEnables1.add(previousTBDEnable);
      }

      buildYourEventController.isPickTimeEnables1.refresh();
      buildYourEventController.isTBDEnables1.refresh();
    });
  }

  void _deleteField(int index) {
    setState(() {
      // Get the date of the field being deleted
      final deletedDate = _fieldsList[index]['date'];

      // Remove the corresponding date from selectedDates
      buildYourEventController.selectedDates.remove(deletedDate);

      // Remove the field from _fieldsList
      _fieldsList.removeAt(index);
      buildYourEventController.isPickTimeEnables1.removeAt(index);
      buildYourEventController.isTBDEnables1.removeAt(index);

      if (_fieldsList.isEmpty) {
        _addNewField(); // Add a default field if the list is empty
      }
      // Refresh the UI or notify listeners
      buildYourEventController.selectedDates.refresh();
    });
  }

  void _removePositionField(int index) {
    setState(() {
      _positionsList.removeAt(index);
      buildYourEventController.isTBDEnables.removeAt(index);
      buildYourEventController.isPickTimeEnables.removeAt(index);
      // if (_fieldsList.isEmpty) {
      //   _addNewField(); // Add a default field if the list is empty
      // }
    });
  }

  void _clearFields() {
    setState(() {
      for (var field in _fieldsList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      _fieldsList.clear(); // Optionally clear the entire list if needed
      buildYourEventController.isPickTimeEnables1.clear();
      buildYourEventController.isTBDEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();
      buildYourEventController.isTBDEnables.clear();
      buildYourEventController.isPickTimeEnables.clear();
      timeEndController.clear();
      timeInController.clear();
      quantityController.clear();
      numberOfHoursController.clear();

      // New added
      // buildYourEventController.complexity.value = "";
      // buildYourEventController.attire.value = "";
      // additionalCommentController.clear();

      for (var field in _additionalEntriesList) {
        field['startDateController']?.clear();
        field['quantityController']?.clear();
        field['numberOfHoursController']?.clear();
        field['timeInController']?.clear();
        field['timeEndController']?.clear();
      }
      _additionalEntriesList.clear();
      buildYourEventController.isAdditionalPickTimeEnables1.clear();
      buildYourEventController.isAdditionalTBDEnables1.clear();
      // _additionalEntriesList();
      // _addNewField(); // Add a default field
    });
  }

  void toggleTBD(int index) {
    buildYourEventController.isTBDEnables[index] =
        !buildYourEventController.isTBDEnables[index];

    buildYourEventController.isPickTimeEnables[index] =
        !buildYourEventController.isPickTimeEnables[index];
    _positionsList[index]['isPickTime'].value =
        buildYourEventController.isPickTimeEnables[index];
    _positionsList[index]['isTBD'].value =
        buildYourEventController.isTBDEnables[index];
  }

  void togglePickTimeTBD(int index, {bool isFromCaledarPick = false}) {
    buildYourEventController.isTBDEnables1[index] =
        !buildYourEventController.isTBDEnables1[index];
    buildYourEventController.isPickTimeEnables1[index] =
        !buildYourEventController.isPickTimeEnables1[index];
    if (isFromCaledarPick) {
      if (buildYourEventController.isTBDEnables1[index]) {
        // Clear Time In and Time End for all fields
        for (var field in _fieldsList) {
          field['timeInController'].clear();
          field['timeEndController'].clear();
        }
      } else {
        // Clear Number of Hours for all fields
        for (var field in _fieldsList) {
          field['numberOfHoursController'].clear();
        }
      }
    }
    if (buildYourEventController.isTBDEnables1[index]) {
      _fieldsList[index]['timeInController'].text = "";
      _fieldsList[index]['timeEndController'].text = "";
    } else {
      _fieldsList[index]['numberOfHoursController'].text = "";
    }
  }

  // List<String> getSessionDates() {
  //   List<String> sessionDates = [];
  //   DateTime startDate = DateTime.parse(
  //       buildYourEventController.sessionInfoModel.value.sessionStart!);
  //   DateTime endDate = DateTime.parse(
  //       buildYourEventController.sessionInfoModel.value.sessionEnd!);

  //   for (DateTime date = startDate;
  //       date.isBefore(endDate) || date.isAtSameMomentAs(endDate);
  //       date = date.add(Duration(days: 1))) {
  //     sessionDates.add(DateFormat('yyyy-MM-dd').format(date));
  //   }

  //   return sessionDates;
  // }

  void _addNewAdditionalField({Map<String, dynamic>? fieldData}) {
    setState(() {
      // Add a new entry to the list with fresh/default values
      _additionalEntriesList.add({
        'startDateController': TextEditingController(
            text: fieldData?['startDateController']?.text ?? ""),
        'quantityController': TextEditingController(
            text: fieldData?['quantityController']?.text ?? ""),
        'timeInController': TextEditingController(
            text: fieldData?['timeInController']?.text ?? ""),
        'numberOfHoursController': TextEditingController(
            text: fieldData?['numberOfHoursController']?.text ?? ""),
        'timeEndController': TextEditingController(
            text: fieldData?['timeEndController']?.text ?? ""),
        'isOvernight': RxBool(fieldData?['isOvernight']?.value ?? false),
        "mealOption": buildYourEventController.radioOption.value,
        "complexity": buildYourEventController.complexity.value,
        "attire": buildYourEventController.attire.value,
        "Comments": additionalCommentController.text
      });
      int currentIndex = _additionalEntriesList.length - 1;

      if (fieldData != null) {
        // Copy previous field values for PickTime and TBD
        bool previousPickTimeEnable = buildYourEventController
            .isAdditionalPickTimeEnables1[currentIndex - 1];
        bool previousTBDEnable =
            buildYourEventController.isAdditionalTBDEnables1[currentIndex - 1];

        buildYourEventController.isAdditionalPickTimeEnables1
            .add(previousPickTimeEnable);
        buildYourEventController.isAdditionalTBDEnables1.add(previousTBDEnable);
      } else {
        // Default values when adding a new field
        buildYourEventController.isAdditionalPickTimeEnables1.add(true);
        buildYourEventController.isAdditionalTBDEnables1.add(false);
      }

      buildYourEventController.isAdditionalPickTimeEnables1.refresh();
      buildYourEventController.isAdditionalTBDEnables1.refresh();
    });
  }

  Widget _buildField(int index) {
    final field = _fieldsList[index];
    return Obx(() {
      final showPickTime =
          buildYourEventController.isPickTimeEnables1.length > index &&
              buildYourEventController.isPickTimeEnables1[index];

      final showTBD = buildYourEventController.isTBDEnables1.length > index &&
          buildYourEventController.isTBDEnables1[index];

      return Container(
        decoration: BoxDecoration(
            border: Border.all(width: 1.5, color: pinkColor),
            borderRadius: BorderRadius.circular(8),
            color: blackColor),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // if (!buildYourEventController.addAllDatesofSession.value)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      // Handle Date Picker
                      _selectDatePosition(context, true, index, false);
                    },
                    child: CustomTextField(
                      heading: "Start Date",
                      controller: field['startDateController'],
                      hintText: "Type here...",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ),
                // if (!buildYourEventController.addAllDatesofSession.value)
                SizedBox(width: 3.w),
                Expanded(
                  child: CustomTextField(
                    controller: field['quantityController'],
                    heading: "Quantity",
                    textInputType: TextInputType.number,
                    hintText: "0",
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.8.h),
            // if (showPickTime)
            //   TextButton(
            //     onPressed: () => togglePickTimeTBD(index),
            //     child: CustomText(
            //       text: "TBD?",
            //       textColor: pinkColor,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   )
            // else if (showTBD)
            //   TextButton(
            //       onPressed: () => togglePickTimeTBD(index),
            //       child: CustomText(
            //         text: "PickTime?",
            //         textColor: pinkColor,
            //         fontWeight: FontWeight.w600,
            //       )),
            if (showPickTime)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // Handle Time Picker
                        _selectTime(context, true, index, false);
                      },
                      child: CustomTextField(
                        controller: field['timeInController'],
                        enabled: false,
                        heading: "Time In",
                        suffixHeadingWidget: TextButton(
                          onPressed: () => togglePickTimeTBD(index),
                          child: const CustomText(
                            text: "TBD?",
                            textColor: pinkColor,
                            fontWeight: FontWeight.w600,
                            textSize: 11,
                          ),
                        ),
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        // Handle Time Picker
                        _selectTime(context, false, index, false);
                      },
                      child: CustomTextField(
                        controller: field['timeEndController'],
                        heading: "Time End",
                        suffixHeadingWidget: const TextButton(
                          onPressed: null,
                          child: CustomText(
                            text: "",
                            textSize: 11,
                          ),
                        ),
                        enabled: false,
                        hintText: "Select Time",
                        suffixIcon: "assets/images/ic_white_clock.png",
                      ),
                    ),
                  ),
                ],
              )
            else if (showTBD)
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                    controller: field['numberOfHoursController'],
                    enabled: true,
                    heading: "No of Hours ",
                    suffixHeadingWidget: TextButton(
                      onPressed: () => togglePickTimeTBD(index),
                      child: const CustomText(
                        text: "PickTime?",
                        textColor: pinkColor,
                        fontWeight: FontWeight.w600,
                        textSize: 11,
                      ),
                    ),
                    hintText: "10",
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    // suffixIcon: "assets/images/ic_white_clock.png",
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                ],
              ),
            SizedBox(height: 0.8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                        text: "OverNight", textSize: 12, textColor: whiteColor),
                    Transform.scale(
                      scale: 1.4,
                      child: Obx(
                        () => Checkbox(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
                          visualDensity: VisualDensity.compact,
                          side: const BorderSide(color: pinkColor),
                          activeColor: pinkColor,
                          checkColor: whiteColor,
                          value: field["isOvernight"].value,
                          onChanged: (value) {
                            field['isOvernight'].value = value!;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                !buildYourEventController.addAllDatesofSession.value
                    ? Row(
                        children: [
                          //Copy Button
                          InkWell(
                            onTap: () {
                              // _showDeleteSessionDialog(model, index);
                              // _addNewField();
                              _addNewField(fieldData: _fieldsList[index]);
                            },
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_square.png"),
                              height: 5.2.h,
                            ),
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          if (_fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                _deleteField(index);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      )
                    : Row(
                        children: [
                          //Copy Button
                          if (index == _fieldsList.length - 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                // _addNewField();
                                _addNewAdditionalField();
                              },
                              child: Container(
                                  height: 5.2.h,
                                  width: 11.w,
                                  decoration: BoxDecoration(
                                      color: whiteColor,
                                      borderRadius: BorderRadius.circular(8)),
                                  child: const Center(
                                      child: Icon(
                                    Icons.add,
                                    color: pinkColor,
                                    size: 30,
                                  ))),
                            ),
                          SizedBox(
                            width: 3.w,
                          ),
                          if (_fieldsList.length > 1)
                            InkWell(
                              onTap: () {
                                // _showDeleteSessionDialog(model, index);
                                _deleteField(index);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 5.2.h,
                              ),
                            ),
                        ],
                      )
              ],
            ),
          ],
        ),
      );
    });
  }

  // Add these variables in your controller
  RxList<int> selectedPositions = <int>[].obs;
  RxBool allSelected = false.obs;
  // Add these in your controller
  final RxString selectedPositionFilter = ''.obs; //All
  final RxString selectedDateFilter = ''.obs; //All
  // In BuildYourEventController
  final searchQuery = RxString('');
  // Add this when initially loading positions
  void loadPositions() {
    // Sort by date initially
    _sortPositionsByDate();
  }

  void _sortPositionsByDate() {
    final sorted = _positionsList.toList()
      ..sort((a, b) => a['date'].compareTo(b['date']));
    _positionsList.assignAll(sorted);
  }

  RxList<Map<String, dynamic>> copiedPositions = <Map<String, dynamic>>[].obs;

  DataColumn _buildHeadingCell(String title) {
    return DataColumn(
      label: CustomText(
        text: title,
        textColor: whiteColor,
        textSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  bool _arePositionsSequential() {
    if (selectedPositions.isEmpty) return false;

    final sorted = List<int>.from(selectedPositions)..sort();

    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] != sorted[i - 1] + 1) {
        return false;
      }
    }
    return true;
  }

  void _showCopyContextMenu(BuildContext context, int index) {
    final RenderBox cellRenderBox = context.findRenderObject() as RenderBox;
    final Offset cellPosition = cellRenderBox.localToGlobal(Offset.zero);
    final cellSize = cellRenderBox.size;

    showMenu(
      menuPadding: EdgeInsets.zero,
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          cellPosition.dx,
          cellPosition.dy + cellSize.height,
          cellSize.width,
          cellSize.height,
        ),
        Offset.zero & MediaQuery.of(context).size,
      ),
      items: [
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'pasteRespectiveDates',
            child: const Text('Paste on respective dates'),
            onTap: () => _insertCopiedPositionsRespectiveDates(),
          )
        else
          PopupMenuItem(
            value: 'copy',
            child: const Text('Copy'),
            onTap: () =>
                _copySelectedPositions(singleIndex: index), // Always pass index
          ),
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'insertAbove',
            child: const Text('Insert above this row'),
            onTap: () => _insertCopiedPositions(index, true),
          ),
        if (copiedPositions.isNotEmpty)
          PopupMenuItem(
            value: 'insertBelow',
            child: const Text('Insert below this row'),
            onTap: () => _insertCopiedPositions(index, false),
          ),
      ],
    );
  }

  void _showApplyContextMenu(
      BuildContext context, String fieldName, dynamic currentValue, int index) {
    final RenderBox cellRenderBox = context.findRenderObject() as RenderBox;
    final Offset cellPosition = cellRenderBox.localToGlobal(Offset.zero);
    final cellSize = cellRenderBox.size;

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          cellPosition.dx,
          cellPosition.dy + cellSize.height,
          cellSize.width,
          cellSize.height,
        ),
        Offset.zero & MediaQuery.of(context).size,
      ),
      items: [
        PopupMenuItem(
          value: 'all',
          child: const Text('Apply to all'),
          onTap: () => _applyToAll(fieldName, currentValue),
        ),
        PopupMenuItem(
          value: 'selected',
          child: const Text('Apply to selected'),
          onTap: () => _applyToSelected(fieldName, currentValue, index),
        ),
      ],
    );
  }

  void _applyToAll(String fieldName, dynamic value) {
    for (var position in _positionsList) {
      if (position["timeIn"] == "TBD" || position["timeOut"] == "TBD") {
        position["isTBD"](true);
      } else {
        position["isTBD"](false);
      }
      if (fieldName == "date") {
        position[fieldName] = DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(value));
      } else {
        position[fieldName] = value;
      }
    }
    _positionsList.refresh();
  }

  void _applyToSelected(String fieldName, dynamic value, int sourceIndex) {
    for (var index in selectedPositions) {
      if (index == sourceIndex) continue; // Skip source position
      if (_positionsList[index]["timeIn"] == "TBD" ||
          _positionsList[index]["timeOut"] == "TBD") {
        _positionsList[index]["isTBD"](true);
      } else {
        _positionsList[index]["isTBD"](false);
      }
      if (fieldName == "date") {
        _positionsList[index][fieldName] = DateFormat('yyyy-MM-dd')
            .format(DateFormat('E MM/dd/yyyy').parse(value));
      } else {
        _positionsList[index][fieldName] = value;
      }
    }
    _positionsList.refresh();
  }

  void _copySelectedPositions({int? singleIndex}) {
    copiedPositions.clear();

    // Copy selected positions if any
    if (selectedPositions.isNotEmpty) {
      for (int index in selectedPositions) {
        _copyPositionData(index);
      }
    }
    // Copy single position if no selection but index provided
    else if (singleIndex != null) {
      _copyPositionData(singleIndex);
    }
  }

  void _copyPositionData(int index) {
    final original = _positionsList[index];
    final copiedData = Map<String, dynamic>.from(original)
      ..updateAll((key, value) {
        if (value is RxString) return RxString(value.value);
        if (value is RxBool) return RxBool(value.value);
        if (value is RxInt) return RxInt(value.value);
        return value;
      });
    copiedPositions.add(copiedData);
  }

  void _insertCopiedPositions(int targetIndex, bool insertAbove) {
    if (copiedPositions.isEmpty) return;

    // 1. Find insertion point in _positionsList
    int insertIndex = insertAbove ? targetIndex : targetIndex + 1;

    // 2. Insert all copied positions as a block
    for (var copiedData in copiedPositions) {
      _positionsList.insert(insertIndex, Map<String, dynamic>.from(copiedData));
      insertIndex++;
    }

    // 3. Force UI rebuild
    _positionsList.refresh();
    copiedPositions.clear();
    selectedPositions.clear();
  }

  void _insertCopiedPositionsRespectiveDates() {
    if (copiedPositions.isEmpty) return;

    // Process in reverse to maintain correct insertion order
    final reversedCopied = copiedPositions.reversed.toList();

    for (var copiedData in reversedCopied) {
      final date = copiedData['date'];
      int insertIndex = _findLastIndexForDate(date);

      _positionsList.insert(
        insertIndex,
        Map<String, dynamic>.from(copiedData),
      );
    }

    _positionsList.refresh();
    copiedPositions.clear();
    selectedPositions.clear();
  }

  int _findLastIndexForDate(String targetDate) {
    // Find last occurrence of the target date
    for (int i = _positionsList.length - 1; i >= 0; i--) {
      if (_positionsList[i]['date'] == targetDate) {
        return i + 1; // Insert after last match
      }
    }
    // If date not found, insert at end
    return _positionsList.length;
  }

  DataCell _buildCell(
    Widget child, {
    GestureTapCallback? onTap,
    String? fieldName,
    dynamic fieldValue,
    int? index,
    required int columnIndex,
    bool useInkWell = true,
  }) {
    return DataCell(
      onTap: onTap,
      Builder(
        builder: (context) => GestureDetector(
          onDoubleTap: () {
            if (index != null) {
              // Check if it's the checkbox column (index 0)
              if (columnIndex == 0) {
                // if (_arePositionsSequential()) {
                _showCopyContextMenu(context, index); // For checkbox column
                // }
              } else {
                _showApplyContextMenu(context, fieldName!, fieldValue!,
                    index); // For other columns
              }
            }
          },
          child: useInkWell
              ? InkWell(onTap: onTap, child: Center(child: child))
              : Center(child: child),
        ),
      ),
    );
  }

  DataRow _buildPositionRow(Map<String, dynamic> field, int index,
      int srNumber // Receive sequence number
      ) {
    // Move your existing row building logic here
    // Initialize timeIn and timeOut as RxString in _positionsList
    // Ensure controllers exist for this index
    _initializeControllers(index);
    if (field['timeIn'] is! RxString) {
      field['timeIn'] = RxString(field['timeIn']);
    }
    if (field['timeOut'] is! RxString) {
      field['timeOut'] = RxString(field['timeOut']);
    }

    // Initialize FocusNode for this row if needed
    if (numberOfHoursFocusNodes.length <= index) {
      numberOfHoursFocusNodes.add(FocusNode());
    }
    final FocusNode hoursFocusNode = numberOfHoursFocusNodes[index];

    if (commentsFocusNodes.length <= index) {
      commentsFocusNodes.add(FocusNode());
    }
    final FocusNode commentsFocusNode = commentsFocusNodes[index];
    // Example mealOption text:
    String mealOptionText;
    switch (field['mealOption'].value) {
      case 0:
        mealOptionText = 'Meal Provided';
        break;
      case 1:
        mealOptionText = '1 Hour Walkaway';
        break;
      default:
        mealOptionText = 'NA';
    }
    // Initialize RxBool if not already
    if (isEditingComments.length <= index) {
      isEditingComments.add(false.obs);
    }
    if (isEditingNumberOfHours.length <= index) {
      isEditingNumberOfHours.add(false.obs);
    }
    startDateControllers[index].text =
        CustomWidgets.formattedStringDateYy(field['date']);
    // Use Rx values in controllers
    timeInControllers[index].text = field['timeIn'].value;
    timeEndControllers[index].text = field['timeOut'].value;

    numberOfHoursControllers[index].text = field['numberOfHours'] ?? "";
    additionalComment[index].text = field['comments'] ?? "NA";
    final TextEditingController controller = additionalComment[index];

    final RxBool isEditing = isEditingComments[index];
    final RxBool isNumberOfHoursEdit = isEditingNumberOfHours[index];
    final isSelected = selectedPositions.contains(index);
    final rowColor = isSelected
        ? const Color(0xffb4659d)
        : (index % 2 == 0 ? rowColor1 : rowColor2);

    return DataRow(
      key: ValueKey(index),
      color: WidgetStatePropertyAll(rowColor),
      cells: [
        _buildCell(
          columnIndex: 0,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              Transform.scale(
                scale: 1.3,
                alignment: Alignment.centerLeft, // Left align checkbox

                child: Checkbox(
                  visualDensity: VisualDensity.compact,
                  value: isSelected,
                  side: const BorderSide(color: dimGray),
                  checkColor: const Color(0xffb4659d),
                  activeColor: pinkColor,
                  onChanged: (value) {
                    if (value!) {
                      selectedPositions.add(index);
                    } else {
                      selectedPositions.remove(index);
                    }
                    allSelected.value =
                        selectedPositions.length == _positionsList.length;
                  },
                ),
              ),
              const SizedBox(width: 8), // Adjust spacing
              CustomText(
                text: '$srNumber',
                textSize: 9,
                textColor: whiteColor,
              ),
            ],
          ),
          index: index,
        ),
        // Position Name
        _buildCell(
            CustomText(
              text: field["position"] ?? '',
              textColor: whiteColor,
              textSize: 9,
            ),
            columnIndex: 1),

        // Start Date cell (with your date text field, if you want it editable)
        _buildCell(
            CustomText(
              text: startDateControllers[index].text,
              textColor: whiteColor,
              textSize: 9,
            ),
            onTap: () => _selectDatePosition(context, true, index, true),
            fieldName: 'date',
            fieldValue: startDateControllers[index].text,
            index: index,
            columnIndex: 2),

        _buildCell(
          columnIndex: 3,
          StatefulBuilder(builder: (context, setState) {
            return PopupMenuButton<String>(
              color: blackColor,
              onSelected: (value) {
                setState(() {
                  if (value == "TBD") {
                    timeInControllers[index].text = "TBD";
                    field['timeIn'].value = "TBD"; // Update RxString
                    field['isTBD'](true);
                    isNumberOfHoursEdit.value = true;

                    _positionsList[index]["isTBD"].value = true;
                  } else if (value == "OK") {
                    field['isTBD'].value = false;
                    numberOfHoursControllers[index].text = '';
                    isNumberOfHoursEdit.value = false;
                  }
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: "custom",
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await _selectTime(context, true, index, true);
                        },
                        child: CustomTextField(
                          controller: timeInControllers[index],
                          hintText: "hh:mm aa",
                          enabled: false,
                          textColor: whiteColor,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "TBD");
                            },
                            child: const CustomText(
                              text: "TBD",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "OK");
                            },
                            child: const CustomText(
                              text: "OK",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              offset: const Offset(-40, 40),
              // Make the child fill the entire DataCell
              child: SizedBox.expand(
                child: Container(
                  color: timeInControllers[index].text.isEmpty
                      ? highlightRed
                      : Colors.transparent,
                  child: Center(
                    child: CustomText(
                      text: timeInControllers[index].text.isEmpty
                          ? "-"
                          : timeInControllers[index].text,
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
              ),
            );
          }),
          useInkWell: false, // Skip wrapping in InkWell
          fieldName: 'timeIn',
          fieldValue: timeInControllers[index].text,
          index: index,
        ),
        // Time Out
        _buildCell(
          columnIndex: 4,
          StatefulBuilder(builder: (context, setState) {
            return PopupMenuButton<String>(
              color: blackColor,
              onSelected: (value) {
                setState(() {
                  if (value == "TBD") {
                    timeEndControllers[index].text = "TBD";
                    field['timeOut'].value = 'TBD';
                    field['isTBD'].value = true;
                    isNumberOfHoursEdit.value = true;
                    _positionsList[index]["isTBD"].value = true;
                  } else if (value == "OK") {
                    field['isTBD'].value = false;
                    isNumberOfHoursEdit.value = false;
                  }
                });
              },

              itemBuilder: (context) => [
                PopupMenuItem(
                  value: "custom",
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async =>
                            await _selectTime(context, false, index, true),
                        child: CustomTextField(
                            // CustomTextField for time input

                            controller: timeEndControllers[index],
                            hintText: "hh:mm aa",
                            enabled: false,
                            textColor: whiteColor),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, "TBD");
                            },
                            child: const CustomText(
                              text: "TBD",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, "OK"),
                            child: const CustomText(
                              text: "OK",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              offset: const Offset(-40, 40),
              // Make the child fill the entire DataCell
              child: SizedBox.expand(
                child: Container(
                  color: timeEndControllers[index].text.isEmpty
                      ? highlightRed
                      : Colors.transparent,
                  child: Center(
                    child: CustomText(
                      text: timeEndControllers[index].text.isEmpty
                          ? "-"
                          : timeEndControllers[index].text,
                      textColor: whiteColor,
                      textSize: 9,
                    ),
                  ),
                ),
              ),
            );
          }),
          useInkWell: false, // Skip wrapping in InkWell
          fieldName: 'timeOut',
          fieldValue: timeEndControllers[index].text,
          index: index,
        ),

        // No. of Hours (only relevant if isTBD == true)
        _buildCell(
          columnIndex: 5,
          Obx(
            () {
              // Use RxString values to trigger rebuild
              final timeInText = field['timeIn'].value;
              final timeOutText = field['timeOut'].value;
              final hoursText = numberOfHoursControllers[index].text;

              bool isTBD = timeInText == "TBD" || timeOutText == "TBD";
              bool isEmptyHours = hoursText.isEmpty || hoursText == "-";
              bool highlight = isTBD && isEmptyHours;

              if (field['isTBD'].value) {
                // Request focus when the field becomes editable
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (hoursFocusNode.hasFocus == false) {
                    hoursFocusNode.requestFocus();
                  }
                });
              }
              return isNumberOfHoursEdit.value
                  ? AbsorbPointer(
                      absorbing: !isNumberOfHoursEdit.value,
                      child: CustomTextField(
                        height: MediaQuery.of(context).size.height * 0.04,
                        focusNode: hoursFocusNode,
                        underLine: true,
                        controller: numberOfHoursControllers[index],
                        hintText: "10",
                        onEditingComplete: () {
                          field['numberOfHours'] =
                              numberOfHoursControllers[index].text;
                          // field['isTBD'].value = false;
                          isNumberOfHoursEdit.value = false;

                          hoursFocusNode
                              .unfocus(); // Optional: Unfocus on submit
                        },
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 4.h,
                      alignment: Alignment.center,
                      color: highlight ? highlightRed : Colors.transparent,
                      child: CustomText(
                        text: numberOfHoursControllers[index].text.isEmpty
                            ? "-"
                            : "${numberOfHoursControllers[index].text} Hours",
                        textColor: whiteColor,
                        textSize: 9,
                      ),
                    );
            },
          ),
          onTap: () => setState(() {
            isNumberOfHoursEdit.value = true;
            hoursFocusNode.requestFocus();
          }),
          fieldName: 'numberOfHours',
          fieldValue: numberOfHoursControllers[index].text,
          index: index,
        ),

        // Overnight checkbox
        _buildCell(
          columnIndex: 6,
          Obx(
            () => Transform.scale(
              scale: 1.2,
              child: Checkbox(
                value: field['isOvernight'].value,
                onChanged: (value) {
                  field['isOvernight'].value = value!;
                },
                activeColor: pinkColor,
                checkColor: whiteColor,
                side: const BorderSide(
                    color: Colors.white), // Ensure border is white
              ),
            ),
          ),
          fieldName: 'isOvernight',
          fieldValue: RxBool(field['isOvernight'].value),
          index: index,
        ),

        // Meal Option
        _buildCell(
          columnIndex: 7,
          onTap: () {
            // Cycle through 0 -> 1 -> -1
            if (field['mealOption'].value == 0) {
              field['mealOption'].value = 1;
            } else if (field['mealOption'].value == 1) {
              field['mealOption'].value = -1;
            } else {
              field['mealOption'].value = 0;
            }
          },
          fieldName: 'mealOption',
          fieldValue: RxInt(field['mealOption'].value),
          index: index,
          Obx(
            () {
              // Update the mealOptionText based on the current value
              String mealOptionText;
              switch (field['mealOption'].value) {
                case 0:
                  mealOptionText = 'Meal Provided';
                  break;
                case 1:
                  mealOptionText = '1 Hour Walkaway';
                  break;
                default:
                  mealOptionText = 'NA';
              }

              return CustomText(
                text: mealOptionText,
                textColor:
                    field['mealOption'].value != -1 ? whiteColor : Colors.white,
                textSize: 9,
              );
            },
          ),
        ),
        // Complexity
        // Complexity
        _buildCell(
          columnIndex: 8,
          Obx(
            () => CustomInlineDropdown(
              items: const ["None", "Low", "Medium", "High"],
              selectedValue: field['complexity'].value.isNotEmpty
                  ? field['complexity'].value
                  : "None",
              onChanged: (value) => field['complexity'].value = value,
              customHeight: 5.5.h.clamp(40, 60),
              customWidth: 18.w,
              fontSize: 9,
              textColor: Colors.white,
            ),
          ),
          fieldName: 'complexity',
          fieldValue: RxString(field['complexity'].value),
          index: index,
        ),
        //Attire
        _buildCell(
          columnIndex: 9,
          Obx(
            () => CustomInlineDropdown(
              items: const [
                "Blacks (Shorts OK)",
                "Tech Blacks",
                "Dress Blacks",
                "Show Blacks"
              ],
              selectedValue: field['attire'].value.isNotEmpty
                  ? field['attire'].value
                  : "None",
              onChanged: (value) => field['attire'].value = value,
              customHeight: 5.5.h.clamp(40, 60),
              customWidth: 18.w,
              fontSize: 9,
              textColor: Colors.white,
            ),
          ),
          fieldName: 'attire',
          fieldValue: RxString(field['attire'].value),
          index: index,
        ),

        // Additional Comment Field with Persistent Editing
        _buildCell(
          columnIndex: 10,
          onTap: () {
            isEditing.value = true;
            commentsFocusNode.requestFocus(); // Focus when tapped
          },
          fieldName: 'comments',
          fieldValue: additionalComment[index].text,
          index: index,
          Obx(
            () => isEditing.value
                ? CustomTextField(
                    height: MediaQuery.of(context).size.height * 0.04,
                    controller: controller,
                    focusNode: commentsFocusNode, // Use the dedicated FocusNode
                    underLine: true,
                    hintText: 'Additional Comment',
                    onChanged: (value) {
                      if (value!.isEmpty) {
                        additionalComment[index].text = field['comments'];
                      }
                      field['comments'] = value;
                      return null;
                    },
                    onEditingComplete: () {
                      isEditing.value = false;
                      commentsFocusNode
                          .unfocus(); // Optional: Unfocus on submit
                    },
                  )
                : CustomText(
                    text: controller.text.isEmpty ? 'NA' : controller.text,
                    textColor: Colors.white,
                    textSize: 9,
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
        // Actions (e.g. remove button)
        _buildCell(
          columnIndex: 11,
          _positionsList.length > 1
              ? InkWell(
                  onTap: () => _removePositionField(index),
                  child: Container(
                    alignment: Alignment.center,
                    transformAlignment: Alignment.center,
                    height: 3.4.h,
                    width: 7.w,
                    decoration: BoxDecoration(
                      color: pinkColor, // Background color
                      borderRadius:
                          BorderRadius.circular(10), // Rounded corners
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: whiteColor,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _iconButton(String assetPath,
      {bool isDark = false, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.black : pinkColor,
          borderRadius: BorderRadius.circular(8),
          border: isDark ? Border.all(color: pinkColor) : null,
        ),
        child: Image.asset(
          assetPath,
          // width: 24,
          height: 2.0.h,
          color: isDark ? pinkColor : Colors.white,
        ),
      ),
    );
  }

  List<RxBool> isEditingComments = [];
  List<RxBool> isEditingNumberOfHours = [];

  Widget _buildManagePositionsTable(BuildContext context) {
    // If you have many columns, wrap the DataTable in a SingleChildScrollView
    // to allow horizontal scrolling as well.

    return Obx(() {
      // 1. Filter positions first
      final filteredList = _positionsList.where((position) {
        final positionMatch = selectedPositionFilter.value == '' ||
            position['position'] == selectedPositionFilter.value;
        final dateMatch = selectedDateFilter.value == '' ||
            DateFormat("E MM/dd/yyyy")
                    .format(DateFormat("yyyy-MM-dd").parse(position['date'])) ==
                selectedDateFilter.value;
        final matchesSearch = searchQuery.value.isEmpty ||
            position['position']
                .toLowerCase()
                .contains(searchQuery.value.toLowerCase());
        return positionMatch && dateMatch && matchesSearch;
      }).toList();

      // 2. Create visual groups (List of group Maps)
      List<Map<String, dynamic>> visualGroups = [];
      Map<String, dynamic>? currentGroup;

      for (var position in filteredList) {
        if (currentGroup == null || position['date'] != currentGroup['date']) {
          currentGroup = {
            'date': position['date'],
            'positions': [],
            'isHeader': true
          };
          visualGroups.add(currentGroup);
        }
        currentGroup['positions'].add(position);
      }
      // Build columns
      List<DataColumn> columns = [
        DataColumn(
          label: Obx(
            () => SizedBox(
              width: 100, //
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Transform.scale(
                    scale: 1.3,
                    alignment: Alignment.centerLeft,
                    child: Checkbox(
                      visualDensity: VisualDensity.compact,
                      side: const BorderSide(color: dimGray),
                      value: allSelected.value,
                      checkColor: pinkColor,
                      activeColor: whiteColor,
                      onChanged: (value) {
                        allSelected.value = value!;
                        if (allSelected.value) {
                          selectedPositions.value =
                              List.generate(_positionsList.length, (i) => i);
                        } else {
                          selectedPositions.clear();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8), // Space between checkbox and "Sr."
                  const CustomText(
                    text: "Sr.",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
          ),
        ),
        // _buildHeadingCell("Sr."),
        _buildHeadingCell("Position Name"),
        _buildHeadingCell("Start Date"),
        _buildHeadingCell('Time In'),
        _buildHeadingCell("Time Out"),
        _buildHeadingCell("No. of Hours"),
        _buildHeadingCell("Overnight"),
        _buildHeadingCell("Meal Option"),
        _buildHeadingCell("Complexity"),
        _buildHeadingCell("Attire"),
        _buildHeadingCell("Comments"),
        _buildHeadingCell("Action")
      ];

      List<DataRow> allRows = [];
      int globalCounter = 1;

      for (var group in visualGroups) {
        // Add group header row
        allRows.add(
          DataRow(
            color: const WidgetStatePropertyAll(Color(0xFF4A4A4A)),
            cells: [
              DataCell(
                CustomText(
                  text: DateFormat('E MM/dd/yyyy')
                      .format(DateFormat('yyyy-MM-dd').parse(group['date'])),
                  textColor: whiteColor,
                  textSize: 11,
                ),
              ),
              ...List.generate(
                  columns.length - 1, (_) => DataCell(Container())),
            ],
          ),
        );

        // Add position rows
        for (var position in group['positions']) {
          final originalIndex = _positionsList.indexOf(position);
          _initializeControllers(originalIndex);

          final row = _buildPositionRow(position, originalIndex, globalCounter);
          globalCounter++;
          allRows.add(row);
        }
      }
      return GestureDetector(
        onTap: () {
          // Check if any numberOfHours is being edited and exit edit mode
          bool anyEditing = false;
          for (int i = 0; i < isEditingNumberOfHours.length; i++) {
            if (isEditingNumberOfHours[i].value) {
              isEditingNumberOfHours[i].value = false;
              anyEditing = true;
            }
          }
          for (int i = 0; i < isEditingComments.length; i++) {
            if (isEditingComments[i].value) {
              isEditingComments[i].value = false;
              anyEditing = true;
            }
          }
          if (anyEditing) {
            FocusScope.of(context).unfocus();
          }
        },
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 12,
              // showCheckboxColumn: false,
              headingRowColor: WidgetStateProperty.all(pinkColor),
              columns: columns,
              rows: allRows,
            ),
          ),
        ),
      );
    });
  }

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    // Get event dates
    final DateTime eventStart = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventStart
          : buildYourEventController.eventInfoModel.value.eventStart ??
              buildYourEventController.eventInfoModel.value.eventStart ??
              "",
    );
    final DateTime eventEnd = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventEnd
          : buildYourEventController.eventInfoModel.value.eventEnd ??
              buildYourEventController.eventInfoModel.value.eventEnd ??
              "",
    );

    // Ensure event dates are ordered correctly
    final DateTime actualEventStart =
        eventStart.isBefore(eventEnd) ? eventStart : eventEnd;
    final DateTime actualEventEnd =
        eventStart.isBefore(eventEnd) ? eventEnd : eventStart;

    // Parse session dates
    DateTime sessionstart = DateTime.parse(
      buildYourEventController.sessionInfoModel.value.sessionStart ??
          sessionInfo?.sessionStart ??
          "", // Fallback to event start
    );
    DateTime sessionend = DateTime.parse(
      buildYourEventController.sessionInfoModel.value.sessionEnd ??
          sessionInfo?.sessionEnd ??
          "", // Fallback to event end
    );

    // Clamp session dates to event boundaries
    DateTime validSessionStart = sessionstart.isBefore(actualEventStart)
        ? actualEventStart
        : (sessionstart.isAfter(actualEventEnd)
            ? actualEventEnd
            : sessionstart);
    DateTime validSessionEnd = sessionend.isAfter(actualEventEnd)
        ? actualEventEnd
        : (sessionend.isBefore(actualEventStart)
            ? actualEventStart
            : sessionend);

    // Check if session dates are valid
    if (validSessionStart.isAfter(validSessionEnd)) {
      CustomWidgets.errorSnackBar(
          content:
              "Session start should be between event start and event end dates");
      return;
    }

    DateTime now = DateTime.now();
    DateTime initialDate = now.isBefore(validSessionStart)
        ? validSessionStart
        : (now.isAfter(validSessionEnd) ? validSessionEnd : now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: validSessionStart,
      lastDate: validSessionEnd,
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(
              DateFormat('E MM/dd/yyyy')
                  .parse(startDateControllers[index].text));
        } else if (fromDate && isFromManage == true) {
          startDateControllers[index].text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
          _positionsList[index]['date'] = DateFormat('yyyy-MM-dd').format(
              DateFormat('E MM/dd/yyyy')
                  .parse(startDateControllers[index].text));
        }

        if (fromDate && isFromManage == false) {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());

          // Update fieldsList for the selected index
          _fieldsList[index]['date'] = picked;
          _fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          if (buildYourEventController.isCalendarVisible.value) {
            // Ensure index is valid before updating
            if (index < buildYourEventController.selectedDates.length) {
              buildYourEventController.selectedDates[index] = picked;
            }
            buildYourEventController.selectedDates.refresh();
          }
        } else if (fromDate && isFromManage == false) {
          // Update fieldsList for the selected index
          _fieldsList[index]['date'] = picked;
          _fieldsList[index]['startDateController'].text =
              CustomWidgets.formattedStringDateYy(picked.toIso8601String());
          if (buildYourEventController.isCalendarVisible.value) {
            // Ensure index is valid before updating
            if (index < buildYourEventController.selectedDates.length) {
              buildYourEventController.selectedDates[index] = picked;
            }
            buildYourEventController.selectedDates.refresh();
          }

          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        }
      });
      _positionsList.refresh();
      _fieldsList.refresh();
    }
  }

  Future<void> _selectAdditionalDatePosition(
      BuildContext context, bool fromDate, int index, bool isFromManage) async {
    // Get event dates
    final eventStart = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventStart ?? ""
          : buildYourEventController.eventInfoModel.value.eventStart ?? "",
    );
    final eventEnd = DateTime.parse(
      eventInfo != null
          ? eventInfo.eventEnd ?? ""
          : buildYourEventController.eventInfoModel.value.eventEnd ?? "",
    );

    // Ensure event dates are ordered correctly
    final DateTime actualEventStart =
        eventStart.isBefore(eventEnd) ? eventStart : eventEnd;
    final DateTime actualEventEnd =
        eventStart.isBefore(eventEnd) ? eventEnd : eventStart;

    // Parse session dates
    DateTime sessionstart = DateTime.parse(
      buildYourEventController.sessionInfoModel.value.sessionStart ??
          sessionInfo?.sessionStart ??
          "", // Fallback to event start
    );
    DateTime sessionend = DateTime.parse(
      buildYourEventController.sessionInfoModel.value.sessionEnd ??
          sessionInfo?.sessionEnd ??
          "", // Fallback to event end
    );

    // Clamp session dates to event boundaries
    DateTime validSessionStart = sessionstart.isBefore(actualEventStart)
        ? actualEventStart
        : (sessionstart.isAfter(actualEventEnd)
            ? actualEventEnd
            : sessionstart);
    DateTime validSessionEnd = sessionend.isAfter(actualEventEnd)
        ? actualEventEnd
        : (sessionend.isBefore(actualEventStart)
            ? actualEventStart
            : sessionend);

    // Check if session dates are valid
    if (validSessionStart.isAfter(validSessionEnd)) {
      CustomWidgets.errorSnackBar(
          content:
              "Session start should be between event start and event end dates");
      return;
    }

    DateTime now = DateTime.now();
    DateTime initialDate = now.isBefore(validSessionStart)
        ? validSessionStart
        : (now.isAfter(validSessionEnd) ? validSessionEnd : now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: validSessionStart,
      lastDate: validSessionEnd,
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        positionStartDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDatePosition.toIso8601String());
        _additionalEntriesList[index]['startDateController'].text =
            CustomWidgets.formattedStringDateYy(
                selectedDatePosition.toIso8601String());
      });
    }
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(
      BuildContext context, bool fromDate) async {
    // Get event dates first
    final DateTime eventStart = DateTime.parse(eventInfo.eventStart ??
            buildYourEventController.eventInfoModel.value.eventStart ??
            ""
        // Fallback to current date
        );

    final DateTime eventEnd = DateTime.parse(eventInfo.eventEnd ??
            buildYourEventController.eventInfoModel.value.eventEnd ??
            ""
        // Fallback
        );

    // Determine session boundaries based on event dates
    DateTime sessionstart = DateTime.parse(
      buildYourEventController.isAllSessionEnable.value
          ? buildYourEventController.eventInfoModel.value.eventStart ??
              eventInfo.eventStart ??
              ""
          : buildYourEventController.sessionInfoModel.value.sessionStart ??
              sessionInfo.sessionStart ??
              "",
    );

    DateTime sessionend = DateTime.parse(
      buildYourEventController.isAllSessionEnable.value
          ? buildYourEventController.eventInfoModel.value.eventEnd ??
              eventInfo.eventEnd ??
              ""
          : buildYourEventController.sessionInfoModel.value.sessionEnd ??
              sessionInfo.sessionEnd ??
              "",
    );

    // Clamp session dates to event boundaries
    final validSessionStart = sessionstart.isBefore(eventStart)
        ? eventStart
        : (sessionstart.isAfter(eventEnd) ? eventEnd : sessionstart);

    final validSessionEnd = sessionend.isAfter(eventEnd)
        ? eventEnd
        : (sessionend.isBefore(eventStart) ? eventStart : sessionend);

    // Validate session timeframe
    if (validSessionStart.isAfter(validSessionEnd)) {
      CustomWidgets.errorSnackBar(
        content: "Invalid session dates for position selection",
      );
      return;
    }

    // Set up date picker constraints
    DateTime now = DateTime.now();
    DateTime initialDate = now.isBefore(validSessionStart)
        ? validSessionStart
        : (now.isAfter(validSessionEnd) ? validSessionEnd : now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: validSessionStart,
      lastDate: validSessionEnd,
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

  var isTimeValid = false.obs; // Boolean for validation status

  TimeOfDay? selectedTimeIn;
  TimeOfDay? selectedTimeOut;

  void validateTime(bool isOvernightShift) {
    if (selectedTimeIn != null && selectedTimeOut != null) {
      int timeInMinutes = selectedTimeIn!.hour * 60 + selectedTimeIn!.minute;
      int timeOutMinutes = selectedTimeOut!.hour * 60 + selectedTimeOut!.minute;

      // isOvernightShift = timeOutMinutes < timeInMinutes;

      if (!isOvernightShift) {
        isTimeValid.value = timeOutMinutes >= timeInMinutes;
      } else {
        isTimeValid.value = false; // Invalid if timeout is before time in
      }
    } else {
      isTimeValid.value = false;
    }
  }

  TimeOfDay selectedTime = TimeOfDay.now();

  Future<void> _selectTime(
      BuildContext context, bool isFromIn, int index, bool isFromManage,
      {bool isFromAdditional = false, bool isFromCaledarPick = false}) async {
    TimeOfDay initialTime;
    if (isFromIn) {
      initialTime = selectedTimeIn ?? const TimeOfDay(hour: 0, minute: 0);
    } else {
      initialTime = selectedTimeOut ?? const TimeOfDay(hour: 12, minute: 0);
    }

    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   initialTime: initialTime,
    //   interval: 30,
    //   visibleStep: VisibleStep.thirtieths,
    //   builder: (BuildContext? context, Widget? child) {
    //     return MediaQuery(
    //       data: MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
    //       child: child!,
    //     );
    //   },
    // );
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: initialTime);

    // final TimeOfDay? pickedTime = await _selectTimeWithRestrictedMinutes(context);

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
        final formattedTime = _formatTimeOfDay(selectedTime);
        if (isFromCaledarPick) {
          if (isFromIn) {
            // Apply Time In to all fields
            selectedTimeIn = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            for (var field in _fieldsList) {
              field['timeInController'].text = formattedTime;
            }
          } else {
            // Apply Time End to all fields
            selectedTimeOut = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }
            for (var field in _fieldsList) {
              field['timeEndController'].text = formattedTime;
            }
          }
        }

        if (isFromIn == true && isFromManage == true) {
          selectedTimeIn = pickedTime;
          bool isOverNightShift = _positionsList[index]["isOvernight"].value;
          validateTime(isOverNightShift);
          timeInControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeIn'].value = timeInControllers[index].text;
          numberOfHoursControllers[index].text = '';
          _positionsList[index]['numberOfHours'] = "";
        } else if (isFromIn == false && isFromManage == true) {
          selectedTimeOut = pickedTime;
          bool isOverNightShift = _positionsList[index]["isOvernight"].value;
          validateTime(isOverNightShift);

          if (!isOverNightShift && isTimeValid.value == false) {
            CustomWidgets.errorSnackBar(
                content:
                    "Time out should be greater than or equal to  time in");
            return;
          }

          timeEndControllers[index].text = _formatTimeOfDay(selectedTime);
          _positionsList[index]['timeOut'].value =
              timeEndControllers[index].text;
          _positionsList[index]['isTBD'].value = false; // Clear TBD flag
          numberOfHoursControllers[index].text = '';
          _positionsList[index]['numberOfHours'] = "";
        }
        if (isFromAdditional) {
          if (isFromIn == true && isFromManage == false) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift =
                _additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            _additionalEntriesList[index]["timeInController"].text =
                _formatTimeOfDay(selectedTime);
            timeInController.text = _formatTimeOfDay(selectedTime);
          } else if (isFromIn == false && isFromManage == false) {
            selectedTimeOut = pickedTime;
            bool isOverNightShift =
                _additionalEntriesList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && isTimeValid.value == false) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }
            _additionalEntriesList[index]["timeEndController"].text =
                _formatTimeOfDay(selectedTime);
            timeEndController.text = _formatTimeOfDay(selectedTime);
          }
        } else {
          if (isFromIn == true && isFromManage == false) {
            selectedTimeIn = pickedTime;
            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);
            _fieldsList[index]["timeInController"].text =
                _formatTimeOfDay(selectedTime);
            timeInController.text = _formatTimeOfDay(selectedTime);
          } else if (isFromIn == false && isFromManage == false) {
            selectedTimeOut = pickedTime;

            bool isOverNightShift = _fieldsList[index]["isOvernight"].value;
            validateTime(isOverNightShift);

            if (!isOverNightShift && !isTimeValid.value) {
              CustomWidgets.errorSnackBar(
                  content:
                      "Time out should be greater than or equal to  time in");
              return;
            }

            _fieldsList[index]["timeEndController"].text =
                _formatTimeOfDay(selectedTime);
            timeEndController.text = _formatTimeOfDay(selectedTime);
          }
        }
      });
    }
  }

  TimeOfDay selectedTimeEdit = TimeOfDay.now();

  // Update the _selectTimeEdit method to properly handle timezones
  Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
    TimeOfDay initialTime;
    if (isFromIn) {
      // Parse initial time from controller
      try {
        final timeParts = timeInEditController.text.split(' ');
        final time = timeParts[0].split(':');
        int hour = int.parse(time[0]);
        int minute = int.parse(time[1]);
        final period = timeParts[1].toUpperCase();

        if (period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }

        initialTime = TimeOfDay(hour: hour, minute: minute);
      } catch (e) {
        initialTime = const TimeOfDay(hour: 9, minute: 0);
      }
    } else {
      try {
        final timeParts = timeEndEditController.text.split(' ');
        final time = timeParts[0].split(':');
        int hour = int.parse(time[0]);
        int minute = int.parse(time[1]);
        final period = timeParts[1].toUpperCase();

        if (period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }

        initialTime = TimeOfDay(hour: hour, minute: minute);
      } catch (e) {
        initialTime = const TimeOfDay(hour: 17, minute: 0);
      }
    }

    // final TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   context: context,
    //   initialTime: initialTime,
    //   interval: 30,
    //   visibleStep: VisibleStep.thirtieths,
    //   builder: (BuildContext? context, Widget? child) {
    //     return MediaQuery(
    //       data: MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
    //       child: child!,
    //     );
    //   },
    // );
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: initialTime);

    if (pickedTime != null) {
      setState(() {
        selectedTimeEdit = pickedTime;

        if (isFromIn) {
          timeInEditController.text = _formatTimeOfDay(selectedTimeEdit);
        } else {
          timeEndEditController.text = _formatTimeOfDay(selectedTimeEdit);

          // Validate times if not overnight shift
          if (!buildYourEventController.isOverNightShift.value) {
            try {
              DateTime parsedTimeIn =
                  DateFormat("hh:mm a").parse(timeInEditController.text);
              DateTime parsedTimeOut =
                  DateFormat("hh:mm a").parse(timeEndEditController.text);

              if (parsedTimeOut.isBefore(parsedTimeIn)) {
                CustomWidgets.errorSnackBar(
                    content:
                        "Time Out must be greater than or equal to Time In for non-overnight shifts");
              }
            } catch (e) {
              // Handle parsing error silently
            }
          }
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

  onPositionAdded() {
    buildYourEventController.sessionIndex.value = 1;
    buildYourEventController.update();
    pageController.jumpToPage(2); // Adjust the page index as needed
  }

  hitAddPositionApi(List<dynamic> fields,
      {List<dynamic>? additionalEntries}) async {
    // log("fields $fields");
    // log("additionalEntries $additionalEntries");

    if (buildYourEventController.selectedPositions.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }

    List positions = [];
    List<String> sessionDates = [];

    if (buildYourEventController.addAllDatesofSession.value) {
      DateTime startDate = DateTime.parse(
          buildYourEventController.sessionInfoModel.value.sessionStart ??
              sessionInfo.sessionStart);
      DateTime endDate = DateTime.parse(
          buildYourEventController.sessionInfoModel.value.sessionEnd ??
              sessionInfo.sessionEnd);

      for (DateTime date = startDate;
          date.isBefore(endDate) || date.isAtSameMomentAs(endDate);
          date = date.add(const Duration(days: 1))) {
        sessionDates.add(DateFormat('yyyy-MM-dd').format(date));
      }
    }

    // Helper function to process a list of items
    void processItems(
        List<dynamic> items, List<bool> tbdList, bool isAdditional) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];
        // log(
        //     "${isAdditional ? 'additionalEntries' : 'fields'} length: ${items.length}");
        // log(
        //     "${isAdditional ? 'isAdditionalTBDEnables1' : 'isTBDEnables1'} length: ${tbdList.length}");

        if (index >= tbdList.length) {
          log("Error: TBD list too short for index $index in ${isAdditional ? 'additionalEntries' : 'fields'}");
          CustomWidgets.errorSnackBar(
              content: "Internal error: TBD data mismatch");
          return;
        }

        final isTBD = tbdList[index];

        if (item["startDateController"].text.trim().isEmpty &&
            sessionDates.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select start date");
          return;
        }
        String startDate = DateFormat('yyyy-MM-dd').format(
          DateFormat('E MM/dd/yyyy').parse(item['startDateController'].text),
        );

        // List<String> datesToProcess;
        // if (isAdditional) {
        //   // Use only the specific startDate from additionalEntries
        //   datesToProcess = [
        //     DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        //         .parse(item['startDateController'].text))
        //   ];
        // } else {
        //   // Use all session dates for fields
        //   datesToProcess = sessionDates.isNotEmpty
        //       ? sessionDates
        //       : [
        //           DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        //               .parse(item['startDateController'].text))
        //         ];
        // }

        if (item["quantityController"].text.trim().isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter quantity");
          return;
        }

        for (var position in buildYourEventController.selectedPositions) {
          // for (String startDate in datesToProcess) {
          String timeIn = "";
          String timeOut = "";

          if (!isTBD) {
            if (item['timeInController'].text.trim().isEmpty) {
              CustomWidgets.errorSnackBar(content: "Please select time in");
              return;
            }
            if (item['timeEndController'].text.trim().isEmpty) {
              CustomWidgets.errorSnackBar(content: "Please select time end");
              return;
            }

            // Convert time strings to DateTime objects for comparison
            DateTime parsedTimeIn =
                DateFormat("hh:mm a").parse(item['timeInController'].text);
            DateTime parsedTimeOut =
                DateFormat("hh:mm a").parse(item['timeEndController'].text);

// Get overnight shift value
            bool isOverNightShift = item['isOvernight'].value;

// Validation: TimeOut should be greater than or equal to TimeIn if NOT an overnight shift
            if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
              CustomWidgets.errorSnackBar(
                  content: "Time Out must be greater than or equal to Time In");
              return;
            }
            timeIn = CustomWidgets.convertToUtc(
                item['timeInController'].text,
                DateTime.parse(startDate),
                buildYourEventController.eventInfoModel.value.eventTimezone ??
                    eventInfo?.eventTimezone ??
                    "");

            timeOut = CustomWidgets.convertToUtc(
                item['timeEndController'].text,
                DateTime.parse(startDate),
                buildYourEventController.eventInfoModel.value.eventTimezone ??
                    eventInfo?.eventTimezone ??
                    "");
          } else {
            if (item["numberOfHoursController"].text.trim().isEmpty) {
              CustomWidgets.errorSnackBar(
                  content: "Please enter number of hours");
              return;
            }
          }

          positions.add({
            "positionId": position.sId ?? "",
            "positionName": position.positionName ?? "",
            "startDate": startDate,
            "timeIn": isTBD ? "TBD" : timeIn,
            "timeOut": isTBD ? "TBD" : timeOut,
            "numberOfHours":
                isTBD ? item['numberOfHoursController'].text : null,
            "quantity": int.parse(item["quantityController"].text),
            "isBackupPosition": position.isBackupPosition,
            "complexity":
                buildYourEventController.complexity.value.toLowerCase(),
            "selectOption": buildYourEventController.radioOption.value == -1
                ? "NA"
                : buildYourEventController.radioOption.value == 0
                    ? "meal provided"
                    : "1 hour walk away",
            "additionalComments": additionalCommentController.text.trim(),
            "attire": buildYourEventController.attire.value,
            'overNightShift': item['isOvernight'].value
          });
        }
      }
      // }
    }

    // Process fields with isTBDEnables1
    if (fields.isNotEmpty) {
      processItems(fields, buildYourEventController.isTBDEnables1, false);
    }

    // Process additionalEntries with isAdditionalTBDEnables1 (if provided)
    if (additionalEntries != null && additionalEntries.isNotEmpty) {
      processItems(
        additionalEntries,
        buildYourEventController.isAdditionalTBDEnables1 ?? [],
        true,
      );
    }

    var map = {"positions": positions};
    log("map: $map");

    CustomWidgets.showLoader();

    await DioClient()
        .post(
            "${ApiUrls.addMultiplePositions}/${buildYourEventController.sessionInfoModel.value.sId ?? eventInfo?.sId}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");
          buildYourEventController.radioOption(-1);
          buildYourEventController.radioOptionEdit.value = -1;

          CustomWidgets.successSnackBar(content: response.message ?? "");

          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          for (Position positionData
              in (response.data?.session?.position ?? [])) {
            // ✅ Filter out deleted entries inside positionData
            final validPositionData = (positionData.positionData ?? [])
                .where((item) => item.isDeleted != true)
                .toList();

            if (validPositionData.isEmpty) {
              continue; // Skip if nothing valid to add
            }

            buildYourEventController.positionDataList.addAll(validPositionData);
            buildYourEventController.sortPositionsByDate();
            Get.find<Storage>().storePositionInfo(positionData);
          }

          buildYourEventController.sessionIndex.value = 3;
          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true);

          int index = buildYourEventController.sessionsList.indexWhere(
              (element) =>
                  element.sId ==
                  buildYourEventController.sessionInfoModel.value.sId);
          if (index != -1) {
            buildYourEventController.sessionInfoModel.value =
                buildYourEventController.sessionsList[index];
          }

          _clearFields();
          _clearAllDates();
          quantityController.clear();
          numberOfHoursController.clear();
          overnight = false;
          buildYourEventController.isPickTimeEnable(true);
          buildYourEventController.isTBDEnable(false);
          timeInController.clear();
          timeEndController.clear();
          buildYourEventController.complexity.value = "None";
          buildYourEventController.attire.value = "";

          buildYourEventController.addAllDatesofSession(false);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: e.toString());
    });
  }

  hitAddPositionFromManagePositionApi(dynamic fileds) async {
    // String timeIn = CustomWidgets.combineDateAndTime(
    //     startDate, timeInController.text.toString());
    // String timeOut = CustomWidgets.combineDateAndTime(
    //     startDate, timeEndController.text.toString());
    List positions = [];
    for (int index = 0; index < _positionsList.length; index++) {
      final position = _positionsList[index];
      // final isTBD = buildYourEventController.isTBDEnables[index];
      // final isPickTime = buildYourEventController.isPickTimeEnables[index];\
      final startDateInput = position['date'];

      // String startDate = DateFormat('yyyy-MM-dd')
      //     .format(DateFormat('E MM/dd/yyyy').parse(position['date']));

      String timeIn = "";
      String timeOut = "";

      // if (buildYourEventController.isPickTimeEnables.length > index &&
      //     buildYourEventController.isPickTimeEnables[index])
      //
      // else if (buildYourEventController.isTBDEnables.length > index &&
      //     buildYourEventController.isTBDEnables[index])

      // String timeIn = CustomWidgets.convertToUtc(
      //     position['timeIn'].trim(),
      //     DateTime.parse(startDate),
      //     buildYourEventController.eventInfoModel.value.eventTimezone ??
      //         eventInfo?.eventTimezone ??
      //         "");
      // String timeOut = CustomWidgets.convertToUtc(
      //     position['timeOut'].trim(),
      //     DateTime.parse(startDate),
      //     buildYourEventController.eventInfoModel.value.eventTimezone ??
      //         eventInfo?.eventTimezone ??
      //         "");
      if ((position["sId"] ?? "").isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select position");
        return;
      }
      if (position["date"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please select start date");
        return;
      }
      // String startDate = DateFormat('yyyy-MM-dd')
      //     .format(DateFormat('E MM/dd/yyyy').parse(position['date']));
      String startDate = isDateInFormat(startDateInput)
          ? startDateInput // Keep as is if already in E MM/dd/yyyy
          : DateFormat('yyyy-MM-dd')
              .format(DateFormat('E MM/dd/yyyy').parse(startDateInput));
      if (position["isTBD"].value == false) {
        if (position['timeIn'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time in");
          return;
        }
        if (position['timeOut'].value.isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please select time end");
          return;
        }
      } else {
        log(position['numberOfHours']);
        if (position['numberOfHours'].isEmpty) {
          CustomWidgets.errorSnackBar(content: "Please enter number of hours");
          return;
        }
      }
      // if (position['timeIn'].isEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please select time in");
      //   return;
      // }
      // if (position['timeOut'].isEmpty) {
      //   CustomWidgets.errorSnackBar(content: "Please select time end");
      //   return;
      // }
      if (position["quantity"].isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter quantity");
        return;
      }
      if (position["isTBD"].value == true) {
      } else {
        // Convert time strings to DateTime objects for comparison
        DateTime parsedTimeIn =
            DateFormat("hh:mm a").parse(position['timeIn'].value);
        DateTime parsedTimeOut =
            DateFormat("hh:mm a").parse(position['timeOut'].value);

// Get overnight shift value
        bool isOverNightShift = position['isOvernight'].value;

// Validation: TimeOut should be greater than or equal to TimeIn if NOT an overnight shift
        if (!isOverNightShift && parsedTimeOut.isBefore(parsedTimeIn)) {
          CustomWidgets.errorSnackBar(
              content: "Time Out must be greater than or equal to Time In");
          return;
        }
        timeIn = CustomWidgets.convertToUtc(
            position['timeIn'].value,
            DateTime.parse(startDate),
            buildYourEventController.eventInfoModel.value.eventTimezone ??
                eventInfo?.eventTimezone ??
                "");
        timeOut = CustomWidgets.convertToUtc(
            position['timeOut'].value,
            DateTime.parse(startDate),
            buildYourEventController.eventInfoModel.value.eventTimezone ??
                eventInfo?.eventTimezone ??
                "");
      }
// CustomWidgets.convertToUtc(
//             timeIn, //position['timeIn']
//             DateTime.parse(startDate),
//             buildYourEventController.eventInfoModel.value.eventTimezone ??
//                 eventInfo?.eventTimezone ??
//                 "")

// CustomWidgets.convertToUtc(
//             timeOut, //position['timeOut']
//             DateTime.parse(startDate),
//             buildYourEventController.eventInfoModel.value.eventTimezone ??
//                 eventInfo?.eventTimezone ??
//                 "")

      positions.add(({
        "positionId": position["sId"] ?? "",
        "positionName": position["position"] ?? "",
        "startDate": startDate,
        "numberOfHours":
            position["isTBD"].value == true ? position['numberOfHours'] : null,
        "timeIn": position["isTBD"].value == true ? "TBD" : timeIn,
        "timeOut": position["isTBD"].value == true ? "TBD" : timeOut,
        "isBackupPosition": position['isBackupPosition'],

        // "timeIn": timeIn,
        // "timeOut": timeOut,
        "quantity": int.parse(position["quantity"]),
        "complexity": position['complexity']
            .value
            .toLowerCase(), //buildYourEventController.complexity.value.toLowerCase(),
        "selectOption": position['mealOption'].value == -1
            ? "NA"
            : position['mealOption'].value == 0
                ? "meal provided"
                : "1 hour walk away",
        "overNightShift": position['isOvernight'].value,
        "additionalComments":
            position['comments'], //additionalCommentController.text.trim(),
        "attire":
            position['attire'].value, //buildYourEventController.attire.value
      }));
    }

    var map = {
      "positions": positions,
    };

    CustomWidgets.showLoader();

    await DioClient()
        .post(
            "${ApiUrls.addMultiplePositions}/${buildYourEventController.sessionInfoModel.value.sId ?? sessionInfo?.sId}",
            map)
        .then((value) async {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();

          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");
          buildYourEventController.radioOption.value = -1;
          buildYourEventController.radioOptionEdit.value = -1;

          CustomWidgets.successSnackBar(content: response.message ?? "");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          for (Position positionData
              in (response.data?.session?.position ?? [])) {
            // ✅ Filter out deleted entries inside positionData
            final validPositionData = (positionData.positionData ?? [])
                .where((item) => item.isDeleted != true)
                .toList();

            if (validPositionData.isEmpty) {
              continue; // Skip if nothing valid to add
            }

            buildYourEventController.positionDataList.addAll(validPositionData);
            buildYourEventController.sortPositionsByDate();
            Get.find<Storage>().storePositionInfo(positionData);
          }

          buildYourEventController.sessionIndex.value = 3;
          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true);

          int index = buildYourEventController.sessionsList.indexWhere(
              (element) =>
                  element.sId ==
                  buildYourEventController.sessionInfoModel.value.sId);
          if (index != -1) {
            buildYourEventController.sessionInfoModel.value =
                buildYourEventController.sessionsList[index];
          }
          buildYourEventController.addAllDatesofSession(false);

          _clearFields();
          _clearAllDates();
          buildYourEventController.isPickTimeEnable(true);
          buildYourEventController.isTBDEnable(false);
          buildYourEventController.complexity.value = "None";
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: e.toString());
    });
  }

  viewAllPositionsWidget() {
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   buildYourEventController.sortPositionsByDate();
    // });
    return Obx(() {
      final groupedPositions = buildYourEventController
          .groupByDate(buildYourEventController.positionDataList);
      List<String> sortedDates = groupedPositions.keys.toList()..sort();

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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Center(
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
                                  textSize: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              // buildYourEventController.isAllPositionEnable.value =
                              //     !buildYourEventController
                              //         .isAllPositionEnable.value;
                              bool newValue = !buildYourEventController
                                  .isAllPositionEnable.value;
                              buildYourEventController
                                  .isAllPositionEnable.value = newValue;

                              // Update all positions
                              if (newValue) {
                                buildYourEventController
                                    .positionsSelectionCreatEvent
                                    .addAll(buildYourEventController
                                        .positionDataList
                                        .where((e) => !buildYourEventController
                                            .positionsSelectionCreatEvent
                                            .contains(e)));
                              } else {
                                buildYourEventController
                                    .positionsSelectionCreatEvent
                                    .clear();
                              }
                            });
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // sortedPositionsDetailsList
                              //             .where((e) => buildYourEventController
                              //                 .positionsSelection
                              //                 .contains(e))
                              //             .isNotEmpty
                              (buildYourEventController
                                      .isAllPositionEnable.value)
                                  ? Image(
                                      image: const AssetImage(
                                          "assets/images/ic_pink_check_box.png"),
                                      height: 2.h,
                                    )
                                  : Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                              SizedBox(
                                width: 2.w,
                              ),
                            ],
                          ),
                        ),
                        const CustomText(
                          text: "Positions",
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 14,
                        ),
                      ],
                    ),
                    if (buildYourEventController.isAllPositionEnable.value ||
                        buildYourEventController.positionDataList
                            .where((e) => buildYourEventController
                                .positionsSelectionCreatEvent
                                .contains(e))
                            .isNotEmpty)
                      Row(
                        children: [
                          ManagePositions(
                            listOfPositions: buildYourEventController
                                    .positionsSelectionCreatEvent
                                as List<PositionInfoDataModel>,
                            listOfSessions:
                                buildYourEventController.sessionsList,
                            // onTap: () {},
                            eventId: eventId ??
                                buildYourEventController
                                    .eventInfoModel.value.sId ??
                                eventInfo?.sId,
                            eventStartDate: buildYourEventController
                                    .eventInfoModel.value.eventStart ??
                                eventInfo.eventStart ??
                                buildYourEventController
                                    .eventInfoModel.value.eventStart ??
                                "",
                            eventEndDate: buildYourEventController
                                    .eventInfoModel.value.eventEnd ??
                                eventInfo.eventEnd ??
                                buildYourEventController
                                    .eventInfoModel.value.eventEnd ??
                                "",
                            isFromSavedDraft: isFromSavedDraft,
                            eventTimeZone: buildYourEventController
                                    .eventInfoModel.value.eventTimezone ??
                                eventInfo?.eventTimezone,
                          ),
                          SizedBox(
                            width: 3.w,
                          ),
                          InkWell(
                            onTap: () async {
                              CustomAlertDialog.showDelayedDeleteDialog(
                                  onTap: () {
                                    // Get.back();
                                    hitDeletePositionApi(
                                        buildYourEventController
                                            .positionsSelectionCreatEvent);
                                  },
                                  title: "Warning",
                                  subTitle:
                                      "Are you sure, you want to delete these selected positions?");
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: whiteColor),
                              child: Image(
                                image: const AssetImage(
                                  "assets/images/ic_delete_admin.png",
                                ),
                                height: 4.0.h,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: sortedDates.length,
                    itemBuilder: (context, index) {
                      String currentDate = sortedDates[index];
                      List<PositionInfoDataModel> positions =
                          groupedPositions[currentDate] ?? [];

                      // List<PositionInfoDataModel> positions = groupByDate(
                      //         buildYourEventController
                      //             .positionDataList)[currentDate] ??
                      //     [];
                      PositionInfoDataModel model =
                          buildYourEventController.positionDataList[index];
                      // bool isSelected = buildYourEventController
                      //     .positionsSelectionCreatEvent
                      //     .contains(model);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: CustomWidgets.formattedStringDateMonthDayYear(
                                currentDate),
                            textSize: 11,
                            textColor: whiteColor,
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          for (var model in positions)
                            Builder(builder: (context) {
                              // bool isSelected = buildYourEventController
                              //     .positionsSelectionCreatEvent
                              //     .contains(model);

                              return Container(
                                key: ValueKey(model.positionId),
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                    border: Border.all(color: whiteColor),
                                    color: model.isBackupPosition == true
                                        ? highlightedColor.withOpacity(0.5)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(5)),
                                child: Column(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        bool isExpand = model.isExpand ?? false;
                                        isExpand = !isExpand;
                                        model.isExpand = isExpand;
                                        buildYourEventController
                                            .positionDataList
                                            .refresh();
                                      },
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(right: 5),
                                            child: InkWell(
                                              onTap: () {
                                                setState(() {
                                                  // Toggle selection for the specific model
                                                  if (buildYourEventController
                                                      .positionsSelectionCreatEvent
                                                      .contains(model)) {
                                                    buildYourEventController
                                                        .positionsSelectionCreatEvent
                                                        .remove(model);
                                                  } else {
                                                    buildYourEventController
                                                        .positionsSelectionCreatEvent
                                                        .add(model);
                                                  }

                                                  // Update "All Positions" state
                                                  buildYourEventController
                                                      .isAllPositionEnable(
                                                          buildYourEventController
                                                                  .selectedPositions
                                                                  .length ==
                                                              buildYourEventController
                                                                  .positionDataList
                                                                  .length);
                                                });
                                              },
                                              child: Row(
                                                children: [
                                                  buildYourEventController
                                                          .positionsSelectionCreatEvent
                                                          .contains(model)
                                                      ? Image(
                                                          image: const AssetImage(
                                                              "assets/images/ic_pink_check_box.png"),
                                                          height: 2.h,
                                                        )
                                                      : Container(
                                                          height: 2.h,
                                                          width: 2.h,
                                                          decoration: BoxDecoration(
                                                              border: Border.all(
                                                                  color:
                                                                      pinkColor),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4)),
                                                        ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                              child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text:
                                                    "${model.positionName ?? ""}"
                                                    "${model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                textColor: whiteColor,
                                                textSize: 10,
                                              ),
                                              if (model.timeIn == "TBD" ||
                                                  model.timeOut == "TBD")
                                                CustomText(
                                                  text:
                                                      "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                  textColor: whiteColor,
                                                  textSize: 8,
                                                )
                                              else
                                                CustomText(
                                                  text:
                                                      "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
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
                                                        text: "MP/WA: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8,
                                                      ),
                                                      CustomText(
                                                        text: model.selectOption ==
                                                                "meal provided"
                                                            ? "MP"
                                                            : model.selectOption ==
                                                                    "1 hour walk away"
                                                                ? "WA"
                                                                : "NA",
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxlines: 1,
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
                                                      const CustomText(
                                                        text: "Date Start: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formattedStringDateYy(
                                                                model.startDate ??
                                                                    ""),
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    InkWell(
                                                      onTap: () {
                                                        for (Positions position
                                                            in onboardingController
                                                                .positionsList) {
                                                          if (position.sId ==
                                                              model
                                                                  .positionId) {
                                                            buildYourEventController
                                                                    .positionData
                                                                    .value =
                                                                position;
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
                                              ],
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 2.h,
                                            ),
                                            if (model.timeIn == "TBD" ||
                                                model.timeOut == "TBD")
                                              Row(
                                                children: [
                                                  const CustomText(
                                                    text: "TBD: ",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                    textColor: whiteColor,
                                                    textSize: 8,
                                                  ),
                                                ],
                                              )
                                            else
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Row(
                                                      children: [
                                                        const CustomText(
                                                          text: "Time In: ",
                                                          textColor: pinkColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.utcToTimezone(
                                                              (model.timeIn ??
                                                                  ""),
                                                              buildYourEventController
                                                                      .eventInfoModel
                                                                      .value
                                                                      .eventTimezone ??
                                                                  eventInfo
                                                                      ?.eventTimezone ??
                                                                  ""),
                                                          textColor: whiteColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Row(
                                                      children: [
                                                        const CustomText(
                                                          text: "Time Out: ",
                                                          textColor: pinkColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.utcToTimezone(
                                                              (model.timeOut ??
                                                                  ""),
                                                              buildYourEventController
                                                                      .eventInfoModel
                                                                      .value
                                                                      .eventTimezone ??
                                                                  eventInfo
                                                                      ?.eventTimezone ??
                                                                  ""),
                                                          textColor: whiteColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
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
                                                      const CustomText(
                                                        text: "Complexity: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            model.complexity ??
                                                                "",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "Attire: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            model.attire ?? "",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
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
                                                const CustomText(
                                                  text: "Meal Option: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                      model.selectOption ?? "",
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
                                                const CustomText(
                                                  text: "Comment: ",
                                                  textColor: pinkColor,
                                                  textSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                Expanded(
                                                  child: CustomText(
                                                    text: model
                                                            .additionalComments ??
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
                            height: 1.5.h,
                          ),
                        ],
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
                          _clearAllDates();
                          quantityController.clear();
                          numberOfHoursController.clear();
                          overnight = false;
                          buildYourEventController.isPickTimeEnable(true);
                          buildYourEventController.isTBDEnable(false);
                          timeInController.clear();
                          timeEndController.clear();
                          buildYourEventController.complexity.value = "None";
                          buildYourEventController.attire.value = "";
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
    });
  }

  page4() {
    return Obx(() {
      // WidgetsBinding.instance.addPostFrameCallback((_) {
      //   buildYourEventController.sortPositionsByDate();
      // });
      final groupedPositions = buildYourEventController
          .groupByDate(buildYourEventController.positionDataList);
      List<String> sortedDates = groupedPositions.keys.toList()..sort();
      // print(buildYourEventController.sessionInfoModel.value.venueCity);
      return buildYourEventController.sessionIndex.value == 5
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: () {
                                buildYourEventController
                                    .isAllSessionEnable.value = false;
                                buildYourEventController.sessionIndex.value = 3;
                                if (buildYourEventController
                                        .isPreviewEventEnable.value ==
                                    true) {
                                  pageController.jumpToPage(2);
                                }
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_back.png"),
                                height: 4.h,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Center(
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
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            CustomText(
                              text: buildYourEventController
                                      .isAllSessionEnable.value
                                  ? "All Session"
                                  : buildYourEventController
                                          .sessionInfoModel.value.sessionName ??
                                      "",
                              fontWeight: FontWeight.w300,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                          ],
                        ),
                        const Expanded(child: SizedBox())
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                setState(() {
                                  // buildYourEventController.isAllPositionEnable.value =
                                  //     !buildYourEventController
                                  //         .isAllPositionEnable.value;
                                  bool newValue = !buildYourEventController
                                      .isAllPositionEnable.value;
                                  buildYourEventController
                                      .isAllPositionEnable.value = newValue;

                                  // Update all positions
                                  if (newValue) {
                                    buildYourEventController
                                        .positionsSelectionCreatEvent
                                        .addAll(buildYourEventController
                                            .positionDataList
                                            .where((e) =>
                                                !buildYourEventController
                                                    .positionsSelectionCreatEvent
                                                    .contains(e)));
                                  } else {
                                    buildYourEventController
                                        .positionsSelectionCreatEvent
                                        .clear();
                                  }
                                });
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // sortedPositionsDetailsList
                                  //             .where((e) => buildYourEventController
                                  //                 .positionsSelection
                                  //                 .contains(e))
                                  //             .isNotEmpty
                                  (buildYourEventController
                                          .isAllPositionEnable.value)
                                      ? Image(
                                          image: const AssetImage(
                                              "assets/images/ic_pink_check_box.png"),
                                          height: 2.h,
                                        )
                                      : Container(
                                          height: 2.h,
                                          width: 2.h,
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(4)),
                                        ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                ],
                              ),
                            ),
                            const CustomText(
                              text: "Positions",
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                          ],
                        ),
                        if (buildYourEventController
                                .isAllPositionEnable.value ||
                            buildYourEventController.positionDataList
                                .where((e) => buildYourEventController
                                    .positionsSelectionCreatEvent
                                    .contains(e))
                                .isNotEmpty)

                          //ManagePositions
                          Row(
                            children: [
                              ManagePositions(
                                listOfPositions: buildYourEventController
                                        .positionsSelectionCreatEvent
                                    as List<PositionInfoDataModel>,
                                listOfSessions:
                                    buildYourEventController.sessionsList,
                                // onTap: () {},
                                eventId: eventId ??
                                    buildYourEventController
                                        .eventInfoModel.value.sId ??
                                    eventInfo?.sId,
                                eventStartDate: buildYourEventController
                                        .eventInfoModel.value.eventStart ??
                                    eventInfo.eventStart ??
                                    "",
                                eventEndDate: buildYourEventController
                                        .eventInfoModel.value.eventEnd ??
                                    eventInfo.eventEnd ??
                                    "",

                                isFromSavedDraft: isFromSavedDraft,
                                eventTimeZone: buildYourEventController
                                        .eventInfoModel.value.eventTimezone ??
                                    eventInfo?.eventTimezone,
                              ),
                              SizedBox(
                                width: 3.w,
                              ),
                              InkWell(
                                onTap: () async {
                                  CustomAlertDialog.showDelayedDeleteDialog(
                                      onTap: () {
                                        // Get.back();
                                        hitDeletePositionApi(
                                            buildYourEventController
                                                .positionsSelectionCreatEvent);
                                      },
                                      title: "Warning",
                                      subTitle:
                                          "Are you sure, you want to delete these selected positions?");
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: whiteColor),
                                  child: Image(
                                    image: const AssetImage(
                                      "assets/images/ic_delete_admin.png",
                                    ),
                                    height: 4.0.h,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: sortedDates.length,
                        itemBuilder: (context, index) {
                          String currentDate = sortedDates[index];
                          List<PositionInfoDataModel> positions =
                              groupedPositions[currentDate] ?? [];

                          // List<PositionInfoDataModel> positions = groupByDate(
                          //         buildYourEventController
                          //             .positionDataList)[currentDate] ??
                          //     [];
                          PositionInfoDataModel model =
                              buildYourEventController.positionDataList[index];
                          // bool isSelected = buildYourEventController
                          //     .positionsSelectionCreatEvent
                          //     .contains(model);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: CustomWidgets
                                    .formattedStringDateMonthDayYear(
                                        currentDate),
                                textSize: 11,
                                textColor: whiteColor,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              for (var model in positions)
                                Builder(builder: (context) {
                                  // bool isSelected = buildYourEventController
                                  //     .positionsSelectionCreatEvent
                                  //     .contains(model);

                                  return Container(
                                    key: ValueKey(model.positionId),
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: whiteColor),
                                        color: model.isBackupPosition == true
                                            ? highlightedColor.withOpacity(0.5)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Column(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            bool isExpand =
                                                model.isExpand ?? false;
                                            isExpand = !isExpand;
                                            model.isExpand = isExpand;
                                            buildYourEventController
                                                .positionDataList
                                                .refresh();
                                          },
                                          child: Row(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: 5),
                                                child: InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      // Toggle selection for the specific model
                                                      if (buildYourEventController
                                                          .positionsSelectionCreatEvent
                                                          .contains(model)) {
                                                        buildYourEventController
                                                            .positionsSelectionCreatEvent
                                                            .remove(model);
                                                      } else {
                                                        buildYourEventController
                                                            .positionsSelectionCreatEvent
                                                            .add(model);
                                                      }

                                                      // Update "All Positions" state
                                                      buildYourEventController
                                                          .isAllPositionEnable(
                                                              buildYourEventController
                                                                      .selectedPositions
                                                                      .length ==
                                                                  buildYourEventController
                                                                      .positionDataList
                                                                      .length);
                                                    });
                                                  },
                                                  child: Row(
                                                    children: [
                                                      buildYourEventController
                                                              .positionsSelectionCreatEvent
                                                              .contains(model)
                                                          ? Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_pink_check_box.png"),
                                                              height: 2.h,
                                                            )
                                                          : Container(
                                                              height: 2.h,
                                                              width: 2.h,
                                                              decoration: BoxDecoration(
                                                                  border: Border
                                                                      .all(
                                                                          color:
                                                                              pinkColor),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4)),
                                                            ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                  child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CustomText(
                                                    text:
                                                        "${model.positionName ?? ""}"
                                                        "${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                    textColor: whiteColor,
                                                    textSize: 10,
                                                  ),
                                                  if (model.timeIn == "TBD" ||
                                                      model.timeOut == "TBD")
                                                    CustomText(
                                                      text:
                                                          "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    )
                                                  else
                                                    CustomText(
                                                      text:
                                                          "${CustomWidgets.formattedStringDateYy(model.startDate ?? "")} ${CustomWidgets.utcToTimezone((model.timeIn ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")} - ${CustomWidgets.utcToTimezone((model.timeOut ?? ""), buildYourEventController.eventInfoModel.value.eventTimezone ?? eventInfo?.eventTimezone ?? "")}",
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
                                                            text: "MP/WA: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text: model.selectOption ==
                                                                    "meal provided"
                                                                ? "MP"
                                                                : model.selectOption ==
                                                                        "1 hour walk away"
                                                                    ? "WA"
                                                                    : "NA",
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            maxlines: 1,
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 8,
                                                          )
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          CustomText(
                                                            text: "Quantity: ",
                                                            textColor:
                                                                whiteColor
                                                                    .withAlpha(
                                                                        90),
                                                            textSize: 8,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                "${model.quantity ?? 0} Seats",
                                                            textColor:
                                                                whiteColor,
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
                                                    angle: (model.isExpand ??
                                                            false)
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
                                                          const CustomText(
                                                            text:
                                                                "Date Start: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateYy(
                                                                    model.startDate ??
                                                                        ""),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        InkWell(
                                                          onTap: () {
                                                            for (Positions position
                                                                in onboardingController
                                                                    .positionsList) {
                                                              if (position
                                                                      .sId ==
                                                                  model
                                                                      .positionId) {
                                                                buildYourEventController
                                                                        .positionData
                                                                        .value =
                                                                    position;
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
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 2.h,
                                                ),
                                                if (model.timeIn == "TBD" ||
                                                    model.timeOut == "TBD")
                                                  Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "TBD: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "${CustomWidgets.formattedStringDates(model.startDate ?? "")} TBD (${model.numberOfHours ?? ""} Hours)",
                                                        textColor: whiteColor,
                                                        textSize: 8,
                                                      ),
                                                    ],
                                                  )
                                                else
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text: "Time In: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.utcToTimezone(
                                                                  (model.timeIn ??
                                                                      ""),
                                                                  buildYourEventController
                                                                          .eventInfoModel
                                                                          .value
                                                                          .eventTimezone ??
                                                                      eventInfo
                                                                          ?.eventTimezone ??
                                                                      ""),
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text:
                                                                  "Time Out: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.utcToTimezone(
                                                                  (model.timeOut ??
                                                                      ""),
                                                                  buildYourEventController
                                                                          .eventInfoModel
                                                                          .value
                                                                          .eventTimezone ??
                                                                      eventInfo
                                                                          ?.eventTimezone ??
                                                                      ""),
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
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
                                                          const CustomText(
                                                            text:
                                                                "Complexity: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text: model
                                                                    .complexity ??
                                                                "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "Attire: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                          CustomText(
                                                            text:
                                                                model.attire ??
                                                                    "",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 10,
                                                            fontWeight:
                                                                FontWeight.w400,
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
                                                    const CustomText(
                                                      text: "Meal Option: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          model.selectOption ??
                                                              "",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                                    const CustomText(
                                                      text: "Comment: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: model
                                                                .additionalComments ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                        fontWeight:
                                                            FontWeight.w400,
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
                                height: 1.5.h,
                              ),
                            ],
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
                  const CustomText(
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
                            const CustomText(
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
                            const CustomText(
                              text: "Venue Address: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text:
                                  "${buildYourEventController.eventInfoModel.value.venue ?? eventInfo?.venue ?? ""}, ${buildYourEventController.eventInfoModel.value.venueAddressLine1 ?? eventInfo?.venueAddressLine1 ?? ""}",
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
                                      const CustomText(
                                        text: "Start Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDates(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventStart ??
                                                    eventInfo?.eventStart ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 9,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      const CustomText(
                                        text: "End Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDates(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventEnd ??
                                                    eventInfo?.eventEnd ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 9,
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
                  const CustomText(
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
                                      const CustomText(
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
                                      const CustomText(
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
                                      const CustomText(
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
                                      const CustomText(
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: "Session",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 13,
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            buildYourEventController.isAllSessionEnable.value =
                                !buildYourEventController
                                    .isAllSessionEnable.value;
                          });
                        },
                        child: Center(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              (buildYourEventController
                                      .isAllSessionEnable.value)
                                  ? Image(
                                      image: const AssetImage(
                                          "assets/images/ic_pink_check_box.png"),
                                      height: 2.h,
                                    )
                                  : Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                              SizedBox(
                                width: 2.w,
                              ),
                              const CustomText(
                                text: "All session",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                        dynamic positionCount = 0;

                        for (SessionPosition position in model.position ?? []) {
                          positionCount += (position.positionData ??
                                  sessionInfo?.position ??
                                  [])
                              .length;
                        }

                        return InkWell(
                          onTap: () {
                            if (buildYourEventController
                                .isAllSessionEnable.value) {
                              buildYourEventController.positionDataList.clear();

                              for (final session
                                  in buildYourEventController.sessionsList) {
                                for (SessionPosition position
                                    in session.position ?? []) {
                                  buildYourEventController.positionDataList
                                      .addAll(position.positionData ?? []);
                                }
                              }
                              buildYourEventController.sortPositionsByDate();
                            } else {
                              buildYourEventController.sessionInfoModel.value =
                                  model;
                              buildYourEventController.positionDataList.clear();
                              for (SessionPosition position
                                  in model.position ?? []) {
                                buildYourEventController.positionDataList
                                    .addAll(position.positionData ?? []);
                              }
                              buildYourEventController.sortPositionsByDate();
                            }
                            // Get.back();
                            buildYourEventController.sessionIndex.value = 5;
                            buildYourEventController
                                .isPreviewEventEnable.value = false;
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                                color: buildYourEventController
                                        .isAllSessionEnable.value
                                    ? pinkColor
                                    : null,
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
                                      text:
                                          "${model.positionsCount} Positions | ${model.shiftCount} Shifts",
                                      textColor: buildYourEventController
                                              .isAllSessionEnable.value
                                          ? whiteColor
                                          : pinkColor,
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
                                      "Start from ${CustomWidgets.formattedStringDates((model.sessionStart ?? sessionInfo?.sessionStart) ?? '')} - Ends at ${CustomWidgets.formattedStringDates((model.sessionEnd ?? sessionInfo?.sessionEnd) ?? '')}",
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
                  Row(
                    children: [
                      Checkbox(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        value: sendEmailToClient,
                        activeColor: pinkColor,
                        side: const BorderSide(color: whiteColor),
                        onChanged: (bool? value) {
                          setState(() {
                            sendEmailToClient = value ?? false;
                          });
                        },
                      ),
                      const Expanded(
                        child: CustomText(
                          text:
                              "Send an email to client informing account creation",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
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
                              isFromSavedDraft == true
                                  ? hitSubmitEventApi(eventId: eventId)
                                  : hitSubmitEventApi();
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
                                child: const Center(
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
              const CustomText(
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
                  // Get.back();
                  Get.find<Storage>().clearCreateEventInfo();
                  // Get.offAllNamed(Routes.adminHomeScreen);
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

  hitDeletePositionApi(dynamic selectedPositions,
      {String? startDate,
      String? endDate,
      List<dynamic>? additionalEntries}) async {
    List positions = [];
    List positionsId = [];

    // Helper function to process a list of items
    void processItems(List<dynamic> items) {
      for (int index = 0; index < items.length; index++) {
        var item = items[index];

        positions.add({
          "id": item.sId ?? "",
          "sessionId": buildYourEventController.sessionInfoModel.value.sId ??
              sessionInfo?.sId,
        });
        positionsId.add(item.sId ?? "");
      }
    }

    // Process fields with isTBDEnables1
    if (selectedPositions.isNotEmpty) {
      processItems(
        selectedPositions,
      );
    }

    final positionCounts = <String, int>{};
    for (final pos in selectedPositions) {
      final name =
          pos.positionName; // Ensure your Position object has this property
      positionCounts[name] = (positionCounts[name] ?? 0) + 1;
    }

// New: Create formatted description string
    final descriptionParts =
        positionCounts.entries.map((e) => '${e.key} * ${e.value}').toList();

    String description;
    if (descriptionParts.isNotEmpty) {
      description =
          "${descriptionParts.join(', ')} position${descriptionParts.length == 1 ? ' is' : 's are'} deleted.";
    } else {
      description = "Positions deleted";
    }

    var map = {
      "positions": positions,
    };
    log(description);

    // final prettyJson =
    //     const JsonEncoder.withIndent('  ').convert(map); // Pretty log

    // log("API Response:\n$prettyJson");
    CustomWidgets.showLoader();
    // submittedEventsController.eventId.value = eventId!;
    await DioClient()
        .put(
            "${ApiUrls.deleteMultiplePositions}?eventId=${eventId ?? buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId ?? ""}",
            map)
        .then((value) async {
      // Get.back();
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put("${ApiUrls.addLog}/$eventId", {
            "actionById": userModel.id,
            "description": description,
            "positionIds": positionsId
          });

          Get.back();
          CustomWidgets.successSnackBar(content: "Position Deleted");
          buildYourEventController.positionsSelectionCreatEvent.clear();
          buildYourEventController.isAllPositionEnable(false);

          Get.back();
          for (var i in positions) {
            buildYourEventController.positionDataList.removeWhere((e) {
              return e.sId == i["id"];
            });
          }
          buildYourEventController.sortPositionsByDate();

          isFromSavedDraft == true
              ? await buildYourEventController.hitGetSessionsApi(
                  hideLoader: true, eventsId: eventId)
              : WidgetsBinding.instance.addPostFrameCallback((_) {
                  buildYourEventController.hitGetSessionsApi();
                  Get.back();
                });

          // int index = buildYourEventController.sessionsList.indexWhere(
          //     (element) =>
          //         element.sId ==
          //         buildYourEventController.sessionInfoModel.value.sId);
          // if (index != -1) {
          //   buildYourEventController.sessionInfoModel.value =
          //       buildYourEventController.sessionsList[index];
          // }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          Get.back();
        }
      }
    });
  }

  hitSubmitEventApi({String? eventId}) async {
    CustomWidgets.showLoader();
    Map<String, dynamic> payload = {
      "sentEmailToClientOnEventSubmission": sendEmailToClient
    };
    await DioClient()
        .patch(
            "${ApiUrls.submitEventV3}?eventId=${eventId ?? buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
            payload)
        .then((value) async {
      CustomWidgets.hideLoader();
      // Get.back();
      if (value != null) {
        var response = SingleResponse<EventInfoModel>.fromJson(
          value.data,
          (json) => EventInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${eventId ?? buildYourEventController.eventInfoModel.value.sId ?? eventInfo?.sId}",
              {
                "actionById": userModel.id,
                "description": "${eventInfo?.eventName ?? ''} event is added",
              });
          Get.back();
          _showEventCreatedDialog();
          buildYourEventController.savedEventInfoModel(SavedDraftModel());
          buildYourEventController.eventInfoModel(EventInfoModel());
          buildYourEventController.sessionInfoModel(SessionInfoModel());
          buildYourEventController.clearData();
          Get.find<Storage>().clearCreateEventInfo();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  void _showPasswordDialog(SessionInfoModel model, int index,
      {bool isPage3 = false}) {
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
                const CustomText(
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
                      // Get.back();
                      CustomWidgets.hideLoader();

                      if (value != null) {
                        if (value.statusCode == 200) {
                          dynamic removedSession;
                          if (index >= 0 &&
                              index <
                                  buildYourEventController
                                      .sessionsList.length) {
                            removedSession =
                                buildYourEventController.sessionsList[index];
                            buildYourEventController.sessionsList
                                .removeAt(index);
                            buildYourEventController.sessionsList.refresh();
                            // ... rest of your code
                          } else {
                            debugPrint(
                                "⚠️ Invalid index: $index for sessionsList length ${buildYourEventController.sessionsList.length}");
                          }

                          // final removedSession =
                          //     buildYourEventController.sessionsList[index];

                          // buildYourEventController.sessionsList.removeAt(index);
                          // buildYourEventController.sessionsList.refresh();
                          if (isPage3 == true &&
                              buildYourEventController.sessionInfoModel.value ==
                                  removedSession) {
                            // Assign the first available session from the list (or null if list is empty)
                            if (buildYourEventController
                                .sessionsList.isNotEmpty) {
                              buildYourEventController.sessionInfoModel.value =
                                  buildYourEventController.sessionsList.first;
                            } else {
                              buildYourEventController.sessionInfoModel.value =
                                  SessionInfoModel();
                            }
                          }
                          if (buildYourEventController.sessionsList.isEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              hitSkipSessionApi(isFromDelete: true);
                            });
                          }

                          isFromSavedDraft == true
                              ? await buildYourEventController
                                  .hitGetSessionsApi(
                                      hideLoader: true, eventsId: eventId)
                              : await buildYourEventController
                                  .hitGetSessionsApi(hideLoader: true);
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

  final List<TextEditingController> startDateControllers = [];
  final List<TextEditingController> additionalComment = [];
  final List<TextEditingController> timeInControllers = [];
  final List<TextEditingController> timeEndControllers = [];
  final List<TextEditingController> quantityControllers = [];
  final List<TextEditingController> numberOfHoursControllers = [];

  // void _initializeControllers() {
  //   for (var i = 0; i < _positionsList.length; i++) {
  //     startDateControllers.add(TextEditingController());
  //     timeInControllers.add(TextEditingController());
  //     timeEndControllers.add(TextEditingController());
  //     quantityControllers.add(TextEditingController());
  //     numberOfHoursControllers.add(TextEditingController());
  //     additionalComment.add(TextEditingController());
  //   }
  //   // buildYourEventController.isTBDEnables.value =
  //   //     List.generate(_positionsList.length, (index) => false);
  //   // buildYourEventController.isPickTimeEnables.value =
  //   //     List.generate(_positionsList.length, (index) => true);
  // }

  void _showManagePositionsDialog(BuildContext context) {
    _positionsList.clear();
    startDateControllers.clear();
    timeInControllers.clear();
    timeEndControllers.clear();
    quantityControllers.clear();
    numberOfHoursControllers.clear();
    additionalComment.clear();
    selectedPositions.clear();
    allSelected(false);
    List<String> sessionDates = [];

    if (buildYourEventController.addAllDatesofSession.value) {
      DateTime startDate = DateTime.parse(
          buildYourEventController.sessionInfoModel.value.sessionStart ??
              sessionInfo.sessionStart);
      DateTime endDate = DateTime.parse(
          buildYourEventController.sessionInfoModel.value.sessionEnd ??
              sessionInfo.sessionEnd);
      while (
          startDate.isBefore(endDate) || startDate.isAtSameMomentAs(endDate)) {
        sessionDates.add(DateFormat('yyyy-MM-dd').format(startDate));
        startDate = startDate.add(const Duration(days: 1));
      }
    }

    void processItems(List<dynamic> items, List<bool> tbdList,
        List<bool> pickTimeList, bool isAdditional) {
      // Iterate over each selected position
      for (var position in buildYourEventController.selectedPositions) {
        for (int index = 0; index < items.length; index++) {
          var item = items[index];

          // Validate TBD and PickTime lists
          if (index >= tbdList.length) {
            CustomWidgets.errorSnackBar(
                content: "Internal error: TBD data mismatch");
            return;
          }
          if (index >= pickTimeList.length) {
            CustomWidgets.errorSnackBar(
                content: "Internal error: PickTime data mismatch");
            return;
          }

          final isTBD = tbdList[index];
          final isPickTime = pickTimeList[index];

          // Get the date for this field
          String startDate;
          if (isAdditional) {
            startDate = DateFormat('yyyy-MM-dd').format(
                DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          } else {
            startDate = sessionDates.isNotEmpty
                ? sessionDates[index] // Use the date at the same index
                : DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
                    .parse(item['startDateController'].text));
          }

          // Get the quantity for this item
          int quantity = int.tryParse(item["quantityController"].text) ?? 1;

          // Add an entry for this position and field based on the quantity
          for (int i = 0; i < quantity; i++) {
            _positionsList.add({
              "position": position.positionName,
              "isBackupPosition": position.isBackupPosition,
              "sId": position.sId,
              "date": startDate,
              "quantity": item["quantityController"].text.toString().isNotEmpty
                  ? "1"
                  : "1", //item["quantityController"].text,
              "timeIn": isTBD
                  ? RxString("TBD")
                  : RxString(item['timeInController'].text),
              "timeOut": isTBD
                  ? RxString("TBD")
                  : RxString(item['timeEndController'].text),
              "numberOfHours":
                  isTBD ? item['numberOfHoursController'].text : null,
              "mealOption": RxInt(item['mealOption']),
              "isOvernight": RxBool(item['isOvernight'].value),
              "isTBD": RxBool(isTBD),
              "isPickTime": RxBool(isPickTime),
              "complexity": RxString(item['complexity'] ?? "-"),
              "attire": RxString(
                  item['attire'].toString().isNotEmpty ? item['attire'] : "-"),
              "comments": item['comments']
            });

            buildYourEventController.isTBDEnables.add(isTBD);
            buildYourEventController.isPickTimeEnables.add(isPickTime);
          }
        }
      }
      _positionsList.refresh();
    }

    // Process fields with isTBDEnables1
    if (_fieldsList.isNotEmpty) {
      processItems(_fieldsList, buildYourEventController.isTBDEnables1,
          buildYourEventController.isPickTimeEnables1, false);
    }

    // Process additionalEntries if provided
    if (_additionalEntriesList.isNotEmpty) {
      processItems(
        _additionalEntriesList,
        buildYourEventController.isAdditionalTBDEnables1 ?? [],
        buildYourEventController.isAdditionalPickTimeEnables1 ?? [],
        true,
      );
    }
    final newIndex = _positionsList.length;

    _initializeControllers(newIndex);
    saveInitialPositions();
    // Add this when initially loading positions
    loadPositions();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Container(
          // width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: appColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CustomText(
                  text: "Manage Positions (${_positionsList.length} positions)",
                  textColor: whiteColor,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                iscrossbtn: true,
                controller: TextEditingController(),
                hintText: 'Search by position name...',
                onChanged: (value) => searchQuery.value = value!,
                borderColor: pinkColor,
              ),
              const SizedBox(height: 10),
// Add filter row
              Row(
                children: [
                  Expanded(
                    child: Obx(() => CustomDropdownButton(
                          hasBorder: true,
                          customHeight: 5.h,
                          borderColor: pinkColor,
                          borderWidth: 1,
                          fontSize: 10,
                          items: [
                            // 'All',
                            ..._positionsList
                                .map((p) => p['position'].toString())
                                .toList()
                                .toSet()
                          ],
                          onChanged: (value) {
                            selectedPositionFilter.value = value!;
                            _positionsList.refresh();
                          },
                          selectedValue: selectedPositionFilter.value,
                          suggestion: 'Filter by Position',
                        )),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(() => CustomDropdownButton(
                          hasBorder: true,
                          borderColor: pinkColor,
                          customHeight: 5.h,
                          borderWidth: 1,
                          fontSize: 10,
                          items: [
                            // 'All',
                            ..._positionsList
                                .map(
                                  (p) => DateFormat('E MM/dd/yyyy').format(
                                      DateFormat('yyyy-MM-dd')
                                          .parse(p['date'].toString())),
                                )
                                .toList()
                                .toSet()
                          ],
                          onChanged: (value) {
                            selectedDateFilter.value = value!;
                            _positionsList.refresh();
                          },
                          selectedValue: selectedDateFilter.value,
                          suggestion: 'Filter by Date',
                        )),
                  ),
                ],
              ),
              // Add this new Row for buttons after the filter dropdowns
              SizedBox.fromSize(
                size: const Size.fromHeight(16),
              ),
              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (selectedPositionFilter.isNotEmpty ||
                        selectedDateFilter.isNotEmpty)
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () {
                            // Clear filters
                            selectedPositionFilter.value = '';
                            selectedDateFilter.value = '';
                            searchQuery.value = '';
                          },
                          title: "Clear Filters",
                        ),
                      ),
                    if (selectedPositions.length > 1 &&
                        (selectedPositionFilter.isNotEmpty ||
                            selectedDateFilter.isNotEmpty))
                      SizedBox(width: 2.w),
                    if (selectedPositions.length > 1)
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            if (selectedPositions.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "No positions selected");
                              return;
                            }

                            // Delete selected positions
                            final selectedIndices = selectedPositions.toList()
                              ..sort((a, b) => b.compareTo(
                                  a)); // Delete from highest index first

                            for (int index in selectedIndices) {
                              if (index < _positionsList.length) {
                                _positionsList.removeAt(index);
                              }
                            }

                            // Clear selection and refresh
                            selectedPositions.clear();
                            allSelected.value = false;
                            _positionsList.refresh();
                          },
                          color: pinkColor, // Use appropriate color
                          title:
                              "Delete Selected (${selectedPositions.length})",
                        ),
                      ),
                  ],
                );
              }),

              const SizedBox(height: 16),
              Expanded(
                child: _buildManagePositionsTable(context),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomStrokeBtn(
                        onTap: () {
                          // buildYourEventController.sessionIndex.value = 2;
                          // startDateControllers.clear();
                          // timeInControllers.clear();
                          // timeEndControllers.clear();
                          quantityControllers.clear();
                          // numberOfHoursControllers.clear();
                          buildYourEventController.isTBDEnables.clear();
                          buildYourEventController.isPickTimeEnables.clear();
                          selectedPositions.clear();
                          allSelected(false);
                          selectedPositionFilter.value = '';
                          selectedDateFilter.value = '';
                          searchQuery.value = '';
                          copiedPositions.clear();
                          if (hasDataChanged()) {
                            CustomAlertDialog.showAlertDialog(
                                onTap: () {
                                  Get.back();
                                  Get.back();
                                },
                                title: "Warning",
                                btnText: "Popup Close",
                                subTitle:
                                    "Closing this modal will reset all changes.");
                          } else {
                            Get.back();
                          }
                        },
                        title: "Close"),
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                    child: CustomButton(
                        onTap: () {
                          // buildYourEventController.sessionIndex.value = 2;
                          hitAddPositionFromManagePositionApi(_positionsList);
                        },
                        color: pinkColor,
                        title: "Add Position"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void updatePositionDataList(List<dynamic> apiResponse) {
    for (var responseItem in apiResponse) {
      // Extracting the ID and updated fields
      String updatedId = responseItem['id'];
      Map<String, dynamic> updatedFields = responseItem['updatedFields'];

      // Find the index of the item in the existing list
      int index = buildYourEventController.positionDataList
          .indexWhere((item) => item.sId == updatedId);

      if (index != -1) {
        // Update the item fields in the list
        var updatedModel = buildYourEventController.positionDataList[index];

        // Get timezone for display conversion
        final String timezone =
            buildYourEventController.eventInfoModel.value.eventTimezone ??
                eventInfo?.eventTimezone ??
                "";

        // Store model data (backend UTC values)
        updatedModel.positionName = updatedFields['positionName'];
        updatedModel.startDate = updatedFields['startDate'];

        // Store raw UTC values from backend
        final rawTimeIn = updatedFields['timeIn'];
        final rawTimeOut = updatedFields['timeOut'];
        updatedModel.timeIn = rawTimeIn;
        updatedModel.timeOut = rawTimeOut;

        updatedModel.quantity = updatedFields['quantity'];
        updatedModel.complexity = updatedFields['complexity'];
        updatedModel.selectOption = updatedFields['selectOption'];
        updatedModel.attire = updatedFields['attire'];
        updatedModel.isDeleted = updatedFields['isDeleted'];
        updatedModel.overNightShift = updatedFields['overNightShift'];
        updatedModel.updatedAt = updatedFields['updatedAt'];

        // Update the list at the specific index
        buildYourEventController.positionDataList[index] = updatedModel;
      }
    }

    // Refresh the list to update UI
    buildYourEventController.positionDataList.refresh();
  }
}

showMenuOptions(dynamic offset) {
  final eventDownloadUploadContoller = Get.put(EventDownloadUploadController());
  return customMenuThreeOptionsDialog(
      offset: offset,
      context: Get.context!,
      menuItems: [
        PopupMenuItem(
          // height: 15,
          onTap: () async {
            eventDownloadUploadContoller.hitSubmitEventBySheetApi();
            // Get.back();
            // submittedContractorsController.uploadCsv();
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF00FF),
                    Color(0xFF8F00FF),
                  ],
                  begin: FractionalOffset(0.0, 0.0),
                  end: FractionalOffset(1.0, 0.0),
                  stops: [0.0, 1.0],
                  tileMode: TileMode.clamp),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: whiteColor),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: "Upload From File",
                  textColor: whiteColor,
                  textSize: 11,
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem(
          onTap: () async {
            eventDownloadUploadContoller.generateExcelFile();
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF00FF),
                    Color(0xFF8F00FF),
                  ],
                  begin: FractionalOffset(0.0, 0.0),
                  end: FractionalOffset(1.0, 0.0),
                  stops: [0.0, 1.0],
                  tileMode: TileMode.clamp),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: whiteColor),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: "Download Event Sample File",
                  textColor: whiteColor,
                  textSize: 11,
                ),
              ],
            ),
          ),
        ),
      ]);
}

class StepBar extends StatelessWidget {
  StepBar(
      {super.key,
      required this.onResetTap,
      required this.sessionNameEditController,
      required this.sessionStartDateEditController,
      required this.sessionEndDateEditController,
      required this.sessionPointOfContactEditController,
      required this.sessionContactPhoneEditController,
      required this.sessionCheckInLocationEditController,
      required this.startDateController,
      required this.poNumberController,
      required this.endDateController,
      required this.address1EditController,
      required this.address2EditController,
      required this.cityEditController,
      required this.stateEditController,
      required this.zipCodeEditController,
      required this.pageController,
      this.eventInfo,
      this.contactInfo,
      this.sessionInfo});
  final VoidCallback onResetTap;
  final TextEditingController sessionNameEditController;
  final TextEditingController sessionStartDateEditController;
  final TextEditingController sessionEndDateEditController;
  final TextEditingController sessionPointOfContactEditController;
  final TextEditingController sessionContactPhoneEditController;
  final TextEditingController sessionCheckInLocationEditController;
  final TextEditingController poNumberController;
  final TextEditingController startDateController;
  final TextEditingController endDateController;
  final TextEditingController address1EditController;
  final TextEditingController address2EditController;
  final TextEditingController cityEditController;
  final TextEditingController stateEditController;
  final TextEditingController zipCodeEditController;
  final PageController pageController;
  final dynamic eventInfo;
  final dynamic contactInfo;
  final dynamic sessionInfo;
  final buildYourEventController = Get.put(BuildYourEventController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          if (buildYourEventController.pageIndex.value != 3)
            InkWell(
              onTap: () {
                showCreateEventPreviewDialog(
                    sessionNameEditController,
                    sessionStartDateEditController,
                    sessionEndDateEditController,
                    sessionPointOfContactEditController,
                    poNumberController,
                    sessionContactPhoneEditController,
                    sessionCheckInLocationEditController,
                    startDateController,
                    endDateController,
                    address1EditController,
                    address2EditController,
                    cityEditController,
                    stateEditController,
                    zipCodeEditController,
                    pageController,
                    eventInfo,
                    contactInfo,
                    sessionInfo);
              },
              child: Container(
                height: isTab() ? 4.5.h : null,
                width: isTab() ? 6.w : null,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: whiteColor, borderRadius: BorderRadius.circular(10)),
                child: Center(
                    child: Image.asset(
                  'assets/images/ic_green_eye.png',
                  height: isTab() ? 2.h : 20,
                  width: isTab() ? null : 20,
                )),
              ),
            ),
          const SizedBox(
            width: 16,
          ),
          StepIcon(
            icon: 'assets/images/ic_user.png',
            isActive: buildYourEventController.pageIndex.value >= 0,
          ),
          const Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_calender.png',
            isActive: buildYourEventController.pageIndex.value >= 1,
          ),
          const Expanded(child: StepConnector()),
          StepIcon(
            icon: "assets/images/ic_clock.png",
            isActive: buildYourEventController.pageIndex.value >= 2,
          ),
          const Expanded(child: StepConnector()),
          StepIcon(
            icon: 'assets/images/ic_password_on.png',
            isActive: buildYourEventController.pageIndex.value >= 3,
          ),
          const SizedBox(
            width: 16,
          ),
          InkWell(
            onTap: () {
              CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    onResetTap();
                    Get.back();
                  },
                  title: "Alert",
                  subTitle: "Are you sure you want to reset the form?",
                  btnText: "Ok");
            },
            child: Container(
              height: isTab() ? 4.5.h : null,
              width: isTab() ? 6.w : null,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: pinkColor, borderRadius: BorderRadius.circular(10)),
              child: Center(
                  child: Image.asset(
                'assets/images/ic_reset.png',
                height: isTab() ? 2.h : 20,
                width: isTab() ? null : 20,
              )),
            ),
          ),
          // SizedBox(
          //   width: 2.w,
          // ),
          // GestureDetector(
          //   onTapDown: (tap) async {
          //     showMenuOptions(tap.globalPosition);
          //   },
          //   child: Icon(
          //     Icons.more_vert,
          //     color: whiteColor,
          //     size: isTab() ? 30 : 20,
          //   ),
          // ),
        ],
      );
    });
  }
}

class StepIcon extends StatelessWidget {
  final String icon;
  final bool isActive;

  const StepIcon({super.key, required this.icon, required this.isActive});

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
  const StepConnector({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2.0,
      color: pinkColor,
    );
  }
}
