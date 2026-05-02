import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart' as Dio;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/certificate_upload_page.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/widget/preferred_gear_custom_textfield.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/airport_selection_inputbox.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';

import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../network/client/api_url.dart';
import '../../network/client/dio_client.dart';
import '../../network/model/admin_model/airport.dart';
import '../../network/model/admin_model/contractor.dart';
import '../../network/model/common_models/single_model.dart';
import '../../network/model/user_model.dart';
import '../../network/notifications_services.dart';
import '../../routes/constants_keys.dart';
import '../../widgets/image_utility.dart';
import '../../widgets/phone_formatter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool isPhoneNumberPrefilled = false;
  bool isEmailPrefilled = false;
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final searchController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final emergencyContactNameController = TextEditingController();
  final emergencyContactNumberController = TextEditingController();
  final birthDateController = TextEditingController();
  final ageController = TextEditingController();
  final workerIdAdpController = TextEditingController();
  final workBookIdController = TextEditingController();
  late PageController pageController;
  List<String> contractorTypeOptions = [
    '1099',
    'w2',
    'V.C.',
    'thirdParty',
    'outSource'
  ];
  String?
      selectedContractorType; // for if (jumpToPage == 8 && isFromLogin == false) else null

  // final einNumberController = TextEditingController();
  double chipsWidth = 0;

  final listRolesController = TextEditingController();
  final preferredNameController = TextEditingController();
  final einController = TextEditingController();
  final List<TextEditingController> whatPreferController = [];
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();

  OnboardingController onboardingController = Get.put(OnboardingController());
  OnboardingLinksController? onboardingLinksController;
  RxBool sendOnboardingLink = false.obs;

  UserModel userModel = UserModel();

  ScrollController controller = ScrollController();

  int jumpToPage = 0;
  String? userToken;
  Map<String, dynamic> arguments = Get.arguments ?? {};

  bool isFromLogin = true;
  bool showCompanyDropdown = false;
  String? provisionalContractorId;
  String? contractorInviteData;
  String? prefilledContractorType; // Store contractor type from link data
  List<dynamic>? prefilledPositions; // Store positions data from link data
  String? prefilledUserId; // Store userId from link data

  @override
  void initState() {
    super.initState();

    userModel = Get.find<Storage>().restoreUserData();
    showCompanyDropdown = false;

    isFromLogin = arguments["isFromLogin"] ?? true;
    jumpToPage = arguments["page"] ?? 0;

    if (isFromLogin == false) {
      onboardingLinksController = Get.put(OnboardingLinksController());
    }

    // Only use jumpToPage as initialPage if it's a valid index and we are coming from login.
    // jumpToPage is sometimes used as a flag (e.g. 8) which is not a valid index.
    int initialIndex = 0;
    // if (isFromLogin && jumpToPage < 5) {
    //   initialIndex = jumpToPage;
    // }
    pageController = PageController(initialPage: initialIndex);
    provisionalContractorId = arguments["provisionalContractorId"];
    contractorInviteData = arguments["contractorInviteData"];

    // Wrap reactive value assignments in post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onboardingController.hitGetPositionsApi(showLoader: false);
      onboardingController.imageFile.value = File("");
      onboardingController.isDisableEmail.value = false;
      onboardingController.searchResults.clear();
      // Removed airport clearing to persist data across page views
      // onboardingController.additionalAirports.clear();
      // onboardingController.localAirports.clear();

      if (onboardingController.selectedPositions.isNotEmpty) {
        whatPreferController.clear();
        for (var _ in onboardingController.selectedPositions) {
          whatPreferController.add(TextEditingController());
        }
      }
      // if (onboardingController.isThirdPartyContractor.value) {
      //   onboardingController.fetchThirdPartyContractors();
      // }
      if (isFromLogin) {
        onboardingController.isVendor.value = true;
      }
      if (provisionalContractorId != null) {
        onboardingController
            .hitGetContractorByIdV5(contractorId: provisionalContractorId)
            .then((value) {
          if (!mounted) return;
          if (value != null) {
            setContractorData(value);
          }
        });
      }
      // Handle contractor invite data
      final inviteData = contractorInviteData;
      if (inviteData != null && inviteData.isNotEmpty) {
        log('Processing contractor invite data: $inviteData');

        // Decode the base64 data to get redisId
        final decodedData = _decodeInviteData(inviteData);
        final redisId = decodedData['linkData']?['redisId'];

        if (redisId != null && redisId.isNotEmpty) {
          log('✅ Redis ID found: $redisId');

          // Fetch data from Redis and prefill using controller method
          onboardingController
              .fetchEmailLinkData(redisId)
              .then((contractorData) {
            if (contractorData != null) {
              _prefillContractorDataFromRedis(contractorData);
            }
          });
        }
      }

      // if (isFromLogin) {
      //   // onboardingController.pageController.value.jumpToPage(jumpToPage);
      //   onboardingController.pageIndex.value = jumpToPage;
      //   setUiData();
      // } else {
      onboardingController.pageIndex.value = 0;
      // }
    });
  }

  Map<String, dynamic> _decodeInviteData(String encodedData) {
    try {
      final decodedBytes = base64Decode(encodedData);
      final decodedString = utf8.decode(decodedBytes);
      final jsonData = jsonDecode(decodedString);
      return jsonData as Map<String, dynamic>;
    } catch (e) {
      log('❌ Error decoding invite data: $e');
      return {};
    }
  }

  // Method to prefill contractor data from Redis response
  void _prefillContractorDataFromRedis(Map<String, dynamic> data) {
    try {
      log('✅ Prefilling contractor data from Redis');

      // Store userId for existingContractorId
      if (data['userId'] != null) {
        prefilledUserId = data['userId'].toString();
        log('✅ Found userId: $prefilledUserId');
      }

      // Prefill personal information
      if (data['firstName'] != null) {
        nameController.text = data['firstName'];
      }
      if (data['lastName'] != null) {
        lastNameController.text = data['lastName'];
      }
      if (data['middleName'] != null) {
        middleNameController.text = data['middleName'];
      }
      if (data['email'] != null) {
        emailController.text = data['email'];
        if (data['email'].toString().isNotEmpty) {
          setState(() {
            isEmailPrefilled = true;
          });
        }
      }
      if (data['mobile'] != null) {
        numberController.text = data['mobile'];
        if (data['mobile'].toString().isNotEmpty) {
          setState(() {
            isPhoneNumberPrefilled = true;
          });
        }
      }
      if (data['city'] != null) {
        cityController.text = data['city'];
      }
      if (data['state'] != null) {
        stateController.text = data['state'];
      }

      // Handle positions data if available
      if (data['positions'] != null && data['positions'] is List) {
        final positions = data['positions'] as List;
        // Create array of objects with 'id' key: [{'id':'577567'},{'id':'87678'}]
        prefilledPositions = positions
            .map((position) => {'id': position['id']})
            .where((obj) => obj['id'] != null)
            .toList();
        log('✅ Found ${positions.length} positions in Redis data');

        // Log position details for debugging
        for (var position in positions) {
          log('Position ID: ${position['id']} - ${position['positionName']} for session: ${position['sessionName']}');
        }
      }

      // Handle contractorType logic
      // if (data['contractorType'] != null) {
      //   String type = data['contractorType'].toString();
      //   prefilledContractorType = type; // Store for later use in formData
      //   log('✅ Contractor Type: $type');
      //   if (type == "V.C.") {
      //     // Vendor Contractor
      //     setState(() {
      //       isContractorTypeLocked = true;
      //       onboardingController.isThirdPartyContractor.value = false;
      //       onboardingController.isVendor.value = true;
      //     });
      //     tabController.animateTo(1);
      //   } else if (type == "1099" || type == "w2") {
      //     // 1099 or w2 Contractor
      //     setState(() {
      //       isContractorTypeLocked = true;
      //       onboardingController.isThirdPartyContractor.value = false;
      //       onboardingController.isVendor.value = false;
      //     });
      //     tabController.animateTo(0);
      //   }
      // }
      if (data['contractorType'] != null) {
        String type = data['contractorType'].toString();
        prefilledContractorType = type;
        log('✅ Contractor Type: $type');
        // Set isVendor based on type

        if (type == "V.C." || type == "w2") {
          onboardingController.isVendor.value = true;
        }
        //  else if (type == "outSource" || type == "thirdParty") {
        //   onboardingController.isThirdPartyContractor.value = true;
        // }
        else {
          onboardingController.isVendor.value = false;
          onboardingController.isThirdPartyContractor.value = false;
        }
      }

      setState(() {});
      log('✅ Contractor data prefilled successfully');
    } catch (e) {
      log('❌ Error prefilling contractor data: $e');
    }
  }

  setUiData() {
    userModel = Get.find<Storage>().restoreUserData();

    nameController.text = (userModel.name ?? "").split(" ")[0];
    lastNameController.text = (userModel.name ?? "").split(" ")[0];
    middleNameController.text = userModel.middleName ?? "";
    emailController.text = userModel.email ?? "";
    numberController.text = userModel.mobile ?? "";
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    workerIdAdpController.text = userModel.profileId ?? "";
    workBookIdController.text = userModel.workBookId ?? "";
    if (userModel.age != null) {
      ageController.text = userModel.age.toString();
    }
    birthDateController.text = userModel.dateOfBirth ?? "";
    emergencyContactNameController.text = userModel.emergencyContactName ?? "";
    emergencyContactNumberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(
            userModel.emergencyContactNumber ?? "");
    // einNumberController.text = (userModel.einNumber ?? 0).toString();

    if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }

    listRolesController.text = userModel.rolesWorked ?? "";
    // whatPreferController.text = userModel.preferredPiecesOfGear ?? "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";
    for (var element2 in (userModel.roleExperience ?? [])) {
      for (var element in onboardingController.positionsList) {
        if (element.positionName == element2.role) {
          element.experience = element2.experience;
          onboardingController.positionsList.refresh();
        }
      }
    }
  }

  setContractorData(Contractor contractor) {
    if (!mounted) return;
    nameController.text = contractor.firstName ?? "";
    lastNameController.text = contractor.lastName ?? "";
    middleNameController.text = contractor.middleName ?? "";
    emailController.text = CustomWidgets.getDisplayEmail(contractor.email);
    if (CustomWidgets.getDisplayEmail(contractor.email).isNotEmpty) {
      setState(() {
        isEmailPrefilled = true;
      });
    }
    numberController.text = contractor.mobile ?? "";
    if ((contractor.mobile ?? "").isNotEmpty) {
      setState(() {
        isPhoneNumberPrefilled = true;
      });
    }
    addressController.text = contractor.mailingAddress ?? "";
    cityController.text = contractor.city ?? "";
    stateController.text = contractor.state ?? "";
    postalCodeController.text = contractor.zipCode ?? "";
    companyNameController.text = contractor.companyName ?? "";
    preferredNameController.text = contractor.preferredName ?? "";
    if (isFromLogin == false) {
      workerIdAdpController.text = contractor.profileId ?? "";
      workBookIdController.text = contractor.workBookId ?? "";
    }
    if (contractor.age != null) {
      ageController.text = contractor.age.toString();
    }
    birthDateController.text = contractor.dateOfBirth ?? "";
    emergencyContactNameController.text = contractor.emergencyContactName ?? "";
    emergencyContactNumberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(
            contractor.emergencyContactNumber ?? "");

    if (contractor.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (contractor.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }

    listRolesController.text = contractor.rolesWorked ?? "";
    tellUsCareerController.text = contractor.careerHighlights ?? "";
    professtionalGoalController.text = contractor.professionalGoals ?? "";

    // Handle contractorType logic
    // if (contractor.contractorType != null) {
    //   String type = contractor.contractorType.toString();
    //   prefilledContractorType = type; // Store for later use in formData
    //   log('✅ Contractor Type from Object: $type');
    //   if (type == "V.C.") {
    //     // Vendor Contractor
    //     setState(() {
    //       isContractorTypeLocked = true;
    //       onboardingController.isThirdPartyContractor.value = false;
    //       onboardingController.isVendor.value = true;
    //     });
    //     tabController.animateTo(1);
    //   } else if (type == "1099" || type == "w2") {
    //     // 1099 or w2 Contractor
    //     setState(() {
    //       isContractorTypeLocked = true;
    //       onboardingController.isThirdPartyContractor.value = false;
    //       onboardingController.isVendor.value = false;
    //     });
    //     tabController.animateTo(0);
    //   }
    // }
    if (contractor.contractorType != null) {
      String type = contractor.contractorType.toString();
      prefilledContractorType = type;
      log('✅ Contractor Type from Object: $type');

      if (type == "V.C." || type == "w2") {
        onboardingController.isVendor.value = true;
      }
      // else if (type == "outSource" || type == "thirdParty") {
      //   onboardingController.isThirdPartyContractor.value = true;
      // }
      else {
        onboardingController.isVendor.value = false;
        onboardingController.isThirdPartyContractor.value = false;
      }
      // onboardingController.isThirdPartyContractor.value =
      //     (type == "thirdParty" || type == "outSource");
    }

    // Clear and populate localAirports with prefilled data
    onboardingController.localAirports.clear();
    if (contractor.preferredAirportIds != null &&
        contractor.preferredAirportIds!.isNotEmpty) {
      for (var airportId in contractor.preferredAirportIds!) {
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
              radius: airportId.radius?.toInt() ?? 50,
            ),
          );
        }
      }
    } else {
      // Ensure at least one empty airport entry so the field is visible
      onboardingController.localAirports.add(Airport(radius: 50));
    }

    // Ensure additionalAirports has at least one empty entry so the field is visible
    if (onboardingController.additionalAirports.isEmpty) {
      onboardingController.additionalAirports.add(Airport(radius: 50));
    }
  }

  @override
  void dispose() {
    // Delete the controller to ensure proper cleanup of PageController
    Get.delete<OnboardingController>();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
          child: SafeArea(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Obx(() {
                String title = "";
                String subTitle = "";

                switch (onboardingController.pageIndex.value) {
                  case 0:
                    title = "Welcome Aboard to showphaze!";
                    subTitle =
                        "Our app is your all-in-one solution for scheduling and staying informed. Use it to share your experience, certifications, goals, former roles, references, and career highlights. Plus, showcase your gear knowledge to shine bright.";
                    break;
                  case 1:
                    title = "Contractor Profile";
                    subTitle =
                        "Let’s build your professional story together. Your expertise deserves recognition!\n\nHere, you have the opportunity to outline the roles you’re familiar with, certifications, references and gear knowledge,";
                    break;
                  case 2:
                    title = "Certifications";
                    subTitle = "";
                    break;
                  case 3:
                    title = "Contractor Profile";
                    subTitle =
                        "Ready to showcase your experience and aspirations?\n\nFill out these sections for career highlights and your goals to craft a comprehensive profile. Your input here will help paint a vivid picture of your professional journey and ambitions.";
                    break;
                  case 4:
                    title = "Contractor Profile";
                    subTitle =
                        "Tell us about your depth of experience and range of capabilities.";
                    break;
                }
                return Column(
                  children: [
                    if (isFromLogin == false)
                      Column(
                        children: [
                          CommonToolBar(),
                          SizedBox(
                            height: 1.h,
                          ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 20),
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.end,
                          //     children: [
                          //       // Left side - back button or logo

                          //       Row(
                          //         children: [
                          //           const CustomText(
                          //             text: "3rd Party Contractor",
                          //             fontWeight: FontWeight.w400,
                          //             textColor: whiteColor,
                          //             textSize: 12,
                          //           ),
                          //           SizedBox(width: 1.w),
                          //           Obx(() => Switch(
                          //                 value: onboardingController
                          //                     .isThirdPartyContractor.value,
                          //                 onChanged: (value) {
                          //                   onboardingController
                          //                       .isThirdPartyContractor
                          //                       .value = value;
                          //                   if (value) {
                          //                     onboardingController
                          //                         .fetchThirdPartyContractors();
                          //                     onboardingController
                          //                         .isVendor.value = true;
                          //                   } else {
                          //                     tabController.animateTo(0);
                          //                     onboardingController
                          //                         .isVendor.value = false;
                          //                     // Clear dropdown state when turning off 3rd party contractor
                          //                     setState(() {
                          //                       showCompanyDropdown = false;
                          //                     });
                          //                     onboardingController
                          //                         .filteredThirdPartyContractors
                          //                         .clear();
                          //                   }
                          //                 },
                          //                 activeColor: pinkColor,
                          //                 inactiveThumbColor: whiteColor,
                          //                 inactiveTrackColor: Colors.grey,
                          //               )),
                          //         ],
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Image(
                          image: const AssetImage(
                            "assets/images/ic_splash_logo.png",
                          ),
                          height: 15.h,
                        ),
                      ),
                    onboardingController.pageIndex.value == 0 ||
                            onboardingController.pageIndex.value == 1
                        ? const SizedBox.shrink()
                        : isFromLogin == false
                            ? CustomText(
                                text: "Add new Contractor".toUpperCase(),
                                fontWeight: FontWeight.w400,
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                textSize: 14,
                              )
                            : onboardingController.pageIndex.value == 5
                                ? Container()
                                : Column(
                                    children: [
                                      CustomText(
                                        text: title.toUpperCase(),
                                        fontWeight: FontWeight.w400,
                                        textAlign: TextAlign.center,
                                        textColor: whiteColor,
                                        textSize: 14,
                                      ),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      if (onboardingController
                                              .pageIndex.value !=
                                          2)
                                        Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: CustomText(
                                            text: subTitle,
                                            fontWeight: FontWeight.w300,
                                            textAlign: TextAlign.center,
                                            textColor: whiteColor,
                                            textSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                    isFromLogin == false
                        ? SizedBox(
                            height: 2.h,
                          )
                        : const SizedBox.shrink(),
                    onboardingController.pageIndex.value == 0 ||
                            onboardingController.pageIndex.value == 1
                        ? const SizedBox.shrink()
                        : onboardingController.pageIndex.value == 4
                            ? Container()
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image(
                                    image: const AssetImage(
                                        "assets/images/ic_one_selected.png"),
                                    height: 2.5.h,
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Image(
                                    image: AssetImage(onboardingController
                                                .pageIndex.value >=
                                            1
                                        ? "assets/images/ic_two_selected.png"
                                        : "assets/images/ic_two_unselected.png"),
                                    height: 2.5.h,
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Image(
                                    image: AssetImage(onboardingController
                                                .pageIndex.value >=
                                            2
                                        ? "assets/images/ic_three_selected.png"
                                        : "assets/images/ic_three_unselected.png"),
                                    height: 2.5.h,
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Image(
                                    image: AssetImage(onboardingController
                                                .pageIndex.value >=
                                            3
                                        ? "assets/images/ic_four_selected.png"
                                        : "assets/images/ic_four_unselected.png"),
                                    height: 2.5.h,
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Container(
                                    height: 2.5.h,
                                    width: 2.5.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: onboardingController
                                                    .pageIndex.value >=
                                                4
                                            ? pinkColor
                                            : null,
                                        border: Border.all(color: pinkColor)),
                                    child: Center(
                                        child: CustomText(
                                      text: "5",
                                      textColor: onboardingController
                                                  .pageIndex.value >=
                                              4
                                          ? whiteColor
                                          : pinkColor,
                                      textSize: 10,
                                      fontWeight: FontWeight.w600,
                                    )),
                                  ),
                                  // SizedBox(
                                  //   width: 2.w,
                                  // ),
                                  // Container(
                                  //   height: 2.5.h,
                                  //   width: 2.5.h,
                                  //   decoration: BoxDecoration(
                                  //       shape: BoxShape.circle,
                                  //       border: Border.all(color: pinkColor)),
                                  //   child: Center(
                                  //       child: CustomText(
                                  //     text: "6",
                                  //     textColor: pinkColor,
                                  //     textSize: 10,
                                  //     fontWeight: FontWeight.w600,
                                  //   )),
                                  // ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  // if (onboardingController
                                  //         .pageIndex.value !=
                                  //     5)
                                  //   InkWell(
                                  //     onTap: () {
                                  //       // clear data
                                  //       clearAllFields();
                                  //       onboardingController
                                  //           .pageController.value
                                  //           .jumpToPage(0);
                                  //     },
                                  //     child: CustomText(
                                  //       text: "Reset",
                                  //       textSize: 12,
                                  //       textColor: whiteColor,
                                  //       underline: true,
                                  //     ),
                                  //   ),
                                ],
                              ),
                  ],
                );
              }),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: PageView(
                    controller: pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      onboardingController.pageIndex.value = index;
                    },
                    children: [
                      SingleChildScrollView(child: pageOne()),
                      SingleChildScrollView(child: pageTwo()),
                      SingleChildScrollView(
                        child: CertificateUploadPage(
                          jumpToPage: jumpToPage,
                          id: userModel.id ?? "",
                          userToken: userToken,
                          pageController: pageController,
                        ),
                      ),
                      SingleChildScrollView(child: pageThree()),
                      SingleChildScrollView(child: pageFifth()),

                      // pageFourth(),
                      // pageFifth()
                    ]),
              ),
            ],
          ),
        ),
      )),
    );
  }

  pageOne() {
    bool isPrivilegedRole = isFromLogin == false;
    // print("isPrivilegedRole $isPrivilegedRole");
    // userModel.userRole == "superAdmin" ||
    //     userModel.userRole == "admin" ||
    //     userModel.userRole == "coordinator";
    return Obx(() => Column(
          children: [
            Obx(() {
              return Column(
                children: [
                  isFromLogin == false
                      ? CustomText(
                          text: "Add new Contractor".toUpperCase(),
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          textSize: 14,
                        )
                      : Column(
                          children: [
                            CustomText(
                              text:
                                  "Welcome Aboard to showphaze!".toUpperCase(),
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              textSize: 14,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            if (onboardingController.pageIndex.value != 2)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: CustomText(
                                  text:
                                      "Our app is your all-in-one solution for scheduling and staying informed. Use it to share your experience, certifications, goals, former roles, references, and career highlights. Plus, showcase your gear knowledge to shine bright.",
                                  fontWeight: FontWeight.w300,
                                  textAlign: TextAlign.center,
                                  textColor: whiteColor,
                                  textSize: 12,
                                ),
                              ),
                          ],
                        ),
                  isFromLogin == false
                      ? SizedBox(
                          height: 2.h,
                        )
                      : const SizedBox.shrink(),
                  onboardingController.pageIndex.value == 4
                      ? Container()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image(
                              image: const AssetImage(
                                  "assets/images/ic_one_selected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 1
                                      ? "assets/images/ic_two_selected.png"
                                      : "assets/images/ic_two_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(onboardingController
                                          .pageIndex.value >=
                                      2
                                  ? "assets/images/ic_three_selected.png"
                                  : "assets/images/ic_three_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Image(
                              image: AssetImage(
                                  onboardingController.pageIndex.value >= 3
                                      ? "assets/images/ic_four_selected.png"
                                      : "assets/images/ic_four_unselected.png"),
                              height: 2.5.h,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Container(
                              height: 2.5.h,
                              width: 2.5.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      onboardingController.pageIndex.value >= 4
                                          ? pinkColor
                                          : null,
                                  border: Border.all(color: pinkColor)),
                              child: Center(
                                  child: CustomText(
                                text: "5",
                                textColor:
                                    onboardingController.pageIndex.value >= 4
                                        ? whiteColor
                                        : pinkColor,
                                textSize: 10,
                                fontWeight: FontWeight.w600,
                              )),
                            ),
                            // SizedBox(
                            //   width: 2.w,
                            // ),
                            // Container(
                            //   height: 2.5.h,
                            //   width: 2.5.h,
                            //   decoration: BoxDecoration(
                            //       shape: BoxShape.circle,
                            //       border: Border.all(color: pinkColor)),
                            //   child: Center(
                            //       child: CustomText(
                            //     text: "6",
                            //     textColor: pinkColor,
                            //     textSize: 10,
                            //     fontWeight: FontWeight.w600,
                            //   )),
                            // ),
                            SizedBox(
                              width: 2.w,
                            ),
                            // if (onboardingController.pageIndex.value != 5)
                            //   InkWell(
                            //     onTap: () {
                            //       // clear data
                            //       clearAllFields();
                            //       onboardingController.pageController.value
                            //           .jumpToPage(0);
                            //     },
                            //     child: CustomText(
                            //       text: "Reset",
                            //       textSize: 12,
                            //       textColor: whiteColor,
                            //       underline: true,
                            //     ),
                            //   ),
                          ],
                        ),
                ],
              );
            }),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xffD175B6)),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                children: [
                  SizedBox(
                    height: 1.h,
                  ),
                  // CustomText(
                  //   text: jumpToPage == 8
                  //       ? "Enter contractor Information"
                  //       : "Start shaping your professional profile!",
                  //   fontWeight: FontWeight.w400,
                  //   textAlign: TextAlign.center,
                  //   textColor: whiteColor,
                  //   textSize: 12,
                  // ),

                  // Tab Bar - conditionally show based on toggle
                  // Obx(() {
                  //   // Access observable first to register dependency
                  //   final isThirdParty =
                  //       onboardingController.isThirdPartyContractor.value;
                  //   if (isContractorTypeLocked) return const SizedBox.shrink();
                  //   return !isThirdParty
                  //       ? Container(
                  //           height: 5.h,
                  //           decoration: BoxDecoration(
                  //               border: Border.all(color: pinkColor, width: 2),
                  //               borderRadius: BorderRadius.circular(5)),
                  //           child: TabBar(
                  //               indicatorSize: TabBarIndicatorSize.tab,
                  //               labelStyle: TextStyle(
                  //                   fontSize: isTab() ? 8.sp : 10.sp,
                  //                   fontWeight: FontWeight.w500,
                  //                   fontFamily: "Kanit"),
                  //               dividerColor: pinkColor,
                  //               indicator: const BoxDecoration(
                  //                 color: pinkColor,
                  //               ),
                  //               onTap: (index) {
                  //                 if (index == 0) {
                  //                   onboardingController.isVendor.value = false;
                  //                 } else {
                  //                   onboardingController.isVendor.value = true;
                  //                 }
                  //               },
                  //               labelColor: whiteColor,
                  //               unselectedLabelColor: whiteColor,
                  //               controller: tabController,
                  //               tabs: const [
                  //                 Tab(text: '1099 / W2 Contractor'),
                  //                 Tab(text: 'Vendor Contractor'),
                  //               ]),
                  //         )
                  //       : Container(
                  //           height: 5.h,
                  //           decoration: BoxDecoration(
                  //               border: Border.all(color: pinkColor, width: 2),
                  //               borderRadius: BorderRadius.circular(5)),
                  //           child: TabBar(
                  //               indicatorSize: TabBarIndicatorSize.tab,
                  //               labelStyle: TextStyle(
                  //                   fontSize: isTab() ? 8.sp : 10.sp,
                  //                   fontWeight: FontWeight.w500,
                  //                   fontFamily: "Kanit"),
                  //               dividerColor: pinkColor,
                  //               indicator: const BoxDecoration(
                  //                 color: pinkColor,
                  //               ),
                  //               onTap: (index) {
                  //                 // Add this missing onTap handler
                  //                 // if (index == 0) {
                  //                 //   // 3rd Party Contractor tab
                  //                 //   onboardingController.isVendor.value = true;
                  //                 // } else {
                  //                 //   // Outsourced Contractor tab
                  //                 //   onboardingController.isVendor.value =
                  //                 //       true; // or false, depending on your business logic
                  //                 // }
                  //                 setState(() {
                  //                   showCompanyDropdown = false;
                  //                   // This will trigger immediate UI refresh
                  //                 });
                  //                 onboardingController
                  //                     .filteredThirdPartyContractors
                  //                     .clear();
                  //               },
                  //               labelColor: whiteColor,
                  //               unselectedLabelColor: whiteColor,
                  //               controller: tabController,
                  //               tabs: const [
                  //                 Tab(text: '3rd Party Contractor'),
                  //                 Tab(text: 'Outsourced Contractor'),
                  //               ]),
                  //         );
                  // }),

                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: nameController,
                          heading: "Legal Name",
                          headingTrailing: Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Tooltip(
                              decoration: BoxDecoration(
                                color: blackColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: pinkColor),
                              ),
                              triggerMode: TooltipTriggerMode.tap,
                              richMessage: const TextSpan(
                                children: [
                                  TextSpan(
                                    text: "Legal Name ",
                                    style: TextStyle(
                                        color: nameColor, fontSize: 14),
                                  ),
                                  TextSpan(
                                    text:
                                        "(should match with government issued id)",
                                    style: TextStyle(
                                        color: whiteColor, fontSize: 14),
                                  ),
                                ],
                              ),
                              child:
                                  Icon(Icons.info_outline, color: whiteColor),
                            ),
                          ),
                          hintText: "Legal First Name",
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          // maxLength: 30,
                        ),
                      ),
                      SizedBox(
                        width: 2.h,
                      ),
                      Expanded(
                        child: CustomTextField(
                          heading: "  ",
                          controller: lastNameController,
                          hintText: "Legal Last Name",
                          textInputType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          // maxLength: 30,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: middleNameController,
                    heading: "Legal Middle Name",
                    showOptional: true,
                    hintText: "Legal Middle Name",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  // SizedBox(
                  //   height: 1.h,
                  // ),
                  // if (jumpToPage == 8)
                  //   CustomTextField(
                  //     controller: workerIdAdpController,
                  //     heading: "Contractor ID",
                  //     hintText: "Contractor ID",
                  //     textInputType: TextInputType.text,
                  //     textInputAction: TextInputAction.next,
                  //      isDisableText: true,
                  //             enabled: false,
                  //   ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: preferredNameController,
                    heading: "Preferred Name",
                    hintText: "Enter preferred name",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    showOptional: true,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  // Contractor Type Dropdown - only for admin/add contractor flow
                  if (isFromLogin == false)
                    Column(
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
                        SizedBox(height: 0.5.h),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: whiteColor),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton2<String>(
                              isDense: true,
                              isExpanded: true,
                              value: selectedContractorType,
                              dropdownStyleData: DropdownStyleData(
                                decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.black,
                                ),
                              ),
                              hint: const CustomText(
                                text: "Select contractor type",
                                textSize: 10,
                                textColor: Colors.grey,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: '1099',
                                  child: CustomText(
                                    text: '1099',
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'w2',
                                  child: CustomText(
                                    text: 'W2',
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'V.C.',
                                  child: CustomText(
                                    text: 'Vendor Contractor',
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'thirdParty',
                                  child: CustomText(
                                    text: '3rd Party',
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'outSource',
                                  child: CustomText(
                                    text: 'Outsourced',
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedContractorType = value;
                                });
                                sendOnboardingLink.value = false;
                                if (value == 'V.C.' || value == 'w2') {
                                  onboardingController.isVendor.value = true;
                                } else if (value == 'thirdParty' ||
                                    value == 'outSource') {
                                  onboardingController
                                      .isThirdPartyContractor.value = true;
                                } else {
                                  onboardingController.isVendor.value = false;
                                  onboardingController
                                      .isThirdPartyContractor.value = false;
                                }

                                if (value == 'outSource') {
                                  onboardingController
                                      .fetchThirdPartyContractors();
                                }
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 1.h),
                      ],
                    ),
                  if (isFromLogin == false &&
                      (selectedContractorType == '1099' ||
                          selectedContractorType == 'V.C.'))
                    Column(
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
                    ),

                  //         onboardingController.isThirdPartyContractor.value)
                  //     ? Column(
                  //         children: [
                  //           // Company Name field with dropdown for Outsourced Contractor
                  //           if (onboardingController
                  //                   .isThirdPartyContractor.value &&
                  //               tabController.index == 1)
                  //             Column(
                  //               crossAxisAlignment: CrossAxisAlignment.start,
                  //               children: [
                  //                 Text(
                  //                   "Company Name",
                  //                   style: TextStyle(
                  //                     color: Colors.white,
                  //                     fontWeight: FontWeight.w300,
                  //                     fontSize: 12.sp,
                  //                   ),
                  //                 ),
                  //                 SizedBox(height: .5.h),
                  //                 Container(
                  //                   decoration: BoxDecoration(
                  //                     borderRadius: BorderRadius.circular(5),
                  //                     border: Border.all(color: whiteColor),
                  //                   ),
                  //                   child: Column(
                  //                     children: [
                  //                       TextFormField(
                  //                         controller: companyNameController,
                  //                         style: TextStyle(
                  //                           color: Colors.white,
                  //                           fontSize: isTab() ? 8.sp : 12.sp,
                  //                           fontWeight: FontWeight.w400,
                  //                         ),
                  //                         decoration: InputDecoration(
                  //                           border: InputBorder.none,
                  //                           hintText: "Search business name",
                  //                           hintStyle: TextStyle(
                  //                             color: Colors.grey,
                  //                             fontSize: isTab() ? 8.sp : 12.sp,
                  //                             fontWeight: FontWeight.w400,
                  //                           ),
                  //                           contentPadding:
                  //                               const EdgeInsets.symmetric(
                  //                             horizontal: 15,
                  //                             vertical: 12,
                  //                           ),
                  //                           suffixIcon: const Icon(
                  //                             Icons.arrow_drop_down,
                  //                             color: Colors.white,
                  //                           ),
                  //                         ),
                  //                         onChanged: (value) {
                  //                           // Only filter if dropdown is already open
                  //                           if (showCompanyDropdown) {
                  //                             onboardingController
                  //                                 .filterThirdPartyContractors(
                  //                                     value);
                  //                           }
                  //                         },
                  //                         onTap: () {
                  //                           // Always show dropdown when user taps the field on Outsourced Contractor tab
                  //                           if (tabController.index == 1) {
                  //                             setState(() {
                  //                               showCompanyDropdown = true;
                  //                             });

                  //                             // Always fetch data to ensure fresh results
                  //                             onboardingController
                  //                                 .fetchThirdPartyContractors();
                  //                           }
                  //                         },
                  //                       ),
                  //                       if (showCompanyDropdown)
                  //                         Obx(() => onboardingController
                  //                                 .isLoadingThirdParty.value
                  //                             ? Container(
                  //                                 constraints:
                  //                                     const BoxConstraints(
                  //                                         maxHeight: 100),
                  //                                 decoration: BoxDecoration(
                  //                                   border: Border(
                  //                                     top: BorderSide(
                  //                                         color: Colors
                  //                                             .grey.shade300),
                  //                                   ),
                  //                                 ),
                  //                                 child: const Center(
                  //                                   child: Padding(
                  //                                     padding:
                  //                                         EdgeInsets.all(20.0),
                  //                                     child:
                  //                                         CircularProgressIndicator(
                  //                                       color: Colors.white,
                  //                                       strokeWidth: 2.0,
                  //                                     ),
                  //                                   ),
                  //                                 ),
                  //                               )
                  //                             : onboardingController
                  //                                     .filteredThirdPartyContractors
                  //                                     .isNotEmpty
                  //                                 ? Container(
                  //                                     constraints:
                  //                                         const BoxConstraints(
                  //                                             maxHeight: 200),
                  //                                     decoration: BoxDecoration(
                  //                                       border: Border(
                  //                                         top: BorderSide(
                  //                                             color: Colors.grey
                  //                                                 .shade300),
                  //                                       ),
                  //                                     ),
                  //                                     child: ListView.builder(
                  //                                       shrinkWrap: true,
                  //                                       itemCount:
                  //                                           onboardingController
                  //                                               .filteredThirdPartyContractors
                  //                                               .length,
                  //                                       itemBuilder:
                  //                                           (context, index) {
                  //                                         final contractor =
                  //                                             onboardingController
                  //                                                     .filteredThirdPartyContractors[
                  //                                                 index];
                  //                                         return ListTile(
                  //                                           dense: true,
                  //                                           title: Text(
                  //                                             contractor
                  //                                                     .companyName ??
                  //                                                 "",
                  //                                             style:
                  //                                                 const TextStyle(
                  //                                               color: Colors
                  //                                                   .white,
                  //                                               fontSize: 12,
                  //                                             ),
                  //                                           ),
                  //                                           onTap: () {
                  //                                             companyNameController
                  //                                                 .text = contractor
                  //                                                     .companyName ??
                  //                                                 "";
                  //                                             onboardingController
                  //                                                     .selectedThirdPartyContractor
                  //                                                     .value =
                  //                                                 contractor;
                  //                                             onboardingController
                  //                                                 .filteredThirdPartyContractors
                  //                                                 .clear();
                  //                                             setState(() {
                  //                                               showCompanyDropdown =
                  //                                                   false;
                  //                                             });
                  //                                             FocusScope.of(
                  //                                                     context)
                  //                                                 .unfocus();
                  //                                           },
                  //                                         );
                  //                                       },
                  //                                     ),
                  //                                   )
                  //                                 : Container(
                  //                                     constraints:
                  //                                         const BoxConstraints(
                  //                                             maxHeight: 50),
                  //                                     decoration: BoxDecoration(
                  //                                       border: Border(
                  //                                         top: BorderSide(
                  //                                             color: Colors.grey
                  //                                                 .shade300),
                  //                                       ),
                  //                                     ),
                  //                                     child: const Center(
                  //                                       child: Padding(
                  //                                         padding:
                  //                                             EdgeInsets.all(
                  //                                                 15.0),
                  //                                         child: Text(
                  //                                           "No companies found",
                  //                                           style: TextStyle(
                  //                                             color:
                  //                                                 Colors.grey,
                  //                                             fontSize: 12,
                  //                                           ),
                  //                                         ),
                  //                                       ),
                  //                                     ),
                  //                                   )),
                  //                     ],
                  //                   ),
                  //                 ),
                  //               ],
                  //             )
                  //           else
                  //             // Regular company name field for other cases
                  //             CustomTextField(
                  //               controller: companyNameController,
                  //               heading: "Company Name",
                  //               hintText: "Enter your business name",
                  //               textInputType: TextInputType.text,
                  //               maxLength: 30,
                  //               textInputAction: TextInputAction.next,
                  //               showOptional: false,
                  //             ),
                  //           SizedBox(height: 1.h),
                  //         ],
                  //       )
                  //     : const SizedBox()),
                  Obx(() => (onboardingController.isVendor.value ||
                          onboardingController.isThirdPartyContractor.value)
                      ? Column(
                          children: [
                            if (selectedContractorType == 'outSource')
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Company Name",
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
                                    child: Column(
                                      children: [
                                        TextFormField(
                                          controller: companyNameController,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: isTab() ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            hintText: "Search business name",
                                            hintStyle: TextStyle(
                                              color: Colors.grey,
                                              fontSize: isTab() ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 15,
                                              vertical: 12,
                                            ),
                                            suffixIcon: const Icon(
                                              Icons.arrow_drop_down,
                                              color: Colors.white,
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
                                            setState(() {
                                              showCompanyDropdown = true;
                                            });
                                            onboardingController
                                                .fetchThirdPartyContractors();
                                          },
                                        ),
                                        if (showCompanyDropdown)
                                          Obx(() => onboardingController
                                                  .isLoadingThirdParty.value
                                              ? Container(
                                                  constraints:
                                                      const BoxConstraints(
                                                          maxHeight: 100),
                                                  decoration: BoxDecoration(
                                                    border: Border(
                                                        top: BorderSide(
                                                            color: Colors.grey
                                                                .shade300)),
                                                  ),
                                                  child: const Center(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsets.all(20.0),
                                                      child:
                                                          CircularProgressIndicator(
                                                              color:
                                                                  Colors.white,
                                                              strokeWidth: 2.0),
                                                    ),
                                                  ),
                                                )
                                              : onboardingController
                                                      .filteredThirdPartyContractors
                                                      .isNotEmpty
                                                  ? Container(
                                                      constraints:
                                                          const BoxConstraints(
                                                              maxHeight: 200),
                                                      decoration: BoxDecoration(
                                                        border: Border(
                                                            top: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300)),
                                                      ),
                                                      child: ListView.builder(
                                                        shrinkWrap: true,
                                                        itemCount:
                                                            onboardingController
                                                                .filteredThirdPartyContractors
                                                                .length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          final contractor =
                                                              onboardingController
                                                                      .filteredThirdPartyContractors[
                                                                  index];
                                                          return ListTile(
                                                            dense: true,
                                                            title: Text(
                                                                contractor
                                                                        .companyName ??
                                                                    "",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                    fontSize:
                                                                        12)),
                                                            onTap: () {
                                                              companyNameController
                                                                  .text = contractor
                                                                      .companyName ??
                                                                  "";
                                                              onboardingController
                                                                      .selectedThirdPartyContractor
                                                                      .value =
                                                                  contractor;
                                                              onboardingController
                                                                  .filteredThirdPartyContractors
                                                                  .clear();
                                                              setState(() {
                                                                showCompanyDropdown =
                                                                    false;
                                                              });
                                                              FocusScope.of(
                                                                      context)
                                                                  .unfocus();
                                                            },
                                                          );
                                                        },
                                                      ),
                                                    )
                                                  : Container(
                                                      constraints:
                                                          const BoxConstraints(
                                                              maxHeight: 50),
                                                      decoration: BoxDecoration(
                                                        border: Border(
                                                            top: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300)),
                                                      ),
                                                      child: const Center(
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  15.0),
                                                          child: Text(
                                                              "No companies found",
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .grey,
                                                                  fontSize:
                                                                      12)),
                                                        ),
                                                      ),
                                                    )),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  CustomTextField(
                                    controller: companyNameController,
                                    heading: "Company Name",
                                    hintText: "Enter your business name",
                                    textInputType: TextInputType.text,
                                    // maxLength: 30,
                                    textInputAction: TextInputAction.next,
                                    showOptional: selectedContractorType ==
                                            'w2' ||
                                        (isFromLogin &&
                                            prefilledContractorType != 'V.C.'),
                                  ),
                                  CustomTextField(
                                    controller: einController,
                                    heading: "EIN",
                                    hintText: "Enter EIN",
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    showOptional: true,
                                  ),
                                ],
                              ),
                            SizedBox(height: 1.h),
                          ],
                        )
                      : const SizedBox()),

                  CustomTextField(
                    controller: emailController,
                    heading: "Email",
                    hintText: "Enter your email",
                    textInputType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    maxLines: 1,
                    // maxLength: 30,
                    enabled: !isEmailPrefilled,
                    // isDisableText: isEmailPrefilled,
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
                    enabled: !isPhoneNumberPrefilled,
                    // isDisableText: isPhoneNumberPrefilled,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: addressController,
                    heading: "Mailing Address",
                    hintText: "Enter your address to receive mails",
                    textInputType: TextInputType.text,
                    // maxLength: 100,
                    showOptional: (isFromLogin == false),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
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
                                  // Spacer(),
                                  Visibility(
                                    visible: (isFromLogin == false),
                                    child: Text(
                                      " (Optional)",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w300,
                                        fontSize: isTab() ? 10.sp : 8.sp,
                                      ),
                                    ),
                                  ),
                                ],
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
                                  log("placeDetails$prediction");
                                  onboardingController.lat.value =
                                      prediction.lat ?? "";
                                  onboardingController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              onboardingController.lat.value),
                                          double.parse(
                                              onboardingController.long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];

                                    if (place.locality.toString().isNotEmpty) {
                                      cityController.text =
                                          place.locality ?? "";
                                    } else {
                                      cityController.text =
                                          place.administrativeArea ?? "";
                                    }
                                    if (place.country == 'Saudi Arabia') {
                                      cityController.text = 'Riyadh';
                                    }
                                    // stateController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    postalCodeController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                itemClick: (Prediction prediction) async {
                                  // final fullAddress = prediction.description ?? "";
                                  // final parts = fullAddress.split(',');

                                  // // Set Address Line 1 to the first part of the address.
                                  // venueAddress1Controller.text =
                                  //     parts.isNotEmpty ? parts[0].trim() : "";

                                  cityController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset: cityController.text.length),
                                  );
                                },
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
                          // maxLength: 30,
                          textInputAction: TextInputAction.next,
                          showOptional: (isFromLogin == false),
                        )),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: postalCodeController,
                    heading: "Zip",
                    hintText: "Enter your zip code",
                    textInputType: TextInputType.text,
                    // maxLength: 30,
                    textInputAction: TextInputAction.next,
                    showOptional: (isFromLogin == false),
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
                                // Auto-calculate age from date of birth
                                DateTime today = DateTime.now();
                                int age = today.year - date.year;
                                if (today.month < date.month ||
                                    (today.month == date.month &&
                                        today.day < date.day)) {
                                  age--;
                                }
                                ageController.text = age.toString();
                              },
                            );
                          },
                          child: CustomTextField(
                            enabled: false,
                            controller: birthDateController,
                            heading: "Date of Birth",
                            hintText: "MM/DD/YYYY",
                            textInputAction: TextInputAction.next,
                            showOptional: (isFromLogin == false),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 1.5.h,
                      ),
                      if (isFromLogin == false)
                        Expanded(
                            child: CustomTextField(
                          controller: ageController,
                          heading: "Age",
                          hintText: "Age",
                          textInputType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          enabled: false,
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
                    showOptional: (isFromLogin == false),
                  ),

                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: emergencyContactNumberController,
                    heading: "Emergency Contact Number",
                    hintText: "XXX-XXX-XXXX",
                    textInputType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 12,
                    showOptional: (isFromLogin == false),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  // PreferredAirportsInput(
                  //   googleApiKey: ApiUrls.googleBaseUrl,
                  //   selectedPlaces: onboardingController.selectedPlaces,
                  // ),
                  PreferredAirportsInput(
                    heading: "Preferred Local Airports",
                    selectedAirports: onboardingController.localAirports,
                  ),
                  PreferredAirportsInput(
                    heading: "Additional Airports",
                    showTooltip: true,
                    selectedAirports: onboardingController.additionalAirports,
                  ),

                  // Row(
                  //   children: [
                  //     InkWell(
                  //       onTap: () {
                  //         onboardingController.isVendor.value =
                  //             !onboardingController.isVendor.value;
                  //       },
                  //       child: Row(
                  //         crossAxisAlignment: CrossAxisAlignment.center,
                  //         mainAxisSize: MainAxisSize.min,
                  //         children: [
                  //           onboardingController.isVendor.value
                  //               ? Image(
                  //                   image: const AssetImage(
                  //                       "assets/images/ic_pink_check_box.png"),
                  //                   height: 2.5.h,
                  //                 )
                  //               : Container(
                  //                   height: 2.5.h,
                  //                   width: 2.5.h,
                  //                   decoration: BoxDecoration(
                  //                       border: Border.all(color: pinkColor),
                  //                       borderRadius: BorderRadius.circular(4)),
                  //                 ),
                  //           SizedBox(
                  //             width: 2.w,
                  //           ),
                  //           CustomText(
                  //             text: "Are You a Vendor Contractor?",
                  //             textColor: whiteColor,
                  //             textSize: 12,
                  //             fontWeight: FontWeight.w300,
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // ),

                  SizedBox(
                    height: 1.h,
                  ),

                  SizedBox(
                    height: 1.h,
                  ),
                  if (!onboardingController.isThirdPartyContractor.value)
                    Row(
                      children: [
                        // Expanded(
                        //     child: Column(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     CustomText(
                        //       text: "Select Option",
                        //       textSize: 12,
                        //       fontWeight: FontWeight.w300,
                        //       textColor: whiteColor,
                        //     ),
                        //     SizedBox(
                        //       height: 1.h,
                        //     ),
                        //     InkWell(
                        //       onTap: () {
                        //         onboardingController.radioOption.value = 0;
                        //       },
                        //       child: Row(
                        //         children: [
                        //           Container(
                        //               height: 2.2.h,
                        //               width: 2.2.h,
                        //               decoration: BoxDecoration(
                        //                   shape: BoxShape.circle,
                        //                   border: Border.all(
                        //                       color: onboardingController
                        //                                   .radioOption.value ==
                        //                               0
                        //                           ? pinkColor
                        //                           : whiteColor,
                        //                       width: 1.5)),
                        //               padding: const EdgeInsets.all(3),
                        //               child: Container(
                        //                 height: 2.h,
                        //                 width: 2.h,
                        //                 decoration: BoxDecoration(
                        //                     shape: BoxShape.circle,
                        //                     color: onboardingController
                        //                                 .radioOption.value ==
                        //                             0
                        //                         ? pinkColor
                        //                         : Colors.transparent),
                        //               )),
                        //           CustomText(
                        //             text: "  Own Company",
                        //             textSize: 12,
                        //             fontWeight: FontWeight.w300,
                        //             textColor:
                        //                 onboardingController.radioOption.value == 0
                        //                     ? pinkColor
                        //                     : whiteColor,
                        //           )
                        //         ],
                        //       ),
                        //     ),
                        //     SizedBox(
                        //       height: 1.h,
                        //     ),
                        //     InkWell(
                        //       onTap: () {
                        //         onboardingController.radioOption.value = 1;
                        //       },
                        //       child: Row(
                        //         children: [
                        //           Container(
                        //               height: 2.2.h,
                        //               width: 2.2.h,
                        //               decoration: BoxDecoration(
                        //                   shape: BoxShape.circle,
                        //                   border: Border.all(
                        //                       color: onboardingController
                        //                                   .radioOption.value ==
                        //                               1
                        //                           ? pinkColor
                        //                           : whiteColor,
                        //                       width: 1.5)),
                        //               padding: const EdgeInsets.all(3),
                        //               child: Container(
                        //                 height: 2.h,
                        //                 width: 2.h,
                        //                 decoration: BoxDecoration(
                        //                     shape: BoxShape.circle,
                        //                     color: onboardingController
                        //                                 .radioOption.value ==
                        //                             1
                        //                         ? pinkColor
                        //                         : Colors.transparent),
                        //               )),
                        //           CustomText(
                        //             text: "  Work Individual",
                        //             textSize: 12,
                        //             fontWeight: FontWeight.w300,
                        //             textColor:
                        //                 onboardingController.radioOption.value == 1
                        //                     ? pinkColor
                        //                     : whiteColor,
                        //           )
                        //         ],
                        //       ),
                        //     ),
                        //   ],
                        // )),
                        Expanded(child: Obx(() {
                          return Column(
                            children: [
                              Row(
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
                                    width: 4.w,
                                  ),
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          CustomText(
                                            text: "Upload Photo",
                                            textSize: 12,
                                            fontWeight: FontWeight.w300,
                                            textColor: whiteColor,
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
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const CustomText(
                                        text: "Upload Resume",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: whiteColor,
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
                                            border:
                                                Border.all(color: whiteColor),
                                            borderRadius:
                                                BorderRadius.circular(5),
                                          ),
                                          alignment: Alignment.centerLeft,
                                          child: CustomText(
                                            text: onboardingController
                                                    .resumeFile
                                                    .value
                                                    .path
                                                    .isNotEmpty
                                                ? onboardingController
                                                    .resumeFile.value.path
                                                    .split('/')
                                                    .last
                                                : "Upload resume in PDF format only",
                                            textColor: whiteColor,
                                            maxlines: 1,
                                            textSize: 10,
                                          ),
                                        ),
                                      ),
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
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const CustomText(
                                        text: "Certificate Of Insurence",
                                        textSize: 12,
                                        fontWeight: FontWeight.w300,
                                        textColor: whiteColor,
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
                                            border:
                                                Border.all(color: whiteColor),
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
                                                : "Upload certificate in PDF format only",
                                            textColor: whiteColor,
                                            maxlines: 1,
                                            textSize: 10,
                                          ),
                                        ),
                                      ),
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
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              if (isPrivilegedRole)
                                Obx(() {
                                  if (!onboardingController
                                          .isThirdPartyContractor.value &&
                                      selectedContractorType != null &&
                                      selectedContractorType!.isNotEmpty &&
                                      selectedContractorType != "w2") {
                                    return SendOnboardingLinkWidget(
                                      contractorType: selectedContractorType!,
                                      sendOnboardingLink:
                                          sendOnboardingLink.value,
                                      onChanged: (val) => sendOnboardingLink
                                          .value = val ?? false,
                                      padding: const EdgeInsets.only(top: 8.0),
                                      textSize: 12.0,
                                      linkMessageTextSize: 16.0,
                                      useCheckbox: true,
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }),
                            ],
                          );
                        }))
                      ],
                    ),
                  // Terms and Conditions
                  SizedBox(
                    height: 2.h,
                  ),
                  if (!isPrivilegedRole)
                    SizedBox(
                      width: 90.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              onboardingController.isTerms.value =
                                  !onboardingController.isTerms.value;
                            },
                            child: onboardingController.isTerms.value
                                ? Image(
                                    image: const AssetImage(
                                        "assets/images/ic_pink_check_box.png"),
                                    height: 2.5.h,
                                  )
                                : Container(
                                    height: 2.5.h,
                                    width: 2.5.h,
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Expanded(
                            child: RichText(
                              textAlign: TextAlign.start,
                              text: TextSpan(
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w300,
                                ),
                                children: [
                                  const TextSpan(text: "I accept the "),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 0),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        launchUrl(Uri.parse(
                                            "https://dev-app.showphaze.com/terms-and-conditions"));
                                      },
                                      child: const CustomText(
                                        text: "Terms and Conditions",
                                        textColor: nameColor,
                                        textSize: 11,
                                        underline: true,
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: " and "),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 0),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        launchUrl(Uri.parse(
                                            "https://dev-app.showphaze.com/privacy-policy"));
                                      },
                                      child: const CustomText(
                                        text: "Privacy Policy",
                                        textColor: nameColor,
                                        textSize: 11,
                                        underline: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    height: 2.h,
                  ),
                  if (!isPrivilegedRole)
                    SizedBox(
                      width: 90.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              onboardingController.isSmsPermissionStatus.value =
                                  !onboardingController
                                      .isSmsPermissionStatus.value;
                            },
                            child: onboardingController
                                    .isSmsPermissionStatus.value
                                ? Image(
                                    image: const AssetImage(
                                        "assets/images/ic_pink_check_box.png"),
                                    height: 2.5.h,
                                  )
                                : Container(
                                    height: 2.5.h,
                                    width: 2.5.h,
                                    decoration: BoxDecoration(
                                        border: Border.all(color: pinkColor),
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Expanded(
                            child: RichText(
                              textAlign: TextAlign.start,
                              text: TextSpan(
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w300,
                                ),
                                children: [
                                  const TextSpan(
                                    text:
                                        "I agree to receive SMS updates from ShowPhaze about my account, event schedule, and important service messages. Message and data rates may apply. I understand I can opt out anytime by replying STOP. View full",
                                  ),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 0),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        CustomWidgets.showSmsConsentDialog();
                                      },
                                      child: const CustomText(
                                        text: " SMS terms.",
                                        textColor: nameColor,
                                        textSize: 11,
                                        underline: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    height: 2.h,
                  ),
                  CustomButton(
                    onTap: isPrivilegedRole ||
                            (onboardingController.isTerms.value &&
                                onboardingController
                                    .isSmsPermissionStatus.value)
                        ? () {
                            if (!validate()) return;
                            hitPersonalInfoApi(isSaveAndClose: false);
                          }
                        : () {}, // do nothing if not accepted terms
                    color: isPrivilegedRole ||
                            (onboardingController.isTerms.value &&
                                onboardingController
                                    .isSmsPermissionStatus.value)
                        ? pinkColor
                        : lightWhiteColor,
                    // textColor: isPrivilegedRole ||
                    //         (onboardingController.isTerms.value &&
                    //             onboardingController.isSmsPermissionStatus.value)
                    //     ? whiteColor
                    //     : blackColor,
                    title: "Save and Continue",
                  ),
                  if (isPrivilegedRole)
                    SizedBox(
                      height: 2.h,
                    ),
                  if (isPrivilegedRole)
                    CustomButton(
                      onTap: isPrivilegedRole ||
                              (onboardingController.isTerms.value &&
                                  onboardingController
                                      .isSmsPermissionStatus.value)
                          ? () {
                              if (!validate()) return;
                              hitPersonalInfoApi(isSaveAndClose: true);
                            }
                          : () {}, // do nothing if not accepted terms
                      color: isPrivilegedRole ||
                              (onboardingController.isTerms.value &&
                                  onboardingController
                                      .isSmsPermissionStatus.value)
                          ? pinkColor
                          : lightWhiteColor,
                      // textColor: isPrivilegedRole ||
                      //         (onboardingController.isTerms.value &&
                      //             onboardingController.isSmsPermissionStatus.value)
                      //     ? whiteColor
                      //     : blackColor,
                      title: "Save and Close",
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            InkWell(
              onTap: () {
                if (isFromLogin == false) {
                  Get.back();
                } else {
                  Get.offAllNamed(Routes.loginOptionScreen);
                }
              },
              child: CustomText(
                text: isFromLogin == false ? "Go Back" : "Back To Login",
                textSize: 12,
                underline: true,
                textColor: whiteColor,
              ),
            ),
            SizedBox(
              height: 2.h,
            ),
          ],
        ));
  }

  hitPersonalInfoApi({required bool isSaveAndClose}) async {
    setState(() {
      showCompanyDropdown = false; // Hide dropdown when submitting
    });
    bool isPrivilegedRole = isFromLogin == false;
    // userModel.userRole == "superAdmin" ||
    //     userModel.userRole == "admin" ||
    //     userModel.userRole == "coordinator";
    if (!validate()) {
      return;
    }

    String deviceToken = await NotificationServices().getDeviceToken();
    List<Map<String, dynamic>> preferredAirports = onboardingController
        .localAirports
        .where((place) =>
            place.id != null && place.id.toString().trim().isNotEmpty)
        .map((place) {
      return {
        "Id": place.id, // "aiport Id"
        "radius": place.radius, // radius
      };
    }).toList();
    List<Map<String, dynamic>> additionalAirports = onboardingController
        .additionalAirports
        .where((place) =>
            place.id != null && place.id.toString().trim().isNotEmpty)
        .map((place) => {
              "Id": place.id,
              "radius": place.radius,
            })
        .toList();

//for if (jumpToPage == 8 && isFromLogin == false)
    if (selectedContractorType == 'thirdParty' ||
        selectedContractorType == 'outSource') {
      await hit3rdPartyContractorApi(isSaveAndClose: isSaveAndClose);
      return;
    }

    String? provisionalId = provisionalContractorId;
    String apiURL = provisionalId != null
        ? ApiUrls.signupTemporaryContractor
        : ApiUrls.personalInfoV6;

    // Determine contractorType based on prefilled data or current tab
    // String contractorType;
    // if (prefilledContractorType != null) {
    //   // If from link with prefilled data, use the prefilled value
    //   contractorType = prefilledContractorType!;
    // } else {
    //   // Normal flow without link
    //   if (onboardingController.isVendor.value) {
    //     // Vendor Contractor tab
    //     contractorType = "V.C.";
    //   } else {
    //     // 1099/W2 tab
    //     contractorType = "";
    //   }
    // }
    String contractorType;
    if (prefilledContractorType != null) {
      contractorType = prefilledContractorType!;
    } else if (isPrivilegedRole) {
      contractorType = selectedContractorType ?? "";
    } else {
      // Default flow: always vendor
      contractorType = "";
    }

    // Original logic for regular contractors (Text Data Only)
    Dio.FormData formData = Dio.FormData.fromMap({
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "middleName": middleNameController.text.trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "preferredName": preferredNameController.text.trim(),
      "mailingAddress": addressController.text.trim(),
      "mobile": numberController.text.trim().replaceAll("-", ""),
      "city": cityController.text.trim(),
      "state": stateController.text.trim(),
      "zipCode": postalCodeController.text.trim(),
      if (contractorType != "1099")
        "companyName": companyNameController.text.trim(),
      if (contractorType != "1099") "einNumber": einController.text.trim(),
      if (isFromLogin == false) "profileId": workerIdAdpController.text.trim(),
      if (isFromLogin == false &&
          (selectedContractorType == '1099' ||
              selectedContractorType == 'V.C.'))
        "workBookId": workBookIdController.text.trim(),
      "age": ageController.text.trim(),
      "dateOfBirth": birthDateController.text.trim(),
      "emergencyContactName": emergencyContactNameController.text.trim(),
      "emergencyContactNumber":
          emergencyContactNumberController.text.trim().replaceAll("-", ""),
      "ownCompany": onboardingController.isVendor.value,
      "workIndividual": !onboardingController.isVendor.value,
      if (contractorType.isNotEmpty) "contractorType": contractorType,
      if (contractorInviteData != null) "isInviteContractor": true,
      if (contractorInviteData != null && prefilledPositions != null)
        "positionIds": jsonEncode(prefilledPositions),
      "preferredAirportIds": jsonEncode(preferredAirports),
      "additionalAirportIds": jsonEncode(additionalAirports),
      "deviceToken": deviceToken,
      if (prefilledUserId != null)
        "existingContractorId": prefilledUserId
      else if (provisionalId != null)
        "existingContractorId": provisionalId,
      if (!isPrivilegedRole)
        "termsAcceptedAt": onboardingController.isTerms.value,
      if (!isPrivilegedRole)
        "smsPermissionStatus": onboardingController.isSmsPermissionStatus.value,
      if (isPrivilegedRole && sendOnboardingLink.value)
        "sendOnBoardingLink": sendOnboardingLink.value,
    });

    log("Form data: ${formData.fields}");
    CustomWidgets.showLoader();

    await DioClient().postMultipartApi(apiURL, formData).then((value) async {
      // CustomWidgets.hideLoader(); // Hide loader only after everything is done

      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );

        if (response.success ?? false) {
          if (value.data['emailDoesNotExist'] == true) {
            CustomWidgets.hideLoader(); // Hide loader if error dialog shown
            Get.dialog(
              AlertDialog(
                backgroundColor: blackColor,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: response.message.toString(),
                      textColor: whiteColor,
                      textSize: 12,
                      textAlign: TextAlign.center,
                      maxlines: 10,
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      title: "Resend",
                      color: pinkColor,
                      onTap: () {
                        Get.back();
                        String? contractorId = value.data['contractorId'];
                        if (contractorId != null) {
                          onboardingController.resendSignupLink(contractorId);
                        } else {
                          CustomWidgets.errorSnackBar(
                              content: "Contractor ID not found");
                        }
                      },
                      width: 40.w,
                      height: 40,
                      textSize: 12,
                    )
                  ],
                ),
              ),
              barrierDismissible: false,
            );
            return null;
          } else {
            // Upload files if present
            String userId = response.data?.id ?? "";
            bool hasImage =
                onboardingController.imageFile.value.path.isNotEmpty;
            // Assuming resumeFile exists in OnboardingController as per previous context
            // checking if resumeFile is available in OnboardingController, if not this line might need adjustment.
            // Based on previous turn's "view_code_item", resumeFile IS in OnboardingController.
            bool hasResume =
                onboardingController.resumeFile.value.path.isNotEmpty;
            bool hasCertificate =
                onboardingController.certificateFile.value.path.isNotEmpty;

            if ((hasImage || hasResume || hasCertificate) &&
                userId.isNotEmpty) {
              Dio.FormData uploadFormData = Dio.FormData.fromMap({
                "userId": userId,
              });

              if (hasImage) {
                uploadFormData.files.add(MapEntry(
                  "profileImage",
                  Dio.MultipartFile.fromFileSync(
                    onboardingController.imageFile.value.path,
                    filename: onboardingController.imageFile.value.path
                        .split('/')
                        .last,
                  ),
                ));
              }

              if (hasResume) {
                uploadFormData.files.add(MapEntry(
                  "resume",
                  Dio.MultipartFile.fromFileSync(
                    onboardingController.resumeFile.value.path,
                    filename: onboardingController.resumeFile.value.path
                        .split('/')
                        .last,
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

              await DioClient().patchMultipartApi(
                  ApiUrls.uploadProfileImageAndResume, uploadFormData);
            }

            CustomWidgets.hideLoader(); // Hide loader after potential uploads

            log("Response token ${response.data?.token}");
            setState(() {
              userToken = response.data?.token;
            });
            userModel =
                response.data ?? (isPrivilegedRole ? userModel : UserModel());
            OnboardingController.isDataSavedGlobal = true;
            if (isSaveAndClose) {
              Get.back();
            } else {
              pageController.jumpToPage(1);
            }
            if (!onboardingController.isDisableEmail.value) {
              // If it wasn't disabled before (new signup), disable it now?
              // The original code had two blocks, one setting isDisableEmail = true.
              // Replicating that logic:
              onboardingController.isDisableEmail.value = true;
            }
          }
        } else {
          CustomWidgets.hideLoader();
        }
      } else {
        CustomWidgets.hideLoader();
      }
    });
  }

  hit3rdPartyContractorApi({required bool isSaveAndClose}) async {
    List<Map<String, dynamic>> preferredAirports = onboardingController
        .localAirports
        .where((place) =>
            place.id != null && place.id.toString().trim().isNotEmpty)
        .map((place) {
      return {
        "Id": place.id,
        "radius": place.radius ?? 50,
      };
    }).toList();

    List<Map<String, dynamic>> additionalAirports = onboardingController
        .additionalAirports
        .where((place) =>
            place.id != null && place.id.toString().trim().isNotEmpty)
        .map((place) => {
              "Id": place.id,
              "radius": place.radius ?? 50,
            })
        .toList();

    // Determine contractor type and thirdPartyContractorId based on tab
    String contractorType;
    String? thirdPartyContractorId;

    // if (tabController.index == 0) {
    //   // 3rd Party Contractor tab
    //   contractorType = "thirdParty";
    //   thirdPartyContractorId = null;
    // } else {
    //   // Outsourced Contractor tab
    //   contractorType = "outSource";
    //   thirdPartyContractorId =
    //       onboardingController.selectedThirdPartyContractor.value?.id;
    // }
    if (selectedContractorType == 'thirdParty') {
      contractorType = "thirdParty";
      thirdPartyContractorId = null;
    } else {
      contractorType = "outSource";
      thirdPartyContractorId =
          onboardingController.selectedThirdPartyContractor.value?.id;
    }

    var formData = {
      "firstName": nameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "middleName": middleNameController.text.trim(),
      "preferredName": preferredNameController.text.trim(),
      "mobile": numberController.text.trim().replaceAll("-", ""),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "mailingAddress": addressController.text.trim(),
      "city": cityController.text.trim(),
      "state": stateController.text.trim(),
      "zipCode": postalCodeController.text.trim(),
      "companyName": companyNameController.text.trim(),
      if (selectedContractorType == 'thirdParty')
        "einNumber": einController.text.trim(),
      if (isFromLogin == false) "profileId": workerIdAdpController.text.trim(),
      "age": ageController.text.trim(),
      "dateOfBirth": birthDateController.text.trim(),
      "emergencyContactName": emergencyContactNameController.text.trim(),
      "emergencyContactNumber":
          emergencyContactNumberController.text.trim().replaceAll("-", ""),
      "thirdPartyContractorId": thirdPartyContractorId,
      "is3rdParty": true,
      "contractorType": contractorType,
      "preferredAirportIds": preferredAirports,
      "additionalAirportIds": additionalAirports,
      "CreatedBy": userModel.id ?? "",
    };

    log("3rd Party Contractor form data: $formData");

    CustomWidgets.showLoader();
    await DioClient()
        .post(ApiUrls.add3rdPartyOutSourceContractor, formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          log("3rd Party Response token ${response.data?.token}");
          setState(() {
            userToken = response.data?.token;
          });
          userModel = response.data ?? userModel;
          OnboardingController.isDataSavedGlobal = true;
          if (isSaveAndClose) {
            Get.back();
          } else {
            pageController.jumpToPage(1);
          }
          onboardingController.isDisableEmail.value = true;
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Widget _buildChip(Map<String, dynamic> place) {
    return Chip(
      backgroundColor: place['isCity'] ? Colors.pink : Colors.red,
      label: Text(place['name'], style: const TextStyle(color: Colors.white)),
      deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white),
      onDeleted: () => onboardingController.selectedPlaces.remove(place),
    );
  }

  bool validate() {
    bool isPrivilegedRole = isFromLogin == false;
    // userModel.userRole == "superAdmin" ||
    //     userModel.userRole == "admin" ||
    //     userModel.userRole == "coordinator";

    // Check if we are in the special "Add New Contractor" flow (optional fields)
    // bool isAddContractorFlow = jumpToPage == 8 && isFromLogin == false;

    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return false;
    }
    if (lastNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return false;
    }
    // Middle name is optional - no validation required
    // if (middleNameController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter middle name");
    //   return false;
    // }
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
    if (onboardingController.isVendor.value &&
        selectedContractorType != 'w2' &&
        (isFromLogin == false || prefilledContractorType == 'V.C.')) {
      if (companyNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter company name");
        return false;
      }
    }
    if (!isPrivilegedRole) {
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
      // Date of Birth is mandatory unless in Add Contractor Flow
      if (birthDateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter date of birth");
        return false;
      }
      // Validate date of birth and age if provided (age is auto-calculated from DOB)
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
      // Emergency Contact Name is mandatory unless in Add Contractor Flow
      if (emergencyContactNameController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(
            content: "Please enter emergency contact name");
        return false;
      }
      // Emergency Contact Number is mandatory unless in Add Contractor Flow
      if (emergencyContactNumberController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(
            content: "Please enter emergency contact number");
        return false;
      }
      // Validate emergency contact number format if provided
      if (emergencyContactNumberController.text.trim().isNotEmpty &&
          emergencyContactNumberController.text
                  .replaceAll("-", "")
                  .trim()
                  .length <
              10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid emergency contact number");
        return false;
      }

      // Airport fields are optional - no validation required
      // if (onboardingController.localAirports.isEmpty) {
      //   CustomWidgets.errorSnackBar(
      //       content: "At least 1 preferred airport is required");
      //   return false;
      // }
    }
    if (!isPrivilegedRole) {
      if (!onboardingController.isTerms.value &&
          !onboardingController.isSmsPermissionStatus.value) {
        CustomWidgets.errorSnackBar(
            content:
                "Please agree to terms and conditions, privacy policy and SMS Consent to continue!");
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

  pageTwo() {
    final gavPosition = onboardingController.positionsList.firstWhere(
      (e) => e.positionName == "GAV",
      orElse: () => Positions(),
    );

    if (gavPosition.positionName == "GAV" &&
        !onboardingController.selectedPositions
            .any((e) => e.positionName == "GAV")) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check again to avoid duplicates if multiple builds happen before the frame callbacks run
        if (!onboardingController.selectedPositions
            .any((e) => e.positionName == "GAV")) {
          onboardingController.selectedPositions.add(gavPosition);
        }
      });
    }

    return Obx(() => Column(
          children: [
            isFromLogin == false
                ? CustomText(
                    text: "Add new Contractor".toUpperCase(),
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  )
                : Column(
                    children: [
                      CustomText(
                        text: "Contractor Profile".toUpperCase(),
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      if (onboardingController.pageIndex.value != 2)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: CustomText(
                            text:
                                "Let’s build your professional story together. Your expertise deserves recognition!\n\nHere, you have the opportunity to outline the roles you’re familiar with, certifications, references and gear knowledge.",
                            fontWeight: FontWeight.w300,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ),
                    ],
                  ),
            isFromLogin == false
                ? SizedBox(height: 2.h)
                : const SizedBox.shrink(),
            onboardingController.pageIndex.value == 4
                ? Container()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image(
                        image: const AssetImage(
                            "assets/images/ic_one_selected.png"),
                        height: 2.5.h,
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Image(
                        image: AssetImage(
                            onboardingController.pageIndex.value >= 1
                                ? "assets/images/ic_two_selected.png"
                                : "assets/images/ic_two_unselected.png"),
                        height: 2.5.h,
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Image(
                        image: AssetImage(
                            onboardingController.pageIndex.value >= 2
                                ? "assets/images/ic_three_selected.png"
                                : "assets/images/ic_three_unselected.png"),
                        height: 2.5.h,
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Image(
                        image: AssetImage(
                            onboardingController.pageIndex.value >= 3
                                ? "assets/images/ic_four_selected.png"
                                : "assets/images/ic_four_unselected.png"),
                        height: 2.5.h,
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Container(
                        height: 2.5.h,
                        width: 2.5.h,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onboardingController.pageIndex.value >= 4
                                ? pinkColor
                                : null,
                            border: Border.all(color: pinkColor)),
                        child: Center(
                            child: CustomText(
                          text: "5",
                          textColor: onboardingController.pageIndex.value >= 4
                              ? whiteColor
                              : pinkColor,
                          textSize: 10,
                          fontWeight: FontWeight.w600,
                        )),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                    ],
                  ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xffD175B6)),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isFromLogin == false
                      ? SizedBox(
                          height: 1.h,
                        )
                      : const SizedBox.shrink(),
                  CustomText(
                    text: isFromLogin == false
                        ? "Contractor Professional Information"
                        : "",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  isFromLogin == false
                      ? SizedBox(
                          height: 1.h,
                        )
                      : const SizedBox.shrink(),
                  const CustomText(
                    text: "List roles worked.",
                    textColor: whiteColor,
                    textSize: 11,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: CustomSearchableDropdown(
                      selectedPositionModel:
                          onboardingController.positionsList.firstWhere(
                        (e) => e.positionName == "GAV",
                        orElse: () => Positions(),
                      ),
                      items: onboardingController.positionsList,
                      onChanged: (value) {
                        onboardingController.selectedPositions.value = value;
                      },
                    ),
                  ),

                  // DropdownSearch<String>(
                  //   popupProps: PopupProps.menu(
                  //     showSearchBox: true,
                  //     searchFieldProps: TextFieldProps(
                  //       decoration: InputDecoration(
                  //         prefixIcon: const Icon(Icons.search),
                  //         hintText: "Search Position",
                  //         border: OutlineInputBorder(
                  //             borderRadius: BorderRadius.circular(10)),
                  //       ),
                  //     ),
                  //   ),
                  //   dropdownDecoratorProps: DropDownDecoratorProps(
                  //     dropdownSearchDecoration: InputDecoration(
                  //       labelText: "Select Position",
                  //       hintText: "Choose a position",
                  //       border: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(10)),
                  //     ),
                  //   ),
                  //   items: onboardingController.positionsList
                  //       .map((e) => e.positionName as String)
                  //       .toList(),
                  //   onChanged: (value) {
                  //     log("Selected Position: $value");
                  //   },
                  // ),

                  SizedBox(
                    height: 1.h,
                  ),
                  if (onboardingController.selectedPositions.isNotEmpty)
                    const CustomText(
                      text: "Add Experience.",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                  if (onboardingController.selectedPositions.isNotEmpty)
                    SizedBox(
                      height: 1.h,
                    ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 1),
                        borderRadius: BorderRadius.circular(5)),
                    child: ListView.separated(
                        shrinkWrap: true,
                        separatorBuilder: (context, index) => SizedBox(
                              height: 2.h,
                            ),
                        itemCount:
                            onboardingController.selectedPositions.length,
                        physics:
                            onboardingController.selectedPositions.length > 5
                                ? const BouncingScrollPhysics()
                                : const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          Positions model =
                              onboardingController.selectedPositions[index];

                          return Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                                border: Border.all(color: whiteColor, width: 1),
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              children: [
                                Container(
                                  margin: EdgeInsets.only(bottom: 1.h),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: whiteColor, width: 1),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: CustomText(
                                        text: model.positionName ?? "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                      )),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 5),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: whiteColor, width: 1),
                                            borderRadius:
                                                BorderRadius.circular(5)),
                                        child: Row(
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                int experience =
                                                    (model.experience ?? 0);
                                                if (experience != 0) {
                                                  experience--;
                                                  model.experience = experience;
                                                }
                                                onboardingController
                                                    .selectedPositions
                                                    .refresh();
                                              },
                                              child: Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_minus.png"),
                                                height: 2.5.h,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 10.w,
                                              child: Center(
                                                child: CustomText(
                                                  text: (model.experience ?? 0)
                                                      .toString(),
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {
                                                int experience =
                                                    (model.experience ?? 0);
                                                experience++;
                                                model.experience = experience;
                                                onboardingController
                                                    .selectedPositions
                                                    .refresh();
                                              },
                                              child: Image(
                                                image: const AssetImage(
                                                    "assets/images/ic_plus.png"),
                                                height: 2.5.h,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                PreferredGearCustomTextfield(
                                  positionName: model.positionName ?? "",
                                  selectedPositionModel: model,
                                )
                              ],
                            ),
                          );
                        }),
                  ),
                  // CustomTextField(
                  //   controller: listRolesController,
                  //   heading: "List roles worked.",
                  //   hintText: "Enter text here...",
                  //   maxLines: 1,
                  //   textInputType: TextInputType.text,
                  //   textInputAction: TextInputAction.next,
                  // ),

                  SizedBox(
                    height: 2.h,
                  ),
                  CustomButton(
                      onTap: () {
                        hitAddRoleInformationApi();
                        // hitAdRoleExperienceApi();
                      },
                      color: const Color(0xff6C61B0),
                      title: "Save and Continue")
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            InkWell(
              onTap: () {
                pageController.jumpToPage(0);
              },
              child: const CustomText(
                text: "Go Back",
                textSize: 12,
                underline: true,
                textColor: whiteColor,
              ),
            ),
            SizedBox(
              height: 2.h,
            ),
          ],
        ));
  }

  hitAddRoleInformationApi() async {
    if (!validateAddRoleInformation()) {
      return;
    }

    var formData = {
      "rolesWorked": onboardingController.selectedPositions
          .map((position) => position.positionName)
          .join(","),
      // "preferredPiecesOfGear":
      //     whatPreferController.map((c) => c.text.trim()).join(","),
      "roleExperience": onboardingController.selectedPositions
          .map((position) => {
                "role": position.positionName,
                "experience": (position.experience ?? 0).toString(),
                "preferredPieceOfGears": onboardingController
                        .whatPreferMap[position.positionName ?? ""]
                        ?.map((e) => e.trim())
                        .toList() ??
                    [],
                "_id": position.sId
              })
          .toList(),
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(ApiUrls.addRoleInformation + (userModel.id ?? ""), formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          userModel.isRoleInformationAdded = true;
          userModel.rolesWorked = listRolesController.text.trim();
          // userModel.preferredPiecesOfGear =
          //     whatPreferController.map((c) => c.text.trim()).join(",");
          Get.find<Storage>().storeUserData(userModel);
          pageController.jumpToPage(2);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validateAddRoleInformation() {
    if (onboardingController.selectedPositions.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter list role worked");
      return false;
    }
    // if (whatPreferController.map((c) => c.text.trim()).join(",").isEmpty) {
    //   CustomWidgets.errorSnackBar(
    //       content: "Please enter what are your preferred pieces of gear?");
    //   return false;
    // }
    if (onboardingController.selectedPositions.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter list role worked");
      return false;
    }
    return true;
  }

  pageThree() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              isFromLogin == false
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomText(
                text: isFromLogin == false ? "Career & Goals" : "",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 12,
              ),
              isFromLogin == false
                  ? SizedBox(
                      height: 1.h,
                    )
                  : const SizedBox.shrink(),
              CustomTextField(
                controller: tellUsCareerController,
                heading: "Tell us about your career highlights",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: professtionalGoalController,
                heading: "What are your professional goals",
                hintText: "Enter text here...",
                maxLines: 1,
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.done,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomButton(
                  onTap: () {
                    hitAddCareerGoalsApi();
                  },
                  color: const Color(0xff0087D1),
                  title: "Save and Continue")
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        InkWell(
          onTap: () {
            pageController.jumpToPage(2);
          },
          child: const CustomText(
            text: "Go Back",
            textSize: 12,
            underline: true,
            textColor: whiteColor,
          ),
        ),
        SizedBox(
          height: 2.h,
        ),
      ],
    );
  }

  hitAddCareerGoalsApi() async {
    if (!validateAddCareerGoals()) {
      return;
    }

    var formData = {
      "careerHighlights": tellUsCareerController.text.trim(),
      "professionalGoals": professtionalGoalController.text.trim()
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(ApiUrls.addCareerGoals + (userModel.id ?? ""), formData)
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          userModel.isCareerGoalsAdded = true;
          userModel.careerHighlights = tellUsCareerController.text.trim();
          userModel.professionalGoals = professtionalGoalController.text.trim();
          Get.find<Storage>().storeUserData(userModel);
          pageController.jumpToPage(4);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  bool validateAddCareerGoals() {
    if (tellUsCareerController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter tell us about your career highlights");
      return false;
    }
    if (professtionalGoalController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter what are your professional goals");
      return false;
    }
    return true;
  }

  pageFourths() {
    return Obx(() {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                border: Border.all(color: const Color(0xffD175B6)),
                borderRadius: BorderRadius.circular(5)),
            child: Column(
              children: [
                isFromLogin == false
                    ? SizedBox(
                        height: 1.h,
                      )
                    : const SizedBox.shrink(),
                CustomText(
                  text: isFromLogin == false ? "Experience" : "",
                  fontWeight: FontWeight.w400,
                  textAlign: TextAlign.center,
                  textColor: whiteColor,
                  textSize: 12,
                ),
                isFromLogin == false
                    ? SizedBox(
                        height: 1.h,
                      )
                    : const SizedBox.shrink(),
                SizedBox(
                  height: 2.h,
                ),
                const Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Roles",
                        textColor: Color(0xff00EEC5),
                        textSize: 12,
                      ),
                    ),
                    CustomText(
                      text: "Years of experience",
                      textColor: Color(0xff00EEC5),
                      textSize: 12,
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                SizedBox(
                  height: isTab() ? 30.h : 50.h,
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: onboardingController.positionsList.length,
                      physics: onboardingController.positionsList.length > 5
                          ? const BouncingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        Positions model =
                            onboardingController.positionsList[index];

                        return Container(
                          margin: EdgeInsets.only(bottom: 1.h),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                          decoration: BoxDecoration(
                              border: Border.all(color: whiteColor, width: 1),
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: CustomText(
                                text: model.positionName ?? "",
                                textColor: whiteColor,
                                textSize: 10,
                              )),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 5),
                                decoration: BoxDecoration(
                                    border:
                                        Border.all(color: whiteColor, width: 1),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        int experience =
                                            (model.experience ?? 0);
                                        if (experience != 0) {
                                          experience--;
                                          model.experience = experience;
                                        }
                                        onboardingController.positionsList
                                            .refresh();
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_minus.png"),
                                        height: 2.5.h,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10.w,
                                      child: Center(
                                        child: CustomText(
                                          text: (model.experience ?? 0)
                                              .toString(),
                                          textColor: whiteColor,
                                          textSize: 11,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        int experience =
                                            (model.experience ?? 0);
                                        experience++;
                                        model.experience = experience;
                                        onboardingController.positionsList
                                            .refresh();
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_plus.png"),
                                        height: 2.5.h,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      }),
                ),
                SizedBox(
                  height: 1.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: CustomButton(
                onTap: () {
                  // hitAdRoleExperienceApi();
                },
                color: const Color(0xff0087D1),
                title: "Save and Continue"),
          ),
          SizedBox(
            height: 1.h,
          ),
          InkWell(
            onTap: () {
              pageController.jumpToPage(2);
            },
            child: const CustomText(
              text: "Go Back",
              textSize: 12,
              underline: true,
              textColor: whiteColor,
            ),
          ),
          SizedBox(
            height: 2.h,
          ),
        ],
      );
    });
  }

  // hitAdRoleExperienceApi() async {
  //   // if (!validateAddCareerGoals()) {
  //   //   return;
  //   // }

  //   List<Map<String, String>> experienceArrayObject = [];

  //   for (var element in onboardingController.selectedPositions) {
  //     experienceArrayObject.add({
  //       "role": element.positionName ?? "",
  //       "experience": (element.experience ?? 0).toString(),
  //     });
  //   }

  //   var formData = {"roleExperience": experienceArrayObject};

  //   CustomWidgets.showLoader();
  //   await DioClient()
  //       .put(ApiUrls.addRoleExperience + (userModel.id ?? ""), formData)
  //       .then((value) {
  //     Get.back();
  //     if (value != null) {
  //       var response = SingleResponse<UserModel>.fromJson(
  //         value.data,
  //         (json) => UserModel.fromJson(json),
  //       );
  //       if (response.success ?? false) {
  //         UserModel userModel = Get.find<Storage>().restoreUserData();
  //         List<RoleExperience> roleExperience = [];
  //         int index = 0;
  //         onboardingController.selectedPositions.forEach((element) {
  //           roleExperience.add(RoleExperience(
  //               role:
  //                   onboardingController.selectedPositions[index].positionName,
  //               experience:
  //                   onboardingController.selectedPositions[index].experience));
  //           index++;
  //         });
  //         userModel.roleExperience = roleExperience;
  //         Get.find<Storage>().storeUserData(userModel);
  //         // if (jumpToPage == 8 && !isFromLogin) {
  //         //   _showConformationDialog(
  //         //       "${nameController.text} ${lastNameController.text}");
  //         //   return;
  //         // } else {
  //         //   onboardingController.pageController.value.jumpToPage(5);
  //         //   setState(() {});
  //         // }
  //       } else {
  //         CustomWidgets.errorSnackBar(content: response.message.toString());
  //       }
  //     }
  //   });
  // }

  void _showConformationDialog(String name) {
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
                text:
                    "Contactor $name has been added. Please follow up with $name for HR profile completion.",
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
                  final submittedContractorsController =
                      Get.put(SubmitContractors());
                  submittedContractorsController.hitGetAllContractorsApi();
                },
                color: pinkColor,
                title: "Okay",
              ),
            ],
          ),
        );
      },
    );
  }

  pageFifth() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: (userModel.profileImageUrl ?? "").isNotEmpty
              ? CustomWidgets.cachedNetworkImageCustom(
                  imageUrl: (userModel.profileImageUrl ?? ""),
                  height: 12.h,
                  width: 12.h,
                )
              : Container(
                  height: 12.h,
                  width: 12.h,
                  decoration: BoxDecoration(
                      color: whiteColor,
                      borderRadius: BorderRadius.circular(100)),
                  child: const Image(
                    image: AssetImage("assets/images/ic_user_placeholder.png"),
                  ),
                ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CustomText(
              text: "Hi, ",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 20,
            ),
            CustomText(
              text:
                  "${nameController.text ?? ""} ${lastNameController.text ?? ""}",
              textColor: const Color(0xff00BFCD),
              fontWeight: FontWeight.w500,
              textSize: 20,
            )
          ],
        ),
        Container(
          width: double.infinity,
          height: 40.h,
          padding: const EdgeInsets.all(15),
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CustomText(
                text: "Profile created successfully",
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 4.h,
              ),
              const CustomText(
                text: "Thank You!",
                textColor: whiteColor,
                textSize: 18,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(
                height: 4.h,
              ),
              CustomText(
                text:
                    "A confirmation email with account information has been sent to ${userModel.email ?? ""}.",
                textColor: whiteColor,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w300,
                textSize: 13,
              )
            ],
          ),
        ),
        SizedBox(
          height: 1.h,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: CustomButton(
              onTap: () {
                if (provisionalContractorId != null ||
                    contractorInviteData != null) {
                  Get.offAllNamed(Routes.loginOptionScreen);
                }
                // else if (isFromLogin) {
                //   Get.find<Storage>().storeValue(
                //       ConstantKeys.loginTimeStamps, DateTime.now().toString());
                //   if (userModel.isApproved!) {
                //     Get.toNamed(Routes.homeScreen);
                //   } else {
                //     Get.toNamed(Routes.contractorProfileScreen);
                //   }
                // }
                else {
                  if (isFromLogin == false) {
                    Get.put(SubmitContractors()).hitGetAllContractorsApi();
                  }

                  Get.back();
                }
              },
              color: const Color(0xff0087D1),
              title: isFromLogin == false ? "Save and Continue" : "Continue"),
        ),
        SizedBox(
          height: 1.h,
        ),
      ],
    );
  }

  clearAllFields() {
    nameController.clear();
    lastNameController.clear();
    middleNameController.clear();
    emailController.clear();
    numberController.clear();
    addressController.clear();
    cityController.clear();
    stateController.clear();
    onboardingController.additionalAirports.clear();
    onboardingController.localAirports.clear();
    postalCodeController.clear();
    companyNameController.clear();
    onboardingController.isThirdPartyContractor.value = false;
    onboardingController.selectedPlaces.clear();
    onboardingController.selectedPositions.clear();
    onboardingController.whatPreferMap.clear();
    onboardingController.isTerms.value = false;
    onboardingController.isSmsPermissionStatus.value = false;

    onboardingController.thirdPartyContractors.clear();
    onboardingController.filteredThirdPartyContractors.clear();
    onboardingController.selectedThirdPartyContractor.value = null;

    showCompanyDropdown = false;

    // onboardingController.selectedPlaces.refresh();
    // einNumberController.clear();
    listRolesController.clear();
    whatPreferController.clear();
    certificateController.clear();
    tellUsCareerController.clear();
    professtionalGoalController.clear();
    onboardingController.positionsList.clear();
    onboardingController.isDisableEmail.value = false;
  }
}
