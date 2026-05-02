import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../widgets/custom_dropdown.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';

void showNewUserAddDialog(
    {required String title,
    required String btnName,
    bool isShowThirdPartyCont = true,
    required Future<bool> Function(Map<String, dynamic>) onTap}) {
  // Move ALL state variables outside StatefulBuilder
  TextEditingController firstNameController = TextEditingController();

  TextEditingController middleNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  final FocusNode cityFocusNode = FocusNode();
  final FocusNode stateFocusNode = FocusNode();
  final FocusNode companyFocusNode = FocusNode();
  bool sendOnboardingLink = false;

  final OnboardingController onboardingController =
      Get.find<OnboardingController>();

  final OnboardingLinksController onboardingLinksController =
      Get.put(OnboardingLinksController());
  final UserModel userModel =
      Get.find<Storage>().restoreUserData() ?? UserModel();
  onboardingController.isThirdPartyContractor.value = false;
  onboardingController.isVendor.value = false;
  onboardingController.selectedThirdPartyContractor.value = null;
  onboardingController.filteredThirdPartyContractors.clear();

  // These need to be outside StatefulBuilder to persist across rebuilds
  bool showCompanyDropdown = false;
  int currentTabIndex = 0;
  String? selectedContractorType; // For w2, 1099, V.C. selection

  showDialog(
    context: Get.context!,
    builder: (context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          bool isTab() {
            return MediaQuery.of(context).size.width > 600;
          }

          return Dialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            backgroundColor: Colors.black,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    showCompanyDropdown = false;
                  });
                  FocusScope.of(context).unfocus();
                },
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (isShowThirdPartyCont)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const CustomText(
                              text: "Third Party Contractor",
                              fontWeight: FontWeight.w400,
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                            SizedBox(width: 1.w),
                            Obx(() => Switch(
                                  value: onboardingController
                                      .isThirdPartyContractor.value,
                                  onChanged: (value) {
                                    setState(() {
                                      onboardingController
                                          .isThirdPartyContractor.value = value;
                                      if (value) {
                                        onboardingController
                                            .fetchThirdPartyContractors();
                                        onboardingController.isVendor.value =
                                            true;
                                      } else {
                                        onboardingController.isVendor.value =
                                            false;
                                        showCompanyDropdown = false;
                                        companyNameController.clear();
                                        currentTabIndex = 0;
                                      }
                                      onboardingController
                                          .filteredThirdPartyContractors
                                          .clear();
                                    });
                                  },
                                  activeColor: pinkColor,
                                  inactiveThumbColor: whiteColor,
                                  inactiveTrackColor: Colors.grey,
                                )),
                          ],
                        ),
                      SizedBox(height: 1.h),
                      CustomText(
                        text: title,
                        textSize: 14,
                        textColor: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                      SizedBox(height: 1.5.h),

                      // Tab Bar
                      Obx(() => onboardingController
                              .isThirdPartyContractor.value
                          ? Container(
                              height: 5.h,
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: pinkColor, width: 2),
                                  borderRadius: BorderRadius.circular(5)),
                              child: DefaultTabController(
                                length: 2,
                                initialIndex: 0,
                                child: TabBar(
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    labelStyle: TextStyle(
                                        fontSize: isTab() ? 8.sp : 10.sp,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: "Kanit"),
                                    dividerColor: pinkColor,
                                    indicator:
                                        const BoxDecoration(color: pinkColor),
                                    onTap: (index) {
                                      setState(() {
                                        currentTabIndex = index;
                                        showCompanyDropdown = false;
                                        companyNameController.clear();
                                        onboardingController
                                            .selectedThirdPartyContractor
                                            .value = null;
                                      });
                                    },
                                    labelColor: whiteColor,
                                    unselectedLabelColor: whiteColor,
                                    tabs: const [
                                      Tab(text: '3rd Party Contractor'),
                                      Tab(text: 'Outsourced Contractor'),
                                    ]),
                              ),
                            )
                          : const SizedBox()),
                      SizedBox(height: 1.h),

                      // Name fields
                      Row(
                        children: [
                          Expanded(
                              child: CustomTextField(
                            controller: firstNameController,
                            heading: "Legal First Name",
                            hintText: "Legal First Name",
                          )),
                          SizedBox(width: 3.w),
                          Expanded(
                              child: CustomTextField(
                            controller: lastNameController,
                            heading: "Legal Last Name",
                            hintText: "Legal Last Name",
                          )),
                        ],
                      ),
                      SizedBox(height: 0.5.h),

                      // Email field
                      CustomTextField(
                        controller: middleNameController,
                        hintText: "Legal Middle Name",
                        heading: "Legal Middle Name",
                        showOptional: true,
                      ),
                      SizedBox(height: 0.5.h),

                      // Email field
                      CustomTextField(
                        controller: emailController,
                        hintText: "Email",
                        heading: "Email",
                      ),
                      SizedBox(height: 0.5.h),

                      // Phone field
                      CustomTextField(
                        controller: phoneController,
                        hintText: "Phone Number",
                        heading: "Phone Number",
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          PhoneNumberFormatter(),
                        ],
                        maxLength: 12,
                      ),
                      SizedBox(height: 0.5.h),

                      // Contractor Type Dropdown for non-third-party contractors
                      Obx(() => !onboardingController
                              .isThirdPartyContractor.value
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomDropdownButton(
                                  items: const ['W2', '1099', 'V.C.'],
                                  onChanged: (value) {
                                    setState(() {
                                      if (value == 'W2') {
                                        selectedContractorType = 'w2';
                                      } else if (value == '1099') {
                                        selectedContractorType = '1099';
                                      } else if (value == 'V.C.') {
                                        selectedContractorType = 'V.C.';
                                      }
                                    });
                                  },
                                  heading: "Contractor Type",
                                  selectedValue: selectedContractorType == 'w2'
                                      ? 'W2'
                                      : selectedContractorType == '1099'
                                          ? '1099'
                                          : selectedContractorType == 'V.C.'
                                              ? 'V.C.'
                                              : '',
                                  suggestion: "Select Contractor Type",
                                ),
                                SizedBox(height: 0.5.h),
                              ],
                            )
                          : const SizedBox()),

                      // Company Name Field (conditional)
                      Obx(
                          () =>
                              (onboardingController.isVendor.value ||
                                      onboardingController
                                          .isThirdPartyContractor.value)
                                  ? Column(
                                      children: [
                                        // Different company fields based on third party contractor status
                                        if (onboardingController
                                            .isThirdPartyContractor.value)
                                          currentTabIndex == 0
                                              ? // 3rd Party Contractor - Regular text input
                                              CustomTextField(
                                                  controller:
                                                      companyNameController,
                                                  heading: "Company Name",
                                                  hintText:
                                                      "Enter business name",
                                                )
                                              : // Outsourced Contractor - Searchable dropdown
                                              Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Company Name",
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        fontSize: 12.sp,
                                                      ),
                                                    ),
                                                    SizedBox(height: .5.h),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                        border: Border.all(
                                                            color: whiteColor),
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          TextFormField(
                                                            controller:
                                                                companyNameController,
                                                            focusNode:
                                                                companyFocusNode,
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: isTab()
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                            decoration:
                                                                InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                              hintText:
                                                                  "Search business name",
                                                              hintStyle:
                                                                  TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontSize:
                                                                    isTab()
                                                                        ? 8.sp
                                                                        : 12.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                              contentPadding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 15,
                                                                vertical: 12,
                                                              ),
                                                              suffixIcon:
                                                                  const Icon(
                                                                Icons
                                                                    .arrow_drop_down,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                            onChanged: (value) {
                                                              if (showCompanyDropdown) {
                                                                onboardingController
                                                                    .filterThirdPartyContractors(
                                                                        value);
                                                              }
                                                            },
                                                            onTap: () {
                                                              if (currentTabIndex ==
                                                                  1) {
                                                                setState(() {
                                                                  showCompanyDropdown =
                                                                      true;
                                                                });
                                                                onboardingController
                                                                    .fetchThirdPartyContractors();
                                                              }
                                                            },
                                                          ),

                                                          // Dropdown section
                                                          if (showCompanyDropdown)
                                                            Obx(() => onboardingController
                                                                    .isLoadingThirdParty
                                                                    .value
                                                                ? Container(
                                                                    constraints:
                                                                        const BoxConstraints(
                                                                            maxHeight:
                                                                                100),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      border:
                                                                          Border(
                                                                        top: BorderSide(
                                                                            color:
                                                                                Colors.grey.shade300),
                                                                      ),
                                                                    ),
                                                                    child:
                                                                        const Center(
                                                                      child:
                                                                          Padding(
                                                                        padding:
                                                                            EdgeInsets.all(20.0),
                                                                        child:
                                                                            CircularProgressIndicator(
                                                                          color:
                                                                              Colors.white,
                                                                          strokeWidth:
                                                                              2.0,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  )
                                                                : onboardingController
                                                                        .filteredThirdPartyContractors
                                                                        .isNotEmpty
                                                                    ? Container(
                                                                        constraints:
                                                                            const BoxConstraints(maxHeight: 150),
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          border:
                                                                              Border(
                                                                            top:
                                                                                BorderSide(color: Colors.grey.shade300),
                                                                          ),
                                                                        ),
                                                                        child: ListView
                                                                            .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          itemCount: onboardingController
                                                                              .filteredThirdPartyContractors
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            final contractor =
                                                                                onboardingController.filteredThirdPartyContractors[index];
                                                                            return ListTile(
                                                                              dense: true,
                                                                              title: Text(
                                                                                contractor.companyName ?? "",
                                                                                style: const TextStyle(
                                                                                  color: Colors.white,
                                                                                  fontSize: 12,
                                                                                ),
                                                                              ),
                                                                              onTap: () {
                                                                                setState(() {
                                                                                  companyNameController.text = contractor.companyName ?? "";
                                                                                  onboardingController.selectedThirdPartyContractor.value = contractor;
                                                                                  showCompanyDropdown = false;
                                                                                });
                                                                                onboardingController.filteredThirdPartyContractors.clear();
                                                                                FocusScope.of(context).unfocus();
                                                                              },
                                                                            );
                                                                          },
                                                                        ),
                                                                      )
                                                                    : Container(
                                                                        constraints:
                                                                            const BoxConstraints(maxHeight: 50),
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          border:
                                                                              Border(
                                                                            top:
                                                                                BorderSide(color: Colors.grey.shade300),
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            const Center(
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.all(15.0),
                                                                            child:
                                                                                Text(
                                                                              "No companies found",
                                                                              style: TextStyle(
                                                                                color: Colors.grey,
                                                                                fontSize: 12,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      )),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                )
                                        else
                                          // Regular company field for vendor contractors
                                          CustomTextField(
                                            controller: companyNameController,
                                            heading: "Company Name",
                                            hintText: "Enter company name",
                                            showOptional: true,
                                          ),
                                        SizedBox(height: 0.5.h),
                                      ],
                                    )
                                  : const SizedBox()),

                      // City field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "City",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              Text(
                                " (Optional)",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: isTab() ? 10.sp : 8.sp,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: .5.h),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: whiteColor),
                            ),
                            child: GooglePlaceAutoCompleteTextField(
                              boxDecoration:
                                  const BoxDecoration(), // Remove duplicate decoration
                              isCrossBtnShown: false,
                              textEditingController: cityController,
                              googleAPIKey: ApiUrls.googleBaseUrl,
                              inputDecoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "City",
                                hintStyle: TextStyle(
                                  color: Colors.grey,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                              ),
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w400,
                              ),
                              debounceTime: 800,
                              isLatLngRequired: true,
                              focusNode:
                                  cityFocusNode, // Add explicit focus node
                              getPlaceDetailWithLatLng:
                                  (Prediction prediction) async {
                                try {
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(prediction.lat ?? "0.0"),
                                          double.parse(
                                              prediction.lng ?? "0.0"));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];

                                    // Use setState to update the UI
                                    setState(() {
                                      if (place.locality
                                          .toString()
                                          .isNotEmpty) {
                                        cityController.text =
                                            place.locality ?? "";
                                      } else {
                                        cityController.text =
                                            place.administrativeArea ?? "";
                                      }
                                      if (place.country == 'Saudi Arabia') {
                                        cityController.text = 'Riyadh';
                                      }
                                    });

                                    // Update state field
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);
                                    setState(() {
                                      stateController.text = shortState ??
                                          place.administrativeArea ??
                                          "";
                                    });
                                  }
                                } catch (e) {}
                              },
                              itemClick: (Prediction prediction) async {
                                // Ensure proper text selection
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  cityController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset: cityController.text.length),
                                  );
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 0.5.h),

                      // State field
                      CustomTextField(
                        controller: stateController,
                        hintText: "State",
                        heading: "State",
                        showOptional: true,
                      ),
                      SizedBox(height: 2.h),
                      if (!onboardingController.isThirdPartyContractor.value &&
                          isShowThirdPartyCont)
                        SendOnboardingLinkWidget(
                          contractorType: selectedContractorType,
                          sendOnboardingLink: sendOnboardingLink,
                          onChanged: (bool? value) {
                            setState(() {
                              sendOnboardingLink = value ?? false;
                            });
                          },
                          padding: const EdgeInsets.only(top: 8.0),
                          linkMessageTextSize: 16.0,
                          textSize: 12.0,
                          useCheckbox: true,
                          showDivider: false,
                        ),

                      SizedBox(height: 2.h),

                      // Submit buttons
                      Row(
                        children: [
                          Expanded(
                              child: CustomStrokeBtn(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            title: 'Cancel',
                          )),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: CustomButton(
                              onTap: () async {
                                // Validation
                                if (firstNameController.text.trim().isEmpty) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please enter first name");
                                  return false;
                                }
                                if (lastNameController.text.trim().isEmpty) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please enter last name");
                                  return false;
                                }

                                // Check if email is provided
                                if (emailController.text.trim().isEmpty) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please enter email");
                                  return false;
                                }

                                // Validate email format
                                if (!CustomWidgets.validateEmail(
                                    emailController.text.trim())) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please enter valid email");
                                  return false;
                                }

                                // Check if phone is provided
                                if (phoneController.text.trim().isEmpty) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please enter phone number");
                                  return false;
                                }

                                // Validate phone format
                                if (phoneController.text
                                        .replaceAll("-", "")
                                        .trim()
                                        .length <
                                    10) {
                                  CustomWidgets.errorSnackBar(
                                      content:
                                          "Please enter valid phone number");
                                  return false;
                                }

                                // Validate contractor type for non-third-party contractors
                                if (!onboardingController
                                        .isThirdPartyContractor.value &&
                                    selectedContractorType == null) {
                                  CustomWidgets.errorSnackBar(
                                      content: "Please select contractor type");
                                  return false;
                                }
                                if (onboardingController
                                    .isThirdPartyContractor.value) {
                                  if (companyNameController.text
                                      .trim()
                                      .isEmpty) {
                                    CustomWidgets.errorSnackBar(
                                        content: "Please enter company name");
                                    return false;
                                  }
                                  if (currentTabIndex == 1 &&
                                      onboardingController
                                              .selectedThirdPartyContractor
                                              .value ==
                                          null) {
                                    CustomWidgets.errorSnackBar(
                                        content: "Please select a company");
                                    return false;
                                  }
                                }

                                // Determine if onboarding link is allowed based on new logic
                                var linkData = onboardingLinksController
                                    .contractorTypeLinks
                                    .firstWhereOrNull((element) =>
                                        element.contractorType ==
                                        selectedContractorType);
                                bool hasLink =
                                    linkData?.link?.isNotEmpty ?? false;
                                bool isLinkAllowed = hasLink;

                                // Prepare payload
                                Map<String, dynamic> payload = {
                                  "firstName": firstNameController.text.trim(),
                                  "lastName": lastNameController.text.trim(),
                                  "middleName":
                                      middleNameController.text.trim(),
                                  "email": CustomWidgets.sanitizeEmail(
                                      emailController.text),
                                  "mobile": phoneController.text
                                      .replaceAll("-", "")
                                      .trim(),
                                  "city": cityController.text.trim(),
                                  "state": stateController.text.trim(),
                                  "companyName":
                                      companyNameController.text.trim(),

                                  "ownCompany":
                                      onboardingController.isVendor.value,
                                  "workIndividual":
                                      !onboardingController.isVendor.value,
                                  "is3rdParty": onboardingController
                                      .isThirdPartyContractor.value,
                                  if (!onboardingController
                                          .isThirdPartyContractor.value &&
                                      selectedContractorType != null)
                                    "contractorType":
                                        selectedContractorType, // This will pass 'w2', '1099', or 'V.C.'
                                  if (!onboardingController
                                          .isThirdPartyContractor.value &&
                                      isShowThirdPartyCont)
                                    "sendOnBoardingLink":
                                        selectedContractorType != "w2" &&
                                                isLinkAllowed
                                            ? sendOnboardingLink
                                            : false,
                                };

                                // Add third party specific fields
                                if (onboardingController
                                    .isThirdPartyContractor.value) {
                                  if (currentTabIndex == 0) {
                                    // 3rd Party Contractor tab
                                    payload["contractorType"] = "thirdParty";
                                    payload["userRole"] =
                                        "thirdPartyContractor";
                                    payload["thirdPartyContractorId"] = null;
                                  } else {
                                    // Outsourced Contractor tab
                                    payload["contractorType"] = "outSource";
                                    payload["userRole"] = "outSourceContractor";
                                    payload["thirdPartyContractorId"] =
                                        onboardingController
                                            .selectedThirdPartyContractor
                                            .value
                                            ?.id;
                                  }
                                } else {
                                  payload["userRole"] = "contractor";
                                }

                                // Get.back();
                                bool value = await onTap(payload);

                                if (!context.mounted) return false;

                                if (value == true) {
                                  Navigator.pop(context);
                                  // Clear controllers
                                  firstNameController.clear();
                                  lastNameController.clear();
                                  middleNameController.clear();
                                  emailController.clear();
                                  phoneController.clear();
                                  cityController.clear();
                                  stateController.clear();
                                  companyNameController.clear();
                                  sendOnboardingLink = false;
                                }
                              },
                              color: pinkColor,
                              title: btnName,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
