import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/airport_selection_inputbox.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';

import '../../../network/model/third_party_contractor.dart';

class EditContractorDialog {
  static void show({
    required BuildContext context,
    required Contractor userModel,
    required SubmitContractors submittedContractorsController,
    required OnboardingController onboardingController,
    VoidCallback? onUpdateSuccess,
  }) {
    TextEditingController nameController = TextEditingController();
    TextEditingController lastNameController = TextEditingController();
    TextEditingController middleNameController = TextEditingController();
    TextEditingController emailController = TextEditingController();
    TextEditingController numberController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    TextEditingController cityController = TextEditingController();
    TextEditingController stateController = TextEditingController();
    TextEditingController postalCodeController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController preferredNameController = TextEditingController();
    TextEditingController birthDateController = TextEditingController();
    TextEditingController ageController = TextEditingController();
    TextEditingController workerIdAdpController = TextEditingController();
    TextEditingController emergencyContactNameController =
        TextEditingController();
    TextEditingController emergencyContactNumberController =
        TextEditingController();
    TextEditingController einController = TextEditingController();
    TextEditingController workBookIdController = TextEditingController();

    RxString selectedContractorType = "".obs;
    final List<String> contractorTypeOptions = [
      '1099',
      'w2',
      'V.C.',
      'thirdParty',
      'outSource'
    ];

    Rx<File> resumeFile = File("").obs;
    Rx<File> profileImageFile = File("").obs;
    Rx<File> coiFile = File("").obs;

    submittedContractorsController.selectedPlaces.clear();
    submittedContractorsController.additionalAirports.clear();
    submittedContractorsController.localAirports.clear();

    UserModel adminUserModel = Get.find<Storage>().restoreUserData();

    final onboardingLinksController = Get.put(OnboardingLinksController());
    RxBool sendOnboardingLink = false.obs;

    bool showCompanyDropdown = false;
    List<ThirdPartyContractor> filteredThirdPartyContractors = [];
    bool isLoadingCompanies = false;

    if (userModel.contractorType == "outSource") {
      onboardingController.fetchThirdPartyContractors();
    }

    nameController.text = (userModel.firstName ?? "");
    lastNameController.text = (userModel.lastName ?? "");
    middleNameController.text = (userModel.middleName ?? "");
    emailController.text = CustomWidgets.getDisplayEmail(userModel.email);

    numberController.text =
        CustomWidgets.formatMobileNumber(userModel.mobile ?? "");
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    preferredNameController.text = userModel.preferredName ?? "";
    birthDateController.text = userModel.dateOfBirth ?? "";
    if (userModel.age != null) {
      ageController.text = userModel.age.toString();
    }
    workerIdAdpController.text = userModel.profileId ?? "";
    emergencyContactNameController.text = userModel.emergencyContactName ?? "";
    emergencyContactNumberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(
            userModel.emergencyContactNumber ?? "");
    einController.text = userModel.einNumber?.toString() ?? "";
    workBookIdController.text = userModel.workBookId ?? "";
    selectedContractorType.value =
        contractorTypeOptions.contains(userModel.contractorType)
            ? userModel.contractorType!
            : "";

    userModel.preferredAirportIds?.forEach((airportId) {
      if (airportId.id is Id) {
        final Id id = airportId.id as Id;
        submittedContractorsController.localAirports.add(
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
            radius: airportId.radius?.toInt() ?? 50,
          ),
        );
      }
    });

    userModel.additionalAirportIds?.forEach((airportId) {
      if (airportId.id is Id) {
        final Id id = airportId.id as Id;
        submittedContractorsController.additionalAirports.add(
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
            radius: airportId.radius?.toInt() ?? 50,
          ),
        );
      }
    });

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
          // Handle potential parsing errors if the user manually enters a bad date
          CustomWidgets.errorSnackBar(content: "Please enter a valid date");
          return false;
        }
      }
      if (ageController.text.trim().isNotEmpty) {
        // Fix: Check the actual numeric value, not the string length
        int? ageVal = int.tryParse(ageController.text.trim());
        if (ageVal == null || ageVal < 14) {
          CustomWidgets.errorSnackBar(
              content: "You must be at least 14 years old.");
          return false;
        }
      }
      if (emergencyContactNumberController.text.trim().isNotEmpty) {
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

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 75.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const Center(
                child: CustomText(
                  text: "Edit Contractor",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        controller: nameController,
                        hintText: "Legal First Name",
                        heading: "Legal First Name",
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: middleNameController,
                        hintText: "Legal Middle Name",
                        heading: "Legal Middle Name",
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: lastNameController,
                        hintText: "Legal Last Name",
                        heading: "Legal Last Name",
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: workerIdAdpController,
                        heading: "Contractor ID",
                        hintText: "Contractor ID",
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        isDisableText: true,
                        enabled: false,
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: preferredNameController,
                        hintText: "Type here",
                        heading: "Preferred Name",
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Contractor Type",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w300,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(height: .5.h),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<String>(
                                  isExpanded: true,
                                  hint: Text(
                                    'Select Type',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  items: contractorTypeOptions
                                      .map((String item) =>
                                          DropdownMenuItem<String>(
                                            value: item,
                                            child: Text(
                                              item,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                  value: selectedContractorType.value.isEmpty
                                      ? null
                                      : selectedContractorType.value,
                                  onChanged: (String? value) {
                                    if (selectedContractorType.value != value) {
                                      selectedContractorType.value =
                                          value ?? "";
                                      sendOnboardingLink.value = false;
                                    }
                                  },
                                  buttonStyleData: ButtonStyleData(
                                    height: 5.h,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                  ),
                                  dropdownStyleData: DropdownStyleData(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: blackColor,
                                    ),
                                  ),
                                  menuItemStyleData: const MenuItemStyleData(
                                    height: 40,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 1.h),
                            if (selectedContractorType.value != '1099' &&
                                selectedContractorType.value.isNotEmpty)
                              Column(
                                children: [
                                  if (selectedContractorType.value ==
                                      'outSource')
                                    StatefulBuilder(
                                      builder: (BuildContext context,
                                          StateSetter setModalState) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Company (Optional)",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w300,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            SizedBox(height: .5.h),
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                border: Border.all(
                                                    color: whiteColor),
                                              ),
                                              child: Column(
                                                children: [
                                                  TextFormField(
                                                    controller:
                                                        companyNameController,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: isTab()
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    decoration: InputDecoration(
                                                      border: InputBorder.none,
                                                      hintText:
                                                          "Search business name",
                                                      hintStyle: TextStyle(
                                                        color: Colors.grey,
                                                        fontSize: isTab()
                                                            ? 8.sp
                                                            : 12.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                        horizontal: 15,
                                                        vertical: 12,
                                                      ),
                                                      suffixIcon: const Icon(
                                                        Icons.arrow_drop_down,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    onTap: () async {
                                                      if (onboardingController
                                                          .thirdPartyContractors
                                                          .isEmpty) {
                                                        setModalState(() {
                                                          isLoadingCompanies =
                                                              true;
                                                          showCompanyDropdown =
                                                              true;
                                                        });

                                                        await onboardingController
                                                            .fetchThirdPartyContractors();
                                                      }

                                                      setModalState(() {
                                                        filteredThirdPartyContractors =
                                                            List.from(
                                                                onboardingController
                                                                    .thirdPartyContractors);
                                                        showCompanyDropdown =
                                                            true;
                                                        isLoadingCompanies =
                                                            false;
                                                      });
                                                    },
                                                    onChanged: (value) async {
                                                      if (value.isEmpty) {
                                                        if (onboardingController
                                                            .thirdPartyContractors
                                                            .isEmpty) {
                                                          setModalState(() {
                                                            isLoadingCompanies =
                                                                true;
                                                            showCompanyDropdown =
                                                                true;
                                                          });

                                                          await onboardingController
                                                              .fetchThirdPartyContractors();
                                                        }

                                                        setModalState(() {
                                                          filteredThirdPartyContractors =
                                                              List.from(
                                                                  onboardingController
                                                                      .thirdPartyContractors);
                                                          isLoadingCompanies =
                                                              false;
                                                          showCompanyDropdown =
                                                              true;
                                                        });
                                                      } else {
                                                        setModalState(() {
                                                          filteredThirdPartyContractors = onboardingController
                                                              .thirdPartyContractors
                                                              .where((contractor) =>
                                                                  contractor
                                                                      .companyName
                                                                      ?.toLowerCase()
                                                                      .contains(
                                                                          value
                                                                              .toLowerCase()) ??
                                                                  false)
                                                              .toList();
                                                          showCompanyDropdown =
                                                              true;
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  if (showCompanyDropdown)
                                                    Container(
                                                      constraints:
                                                          const BoxConstraints(
                                                        maxHeight: 150,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: blackColor,
                                                        border: Border(
                                                          top: BorderSide(
                                                              color: pinkColor
                                                                  .withOpacity(
                                                                      0.3)),
                                                        ),
                                                      ),
                                                      child: isLoadingCompanies
                                                          ? const SizedBox(
                                                              height: 80,
                                                              child: Center(
                                                                child:
                                                                    CircularProgressIndicator(
                                                                  color:
                                                                      pinkColor,
                                                                  strokeWidth:
                                                                      2.0,
                                                                ),
                                                              ),
                                                            )
                                                          : filteredThirdPartyContractors
                                                                  .isNotEmpty
                                                              ? SingleChildScrollView(
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: filteredThirdPartyContractors
                                                                        .map((contractor) => InkWell(
                                                                              onTap: () {
                                                                                companyNameController.text = contractor.companyName ?? "";
                                                                                setModalState(() {
                                                                                  showCompanyDropdown = false;
                                                                                });
                                                                                FocusScope.of(context).unfocus();
                                                                              },
                                                                              child: Container(
                                                                                width: double.infinity,
                                                                                padding: const EdgeInsets.symmetric(
                                                                                  horizontal: 15,
                                                                                  vertical: 10,
                                                                                ),
                                                                                decoration: BoxDecoration(
                                                                                  border: Border(
                                                                                    bottom: BorderSide(
                                                                                      color: whiteColor.withOpacity(0.1),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                child: Text(
                                                                                  contractor.companyName ?? "",
                                                                                  style: const TextStyle(
                                                                                    color: whiteColor,
                                                                                    fontSize: 12,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ))
                                                                        .toList(),
                                                                  ),
                                                                )
                                                              : const SizedBox(
                                                                  height: 60,
                                                                  child: Center(
                                                                    child: Text(
                                                                      "No companies found",
                                                                      style:
                                                                          TextStyle(
                                                                        color: Colors
                                                                            .grey,
                                                                        fontSize:
                                                                            12,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    )
                                  else
                                    CustomTextField(
                                      controller: companyNameController,
                                      hintText: "Type here",
                                      heading: "Company",
                                      showOptional:
                                          selectedContractorType.value == 'w2',
                                    ),
                                  SizedBox(height: 0.5.h),
                                  CustomTextField(
                                    controller: einController,
                                    hintText: "Type here",
                                    heading: "EIN",
                                    showOptional: true,
                                    textInputType: TextInputType.number,
                                  ),
                                  SizedBox(height: 0.5.h),
                                ],
                              ),
                          ],
                        ),
                      ),
                      Obx(
                        () => (selectedContractorType.value == '1099' ||
                                selectedContractorType.value == 'V.C.')
                            ? Column(
                                children: [
                                  CustomTextField(
                                    controller: workBookIdController,
                                    heading: "Workmarket ID",
                                    hintText: "Enter Workmarket ID",
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                  ),
                                  SizedBox(height: 1.h),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                      CustomTextField(
                        controller: emailController,
                        hintText: "Type here",
                        heading: "Email",
                        // isDisableText:
                        //     CustomWidgets.getDisplayEmail(userModel.email)
                        //         .isNotEmpty,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: numberController,
                        hintText: "Type here",
                        heading: "Phone",
                        textInputType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLength: 12,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          PhoneNumberFormatter(),
                        ],
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: addressController,
                        hintText: "Type here",
                        heading: "Mailing Address",
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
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
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: whiteColor),
                            ),
                            isCrossBtnShown: false,
                            textEditingController: cityController,
                            googleAPIKey: ApiUrls.googleBaseUrl,
                            inputDecoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Type here...",
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                              ),
                              constraints: const BoxConstraints(maxHeight: 48),
                            ),
                            containerHorizontalPadding: 15,
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: isTab() ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w400,
                            ),
                            debounceTime: 800,
                            isLatLngRequired: true,
                            getPlaceDetailWithLatLng:
                                (Prediction prediction) async {
                              submittedContractorsController.lat.value =
                                  prediction.lat ?? "";
                              submittedContractorsController.long.value =
                                  prediction.lng ?? "";
                              List<Placemark> p =
                                  await placemarkFromCoordinates(
                                      double.parse(
                                          submittedContractorsController
                                              .lat.value),
                                      double.parse(
                                          submittedContractorsController
                                              .long.value));

                              if (p.isNotEmpty) {
                                Placemark place = p[0];

                                if (place.locality.toString().isNotEmpty) {
                                  cityController.text = place.locality ?? "";
                                } else {
                                  cityController.text =
                                      place.administrativeArea ?? "";
                                }
                                if (place.country == 'Saudi Arabia') {
                                  cityController.text = 'Riyadh';
                                }
                                String? shortState = await getStateShortName(
                                    prediction.placeId!);

                                stateController.text = shortState ??
                                    place.administrativeArea ??
                                    "";
                                postalCodeController.text =
                                    place.postalCode ?? "";
                              }
                            },
                            itemClick: (Prediction prediction) async {
                              cityController.selection =
                                  TextSelection.fromPosition(
                                TextPosition(
                                    offset: cityController.text.length),
                              );
                            },
                          ),
                          SizedBox(
                            height: 0.5.h,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: stateController,
                        hintText: "Type here",
                        heading: "State",
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      CustomTextField(
                        controller: postalCodeController,
                        hintText: "Type here",
                        heading: "Zip",
                        showOptional: true,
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
                                    birthDateController.text =
                                        date.toIso8601String().split('T')[0];
                                  },
                                );
                              },
                              child: CustomTextField(
                                enabled: false,
                                controller: birthDateController,
                                heading: "Date of Birth",
                                hintText: "MM/DD/YYYY",
                                textInputAction: TextInputAction.next,
                                showOptional: true,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 1.5.h,
                          ),
                          Expanded(
                              child: CustomTextField(
                            controller: ageController,
                            heading: "Age",
                            hintText: "Age",
                            textInputType: TextInputType.number,
                            showOptional: true,
                            textInputAction: TextInputAction.next,
                          )),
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
                        showOptional: true,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomTextField(
                        controller: emergencyContactNumberController,
                        heading: "Emergency Contact Number",
                        hintText: "XXX-XXX-XXXX",
                        textInputAction: TextInputAction.next,
                        textInputType: TextInputType.number,
                        showOptional: true,
                        maxLength: 12,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          PhoneNumberFormatter(),
                        ],
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      PreferredAirportsInput(
                        heading: "Preferred Local Airports",
                        selectedAirports:
                            submittedContractorsController.localAirports,
                      ),
                      PreferredAirportsInput(
                        heading: "Additional Airports",
                        showTooltip: true,
                        selectedAirports:
                            submittedContractorsController.additionalAirports,
                      ),
                      SizedBox(height: 0.5.h),
                      Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CustomText(
                              text: "Upload Profile Photo",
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: CustomText(
                                      text: profileImageFile
                                              .value.path.isNotEmpty
                                          ? profileImageFile.value.path
                                              .split('/')
                                              .last
                                          : (userModel.profileImage != null &&
                                                  userModel
                                                      .profileImage!.isNotEmpty
                                              ? "Profile Photo Attached"
                                              : "No file selected"),
                                      textColor: whiteColor,
                                      maxlines: 1,
                                      textSize: 10,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                if (userModel.profileImage != null &&
                                    userModel.profileImage!.isNotEmpty)
                                  SizedBox(
                                      width: 25.w,
                                      height: 5.h,
                                      child: CustomButton(
                                        onTap: () async {
                                          final url = Uri.parse(
                                              userModel.profileImage!);
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(url,
                                                mode: LaunchMode
                                                    .externalApplication);
                                          } else {
                                            CustomWidgets.errorSnackBar(
                                                content:
                                                    "Could not open profile photo");
                                          }
                                        },
                                        color: pinkColor,
                                        title: "VIEW",
                                        textSize: 9,
                                      )),
                                if (userModel.profileImage != null &&
                                    userModel.profileImage!.isNotEmpty)
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                SizedBox(
                                    width: 25.w,
                                    height: 5.h,
                                    child: CustomButton(
                                      onTap: () async {
                                        FilePickerResult? result =
                                            await FilePicker.platform.pickFiles(
                                          type: FileType.image,
                                        );

                                        if (result != null) {
                                          profileImageFile.value =
                                              File(result.files.single.path!);
                                        }
                                      },
                                      color: pinkColor,
                                      title: "BROWSE",
                                      textSize: 9,
                                    )),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Obx(
                        () => Column(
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: CustomText(
                                      text: resumeFile.value.path.isNotEmpty
                                          ? resumeFile.value.path
                                              .split('/')
                                              .last
                                          : (userModel.resume != null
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
                                if (userModel.resume != null &&
                                    userModel.resume!.isNotEmpty)
                                  SizedBox(
                                      width: 25.w,
                                      height: 5.h,
                                      child: CustomButton(
                                        onTap: () async {
                                          final url =
                                              Uri.parse(userModel.resume!);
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
                                if (userModel.resume != null &&
                                    userModel.resume!.isNotEmpty)
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                SizedBox(
                                    width: 25.w,
                                    height: 5.h,
                                    child: CustomButton(
                                      onTap: () async {
                                        FilePickerResult? result =
                                            await FilePicker.platform.pickFiles(
                                          type: FileType.custom,
                                          allowedExtensions: ['pdf'],
                                        );

                                        if (result != null) {
                                          resumeFile.value =
                                              File(result.files.single.path!);
                                        }
                                      },
                                      color: pinkColor,
                                      title: "BROWSE",
                                      textSize: 9,
                                    )),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CustomText(
                              text: "Upload Certificate Of Insurance",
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
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: CustomText(
                                      text: coiFile.value.path.isNotEmpty
                                          ? coiFile.value.path.split('/').last
                                          : (userModel.insuranceCertificate !=
                                                      null &&
                                                  userModel
                                                      .insuranceCertificate!
                                                      .isNotEmpty
                                              ? "Certificate Attached"
                                              : "Upload COI in PDF format only"),
                                      textColor: whiteColor,
                                      maxlines: 1,
                                      textSize: 10,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                if (userModel.insuranceCertificate != null &&
                                    userModel.insuranceCertificate!.isNotEmpty)
                                  SizedBox(
                                      width: 25.w,
                                      height: 5.h,
                                      child: CustomButton(
                                        onTap: () async {
                                          final url = Uri.parse(
                                              userModel.insuranceCertificate!);
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(url,
                                                mode: LaunchMode
                                                    .externalApplication);
                                          } else {
                                            CustomWidgets.errorSnackBar(
                                                content:
                                                    "Could not open Certificate Of Insurance");
                                          }
                                        },
                                        color: pinkColor,
                                        title: "VIEW",
                                        textSize: 9,
                                      )),
                                if (userModel.insuranceCertificate != null &&
                                    userModel.insuranceCertificate!.isNotEmpty)
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                SizedBox(
                                    width: 25.w,
                                    height: 5.h,
                                    child: CustomButton(
                                      onTap: () async {
                                        FilePickerResult? result =
                                            await FilePicker.platform.pickFiles(
                                          type: FileType.custom,
                                          allowedExtensions: ['pdf'],
                                        );

                                        if (result != null) {
                                          coiFile.value =
                                              File(result.files.single.path!);
                                        }
                                      },
                                      color: pinkColor,
                                      title: "BROWSE",
                                      textSize: 9,
                                    )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              // Onboarding Link Section
              Obx(() {
                if (selectedContractorType.value.isNotEmpty &&
                    selectedContractorType.value != "w2" &&
                    selectedContractorType.value != "outSource" &&
                    selectedContractorType.value != "thirdParty") {
                  return SendOnboardingLinkWidget(
                    contractorType: selectedContractorType.value,
                    sendOnboardingLink: sendOnboardingLink.value,
                    onChanged: (bool? value) {
                      sendOnboardingLink.value = value ?? false;
                    },
                    padding: const EdgeInsets.only(top: 8.0),
                    textSize: 12.0,
                    linkMessageTextSize: 16.0,
                    useCheckbox: true,
                  );
                }
                return const SizedBox();
              }),
              SizedBox(
                height: 2.h,
              ),
              CustomButton(
                onTap: () async {
                  if (validate()) {
                    CustomWidgets.showLoader();

                    try {
                      // Upload profile image if a new one is selected
                      if (profileImageFile.value.path.isNotEmpty) {
                        Dio.FormData uploadFormData = Dio.FormData.fromMap({
                          "userId": userModel.id ?? "",
                          "profileImage": await Dio.MultipartFile.fromFile(
                            profileImageFile.value.path,
                            filename:
                                profileImageFile.value.path.split('/').last,
                          ),
                        });
                        await DioClient().patchMultipartApi(
                            ApiUrls.uploadProfileImageAndResume,
                            uploadFormData);
                      }

                      // Upload resume if a new one is selected
                      if (resumeFile.value.path.isNotEmpty) {
                        Dio.FormData uploadFormData = Dio.FormData.fromMap({
                          "userId": userModel.id ?? "",
                          "resume": await Dio.MultipartFile.fromFile(
                            resumeFile.value.path,
                            filename: resumeFile.value.path.split('/').last,
                          ),
                        });
                        await DioClient().patchMultipartApi(
                            ApiUrls.uploadProfileImageAndResume,
                            uploadFormData);
                      }

                      // Upload COI if a new one is selected
                      if (coiFile.value.path.isNotEmpty) {
                        Dio.FormData uploadFormData = Dio.FormData.fromMap({
                          "userId": userModel.id ?? "",
                          "insuranceCertificate":
                              await Dio.MultipartFile.fromFile(
                            coiFile.value.path,
                            filename: coiFile.value.path.split('/').last,
                          ),
                        });
                        await DioClient().patchMultipartApi(
                            ApiUrls.uploadProfileImageAndResume,
                            uploadFormData);
                      }

                      // Check if email was empty/fake before and now has a new value
                      bool isNewEmail =
                          CustomWidgets.getDisplayEmail(userModel.email)
                                  .isEmpty &&
                              emailController.text.trim().isNotEmpty;

                      if (isNewEmail) {
                        await submittedContractorsController
                            .hitAddContractorEmailApi(
                          contractorId: userModel.id ?? '',
                          email:
                              CustomWidgets.sanitizeEmail(emailController.text),
                        );
                      }

                      List<Map<String, dynamic>> preferredAirports = [];
                      for (var airport
                          in submittedContractorsController.localAirports) {
                        preferredAirports.add({
                          "Id": airport.id,
                          "radius": airport.radius,
                        });
                      }

                      List<Map<String, dynamic>> additionalAirports = [];
                      for (var airport in submittedContractorsController
                          .additionalAirports) {
                        additionalAirports.add({
                          "Id": airport.id,
                          "radius": airport.radius,
                        });
                      }

                      final success = await submittedContractorsController
                          .hitUpdateContractorsInfoApi(
                        id: userModel.id,
                        firstName: nameController.text,
                        lastName: lastNameController.text,
                        middleName: middleNameController.text,
                        email:
                            CustomWidgets.sanitizeEmail(emailController.text),
                        mobile:
                            numberController.text.replaceAll("-", "").trim(),
                        mailingAddress: addressController.text,
                        city: cityController.text,
                        state: stateController.text,
                        zipCode: postalCodeController.text,
                        companyName: companyNameController.text,
                        additionalAiports: additionalAirports,
                        localAirports: preferredAirports,
                        preferredName: preferredNameController.text,
                        dateOfBirth: birthDateController.text,
                        age: ageController.text,
                        emergencyContactName:
                            emergencyContactNameController.text,
                        emergencyContactNumber: emergencyContactNumberController
                            .text
                            .trim()
                            .replaceAll("-", ""),
                        profileId: workerIdAdpController.text,
                        workBookId: workBookIdController.text,
                        einNumber: einController.text.trim(),
                        contractorType: selectedContractorType.value,
                        sendOnBoardingLink: sendOnboardingLink.value,
                      );

                      CustomWidgets.hideLoader();

                      if (success) {
                        Get.back();
                        if (onUpdateSuccess != null) {
                          onUpdateSuccess();
                        } else {
                          submittedContractorsController
                              .hitGetAllContractorsApi();
                        }
                      }
                    } catch (e) {
                      CustomWidgets.hideLoader();
                      CustomWidgets.errorSnackBar(
                          content: "Something went wrong: $e");
                    }
                  }
                },
                color: pinkColor,
                title: "Update",
                textSize: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
