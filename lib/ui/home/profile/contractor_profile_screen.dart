import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart'
    hide EmailNotificationPreference;
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/biometric/security_biometric_settings.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/widget/preferred_gear_custom_textfield.dart';
import 'package:showphaze/helper/mandatory_fields_helper.dart';
import 'package:showphaze/widgets/app_version_code_widget.dart';
import 'package:showphaze/widgets/certificate_upload_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/agreements_list_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:url_launcher/url_launcher.dart';

import '../../admin/widget/contractor_compliance_status_widget.dart';

class ContractorProfileScreen extends StatefulWidget {
  const ContractorProfileScreen({super.key});

  @override
  State<ContractorProfileScreen> createState() =>
      _ContractorProfileScreenState();
}

class _ContractorProfileScreenState extends State<ContractorProfileScreen> {
  String? id;
  final submittedContractorsController = Get.put(SubmitContractors());

  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final preferredNameController = TextEditingController();
  // final einNumberController = TextEditingController();

  final listRolesController = TextEditingController();
  final whatPreferController = TextEditingController();
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();
  final addNewCertificate = TextEditingController();
  late bool isAddCertificate = false;
  OnboardingController onboardingController = Get.put(OnboardingController());

  bool? otherStatus;
  @override
  void initState() {
    id = onboardingController.userModel.value.id;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch all required data and wait for all to complete
      await onboardingController.hitGetPositionsApi();
      submittedContractorsController.hitGetContractorsById(
          Id: id, isFromProfile: true);
      submittedContractorsController.hitGetContractorAgreementsById(
          contractorId: id!);

      // Then check for profile updates and handle contractor type changes
      await onboardingController.updateUserProfile();
      await _checkAndHandleContractorTypeChange();
    });

    super.initState();
  }

  Future<void> _checkAndHandleContractorTypeChange() async {
    // Fetch fresh profile from server

    // If the server says agreements are not yet accepted, show the agreement screen
    final userData = Get.find<Storage>().restoreUserData();
    final bool? isAgreementAccepted = userData.isAgreementAccepted;
    final String? contractorType = userData.contractorType;
    final bool? isApproved = userData.isApproved;

    if (contractorType != null &&
        contractorType.isNotEmpty &&
        contractorType != "NA" &&
        contractorType != "TBD") {
      if (isAgreementAccepted == false && isApproved == true) {
        Get.toNamed(Routes.documentAndContractsScreen);
      }
    }
  }

  bool hasAnyCertificateUploaded(Contractor contractor) {
    if (contractor.certifications == null ||
        contractor.certifications!.isEmpty) {
      return false;
    }

    for (var cert in contractor.certifications!) {
      if ((cert.osha10?.status == true && cert.osha10!.files.isNotEmpty) ||
          (cert.osha30?.status == true && cert.osha30!.files.isNotEmpty) ||
          (cert.cts?.status == true && cert.cts!.files.isNotEmpty) ||
          (cert.etc?.status == true && cert.etc!.files.isNotEmpty) ||
          (cert.aerialScissorLifts?.status == true &&
              cert.aerialScissorLifts!.files.isNotEmpty) ||
          (cert.forklift?.status == true && cert.forklift!.files.isNotEmpty) ||
          (cert.other?.status == true && cert.other!.certificates.isNotEmpty)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    onboardingController.initializePreferences();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Contractor contractors =
            submittedContractorsController.getAllContractorsModel.value ??
                Contractor();
        return CustomBackgroundContainer(
          child: RefreshIndicator(
            backgroundColor: pinkColor,
            color: whiteColor,
            onRefresh: () async {
              await onboardingController.updateUserProfile();
              submittedContractorsController.hitGetContractorsById(
                  Id: id, isFromProfile: true);
            },
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
                  children: [
                    onboardingController.userModel.value.isApproved ?? false
                        ? CommonToolBar()
                        : Align(
                            alignment: Alignment.center,
                            child: Image(
                              image: const AssetImage(
                                  "assets/images/ic_splash_logo.png"),
                              height: 5.h,
                            ),
                          ),
                    SizedBox(
                      height: 2.h,
                    ),

                    buildMandatoryFieldsWarning(
                        onboardingController.userModel.value),

                    SizedBox(
                      height: 2.h,
                    ),
                    ClipOval(
                      child: Container(
                        height: 14.5.h,
                        width: 14.5.h,
                        decoration: const BoxDecoration(
                          color: whiteColor,
                          shape: BoxShape.circle,
                          border: Border(
                            top: BorderSide(
                              color: Color(0xff00BFCD),
                              width: 2,
                            ),
                          ),
                        ),
                        child: onboardingController
                                    .userModel.value.profileImageUrl !=
                                null
                            ? CustomWidgets.cachedNetworkImageCustom(
                                imageUrl: onboardingController
                                        .userModel.value.profileImageUrl ??
                                    "")
                            : const Padding(
                                padding: EdgeInsets.all(1.0),
                                child: Image(
                                  image: AssetImage(
                                      'assets/images/ic_user_placeholder.png'),
                                ),
                              ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CustomText(
                          text: "Hi, ",
                          textColor: whiteColor,
                          textSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        CustomText(
                          text:
                              "${onboardingController.userModel.value.firstName ?? ""}${onboardingController.userModel.value.middleName != null ? " ${onboardingController.userModel.value.middleName}" : " "} ${onboardingController.userModel.value.lastName ?? ""}",
                          textColor: nameColor,
                          textSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    InkWell(
                      onTap: () {
                        bool isTwoFactor = onboardingController
                                .userModel.value.isTwoFactorAuthentication ??
                            false;
                        hitTwoFactorApi(isTwoFactor ? false : true);
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          (onboardingController.userModel.value
                                      .isTwoFactorAuthentication ??
                                  false)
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
                          SizedBox(
                            width: 2.w,
                          ),
                          const CustomText(
                            text: "2FA Login?",
                            textColor: whiteColor,
                            textSize: 14,
                            fontWeight: FontWeight.w300,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    ContractorComplianceStatusWidget(
                      model: onboardingController.userModel.value,
                      fontSize: 11,
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            Get.toNamed(Routes.changePasswordScreen)!
                                .then((value) => {setState(() {})});
                          },
                          child: Container(
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_lock_pink.png"),
                                  height: 2.5.h,
                                ),
                                const CustomText(
                                  text: "  Change Password",
                                  textColor: pinkColor,
                                  textSize: 10,
                                )
                              ],
                            ),
                          ),
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: InkWell(
                          onTap: () async {
                            // await submittedContractorsController
                            //     .hitGetContractorsById(Id: id);

                            Get.toNamed(Routes.editProfileScreen, arguments: {
                              "contractor": submittedContractorsController
                                  .getAllContractorsModel
                            });
                          },
                          child: Container(
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: pinkColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image(
                                  image: const AssetImage(
                                      "assets/images/ic_edit.png"),
                                  height: 2.5.h,
                                ),
                                const CustomText(
                                  text: "  Edit Profile",
                                  textColor: whiteColor,
                                  textSize: 10,
                                )
                              ],
                            ),
                          ),
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Center(
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CustomText(
                            text: "Personal Information",
                            textColor: whiteColor,
                          ),
                          CustomText(
                            text:
                                "(To edit personal information click on Edit Profile)",
                            textColor: orangeColor,
                            textSize: 9,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: CustomText(
                            text: "Preferred Name:",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController
                                            .userModel.value.preferredName !=
                                        null &&
                                    onboardingController.userModel.value
                                        .preferredName!.isNotEmpty)
                                ? onboardingController
                                    .userModel.value.preferredName
                                    .toString()
                                : "N/A",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: CustomText(
                            text: "Contractor ID:",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController
                                        .userModel.value.profileId !=
                                    null)
                                ? onboardingController.userModel.value.profileId
                                    .toString()
                                : "N/A",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    if (onboardingController.userModel.value.contractorType
                                ?.toLowerCase() ==
                            '1099' ||
                        onboardingController.userModel.value.contractorType
                                ?.toLowerCase() ==
                            'v.c.')
                      Column(
                        children: [
                          SizedBox(
                            height: 1.h,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: CustomText(
                                  text: "WorkMarket ID:",
                                  textColor: (onboardingController
                                                  .userModel.value.workBookId ==
                                              null ||
                                          onboardingController
                                              .userModel.value.workBookId!
                                              .trim()
                                              .isEmpty)
                                      ? Colors.red
                                      : pinkColor,
                                  textSize: 11,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                              Expanded(
                                child: CustomText(
                                  text: (onboardingController
                                                  .userModel.value.workBookId !=
                                              null &&
                                          onboardingController
                                              .userModel.value.workBookId!
                                              .trim()
                                              .isNotEmpty)
                                      ? onboardingController
                                          .userModel.value.workBookId
                                          .toString()
                                      : "N/A",
                                  textColor: (onboardingController
                                                  .userModel.value.workBookId ==
                                              null ||
                                          onboardingController
                                              .userModel.value.workBookId!
                                              .trim()
                                              .isEmpty)
                                      ? Colors.red
                                      : whiteColor,
                                  textSize: 11,
                                  fontWeight: FontWeight.w300,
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
                        Expanded(
                          child: CustomText(
                            text: "Mailing Address:",
                            textColor: (onboardingController
                                            .userModel.value.mailingAddress ==
                                        null ||
                                    onboardingController
                                        .userModel.value.mailingAddress!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController
                                            .userModel.value.mailingAddress !=
                                        null &&
                                    onboardingController
                                        .userModel.value.mailingAddress!
                                        .trim()
                                        .isNotEmpty)
                                ? onboardingController
                                    .userModel.value.mailingAddress
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController
                                            .userModel.value.mailingAddress ==
                                        null ||
                                    onboardingController
                                        .userModel.value.mailingAddress!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    if (onboardingController.userModel.value.contractorType
                            .toString()
                            .toLowerCase() !=
                        'w2')
                      SizedBox(
                        height: 1.h,
                      ),
                    if (onboardingController.userModel.value.contractorType
                            .toString()
                            .toLowerCase() !=
                        'w2')
                      Row(
                        children: [
                          Expanded(
                            child: CustomText(
                              text: "Company Name:",
                              textColor: ((onboardingController.userModel.value
                                                  .companyName ??
                                              "")
                                          .isEmpty &&
                                      onboardingController
                                              .userModel.value.contractorType ==
                                          'V.C.')
                                  ? Colors.red
                                  : pinkColor,
                              textSize: 11,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          Expanded(
                            child: CustomText(
                              text: ((onboardingController
                                              .userModel.value.companyName ??
                                          "")
                                      .isNotEmpty)
                                  ? onboardingController
                                      .userModel.value.companyName
                                      .toString()
                                  : "N/A",
                              textColor: ((onboardingController.userModel.value
                                                  .companyName ??
                                              "")
                                          .isEmpty &&
                                      onboardingController
                                              .userModel.value.contractorType ==
                                          'V.C.')
                                  ? Colors.red
                                  : whiteColor,
                              textSize: 11,
                              fontWeight: FontWeight.w300,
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
                          child: CustomText(
                            text: "Email Address:",
                            textColor: (onboardingController
                                            .userModel.value.email ==
                                        null ||
                                    onboardingController.userModel.value.email!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController.userModel.value.email !=
                                        null &&
                                    onboardingController
                                        .userModel.value.email!.isNotEmpty)
                                ? onboardingController.userModel.value.email
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController
                                            .userModel.value.email ==
                                        null ||
                                    onboardingController.userModel.value.email!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: CustomText(
                            text: "Date Joined:",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: onboardingController
                                        .userModel.value.createdAt !=
                                    null
                                ? CustomWidgets.formattedStringDate(
                                    onboardingController
                                            .userModel.value.createdAt ??
                                        "N/A")
                                : "N/A",
                            textColor: whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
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
                          child: CustomText(
                            text: "Phone Number: ",
                            textColor: (onboardingController
                                            .userModel.value.mobile ==
                                        null ||
                                    onboardingController.userModel.value.mobile!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController
                                            .userModel.value.mobile !=
                                        null &&
                                    onboardingController
                                        .userModel.value.mobile!.isNotEmpty)
                                ? onboardingController.userModel.value.mobile
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController
                                            .userModel.value.mobile ==
                                        null ||
                                    onboardingController.userModel.value.mobile!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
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
                          child: CustomText(
                            text: "Date of Birth: ",
                            textColor: (onboardingController
                                            .userModel.value.dateOfBirth ==
                                        null ||
                                    onboardingController
                                        .userModel.value.dateOfBirth!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController
                                            .userModel.value.dateOfBirth !=
                                        null &&
                                    onboardingController.userModel.value
                                        .dateOfBirth!.isNotEmpty)
                                ? onboardingController
                                    .userModel.value.dateOfBirth
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController
                                            .userModel.value.dateOfBirth ==
                                        null ||
                                    onboardingController
                                        .userModel.value.dateOfBirth!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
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
                          child: CustomText(
                            text: "Emergency Contact Name: ",
                            textColor: (onboardingController.userModel.value
                                            .emergencyContactName ==
                                        null ||
                                    onboardingController
                                        .userModel.value.emergencyContactName!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController.userModel.value
                                            .emergencyContactName !=
                                        null &&
                                    onboardingController
                                        .userModel.value.emergencyContactName!
                                        .trim()
                                        .isNotEmpty)
                                ? onboardingController
                                    .userModel.value.emergencyContactName
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController.userModel.value
                                            .emergencyContactName ==
                                        null ||
                                    onboardingController
                                        .userModel.value.emergencyContactName!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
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
                          child: CustomText(
                            text: "Emergency Contact Number: ",
                            textColor: (onboardingController.userModel.value
                                            .emergencyContactNumber ==
                                        null ||
                                    onboardingController
                                        .userModel.value.emergencyContactNumber!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Expanded(
                          child: CustomText(
                            text: (onboardingController.userModel.value
                                            .emergencyContactNumber !=
                                        null &&
                                    onboardingController
                                        .userModel.value.emergencyContactNumber!
                                        .trim()
                                        .isNotEmpty)
                                ? onboardingController
                                    .userModel.value.emergencyContactNumber
                                    .toString()
                                : "N/A",
                            textColor: (onboardingController.userModel.value
                                            .emergencyContactNumber ==
                                        null ||
                                    onboardingController
                                        .userModel.value.emergencyContactNumber!
                                        .trim()
                                        .isEmpty)
                                ? Colors.red
                                : whiteColor,
                            textSize: 11,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 2.h,
                    ),

                    const SecuritySettingsScreen(),

                    SizedBox(
                      height: 2.h,
                    ),
                    // Resume Section
                    if (contractors.resume != null &&
                        contractors.resume!.isNotEmpty)
                      Column(
                        children: [
                          const Center(
                            child: CustomText(
                              text: "Resume",
                              textColor: whiteColor,
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          Container(
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(6)),
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: CustomText(
                                    text: "Uploaded Resume",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {
                                    if (contractors.resume != null &&
                                        contractors.resume!.isNotEmpty) {
                                      final Uri url =
                                          Uri.parse(contractors.resume!);
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(url,
                                            mode:
                                                LaunchMode.externalApplication);
                                      } else {
                                        CustomWidgets.errorSnackBar(
                                            content: "Could not open resume");
                                      }
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: pinkColor,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const CustomText(
                                      text: "View",
                                      textColor: whiteColor,
                                      textSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    SizedBox(
                      height: 2.h,
                    ),

                    // Agreements Section
                    const Center(
                      child: CustomText(
                        text: "Agreements and Contracts",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(15),
                      child: Obx(() {
                        final contractor = submittedContractorsController
                            .getAllContractorsModel.value;

                        return AgreementsListWidget(
                          controller: submittedContractorsController,
                          contractorType: contractor?.contractorType ?? "",
                        );
                      }),
                    ),

                    SizedBox(
                      height: 1.5.h,
                    ),

                    // Professional Information
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Professional Information",
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: isTab() ? 4.sp : 12.sp,
                            maxlines: 1,
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  _showEditDialog(contractors, 1);
                                },
                                child: Image(
                                  image: const AssetImage(
                                      "assets/images/ic_edit_admin.png"),
                                  height: 4.25.h,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Roles Worked:",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(5)),
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              children: [
                                ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount:
                                      contractors.roleExperience?.length ?? 0,
                                  separatorBuilder: (context, index) => Divider(
                                    color: pinkColor,
                                    height: 2.h,
                                  ),
                                  itemBuilder: (context, index) {
                                    final data =
                                        contractors.roleExperience?[index];
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: "Position: ${data?.role ?? ""}",
                                          textColor: pinkColor,
                                          textSize: 11,
                                        ),
                                        CustomText(
                                          text:
                                              "Experience: ${data?.experience ?? ""} Year",
                                          textColor: whiteColor,
                                          textSize: 12,
                                        ),
                                        Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: [
                                              ...?data?.preferredPieceOfGears
                                                  ?.map((gear) => Chip(
                                                        backgroundColor:
                                                            pinkColor,
                                                        label: Text(
                                                          gear,
                                                          style:
                                                              const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                        ),
                                                      ))
                                            ])
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          // Divider(
                          //   color: pinkColor,
                          //   height: 2.h,
                          // ),
                          // CustomText(
                          //   text: "Preferred pieces of gear:",
                          //   textColor: pinkColor,
                          //   textSize: 11,
                          // ),
                          // CustomText(
                          //   text: contractors.preferredPiecesOfGear != null
                          //       ? contractors.preferredPiecesOfGear!
                          //           .map((e) => e.equipments.toString())
                          //           .join(', ')
                          //       : "",
                          //   textColor: whiteColor,
                          //   textSize: 12,
                          // ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    // Professional Information
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Career Information",
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: isTab() ? 4.sp : 12.sp,
                            maxlines: 1,
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  _showEditDialog(contractors, 2);
                                },
                                child: Image(
                                  image: const AssetImage(
                                      "assets/images/ic_edit_admin.png"),
                                  height: 4.25.h,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Career Highlights:",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: contractors.careerHighlights ?? "",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                          Divider(
                            color: pinkColor,
                            height: 2.h,
                          ),
                          const CustomText(
                            text: "Professional Goals:",
                            textColor: pinkColor,
                            textSize: 11,
                          ),
                          CustomText(
                            text: contractors.professionalGoals ?? "",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),

                    // Highlights and Goals
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    //   child: Row(
                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //     children: [
                    //       CustomText(
                    //         text: "Role Information",
                    //         textAlign: TextAlign.center,
                    //         textColor: whiteColor,
                    //         fontWeight: FontWeight.w300,
                    //         textSize: isTab() ? 4.sp : 12.sp,
                    //         maxlines: 1,
                    //       ),
                    //       Row(
                    //         children: [
                    //           InkWell(
                    //             onTap: () {
                    //               _showEditDialog(contractors, 3);
                    //             },
                    //             child: Image(
                    //               image: const AssetImage(
                    //                   "assets/images/ic_edit_admin.png"),
                    //               height: 4.25.h,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // SizedBox(
                    //   height: 2.h,
                    // ),
                    // if (contractors.roleExperience != null)
                    //   contractors.roleExperience!.isNotEmpty
                    //       ? Container(
                    //           width: double.infinity,
                    //           decoration: BoxDecoration(
                    //               border: Border.all(color: pinkColor),
                    //               borderRadius: BorderRadius.circular(5)),
                    //           padding: const EdgeInsets.all(15),
                    //           child: ListView.separated(
                    //             padding: EdgeInsets.zero,
                    //             shrinkWrap: true,
                    //             physics: const NeverScrollableScrollPhysics(),
                    //             itemCount: contractors.roleExperience
                    //                     ?.where((e) => e.experience != 0)
                    //                     .length ??
                    //                 0,
                    //             separatorBuilder: (context, index) => Divider(
                    //               color: pinkColor,
                    //               height: 2.h,
                    //             ),
                    //             itemBuilder: (context, index) {
                    //               return Column(
                    //                 crossAxisAlignment: CrossAxisAlignment.start,
                    //                 children: [
                    //                   CustomText(
                    //                     text:
                    //                         "Position: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].role}",
                    //                     textColor: pinkColor,
                    //                     textSize: 11,
                    //                   ),
                    //                   CustomText(
                    //                     text:
                    //                         "Experience: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].experience}",
                    //                     textColor: whiteColor,
                    //                     textSize: 12,
                    //                   ),
                    //                 ],
                    //               );
                    //             },
                    //           ),
                    //         )
                    //       : CustomText(
                    //           text: "No role information available",
                    //           textSize: 12,
                    //           textColor: whiteColor,
                    //         ),
                    // SizedBox(
                    //   height: 2.h,
                    // ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Certifications",
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: isTab() ? 4.sp : 12.sp,
                            maxlines: 1,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(10),
                      child: hasAnyCertificateUploaded(contractors)
                          ? ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount:
                                  contractors.certifications?.length ?? 0,
                              itemBuilder: (BuildContext context, int index) {
                                final certificate =
                                    contractors.certifications?[index];

                                // Define the certificate names for common certificates
                                final certificateNames = [
                                  'OSHA_10',
                                  'OSHA_30',
                                  'CTS',
                                  'ETC',
                                  'Aerial_Scissor_Lifts',
                                  'Forklift',
                                ];

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Loop through and render the common certificates
                                    ...certificateNames.map((name) {
                                      CertificationDetail? certificationDetail;
                                      switch (name) {
                                        case 'OSHA_10':
                                          certificationDetail =
                                              certificate?.osha10;
                                          break;
                                        case 'OSHA_30':
                                          certificationDetail =
                                              certificate?.osha30;
                                          break;
                                        case 'CTS':
                                          certificationDetail =
                                              certificate?.cts;
                                          break;
                                        case 'ETC':
                                          certificationDetail =
                                              certificate?.etc;
                                          break;
                                        case 'Aerial_Scissor_Lifts':
                                          certificationDetail =
                                              certificate?.aerialScissorLifts;
                                          break;
                                        case 'Forklift':
                                          certificationDetail =
                                              certificate?.forklift;
                                          break;
                                      }
                                      return commonCertificationWidget(
                                          name, certificationDetail);
                                    }),

                                    if (certificate?.other != null)
                                      otherCertificationWidget(
                                          certificate?.other),
                                  ],
                                );
                              },
                            )
                          : Column(
                              children: [
                                const CustomText(
                                  text: "No Certificates Found",
                                  textColor: whiteColor,
                                  textSize: 14,
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                TextButton(
                                    onPressed: () {
                                      showCertificateDialog(contractors);
                                    },
                                    child: const CustomText(
                                      text: "Add Certificates",
                                      textSize: 14,
                                      textColor: pinkColor,
                                      underline: true,
                                    )),
                                // CustomButton(
                                //     onTap: () {},
                                //     color: pinkColor,
                                //     title: "Add Certificates"),
                                SizedBox(
                                  height: 2.h,
                                ),
                              ],
                            ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    if (contractors.preferredAirportIds != null ||
                        contractors.additionalAirportIds != null)
                      Column(
                        children: [
                          Center(
                            child: CustomText(
                              text: "Airports",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 4.sp : 12.sp,
                              maxlines: 1,
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(5)),
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Preferred Airports",
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text: "Airport Name:",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                    CustomText(
                                      text: "Radius",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                  ],
                                ),
                                Column(
                                  children: contractors.preferredAirportIds
                                          ?.map((e) {
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: CustomText(
                                                text: e.id?.airportName ?? "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                            ),
                                            CustomText(
                                              text: "${e.radius} KM" ?? "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                          ],
                                        );
                                      }).toList() ??
                                      [],
                                ),
                                Divider(
                                  color: pinkColor,
                                  height: 2.h,
                                ),
                                const CustomText(
                                  text: "Additional Airports",
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText(
                                      text: "Airport Name:",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                    CustomText(
                                      text: "Radius",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                  ],
                                ),
                                Column(
                                  children: contractors.additionalAirportIds
                                          ?.map((e) {
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: CustomText(
                                                text: e.id?.airportName ?? "",
                                                textColor: whiteColor,
                                                textSize: 12,
                                              ),
                                            ),
                                            CustomText(
                                              text: "${e.radius} KM" ?? "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                          ],
                                        );
                                      }).toList() ??
                                      [],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                        ],
                      ),

                    CustomButton(
                        isEnabled:
                            onboardingController.userModel.value.isApproved ??
                                false,
                        onTap: () {
                          (onboardingController.userModel.value.isApproved ??
                                  false)
                              ? Get.toNamed(Routes.reportedIssueScreen)
                              : null;
                        },
                        color: nameColor,
                        title: "Issue resolutions"),
                    SizedBox(
                      height: 1.h,
                    ),
                    AppVersionCodeWidget(),

                    SizedBox(
                      height: 1.h,
                    ),
                    CustomStrokeBtn(
                        onTap: () {
                          onboardingController.logOutApi(showConfirm: true);
                          // Get.find<Storage>().clearData();
                          // Get.offAllNamed(Routes.loginOptionScreen);
                        },
                        title: "LOGOUT"),
                    SizedBox(
                      height: 2.h,
                    ),
                    TextButton(
                        onPressed: () {
                          Get.toNamed(
                            Routes.deleteAccountScreen,
                          );
                        },
                        // color: redColor,
                        child: const CustomText(
                          text: "Delete Account",
                          textSize: 12,
                          underline: true,
                          textColor: whiteColor,
                        )),
                    SizedBox(
                      height: 2.h,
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

  void showCertificateDialog(Contractor contractors) {
    showDialog(
      context: Get.context!,
      builder: (context) {
        return Dialog(
            // contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            child: Wrap(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5)),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      const CustomText(
                        text: "Add Certifcates",
                        textColor: whiteColor,
                        // textSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: contractors.certifications?.length ?? 0,
                        itemBuilder: (BuildContext context, int index) {
                          final certificate =
                              contractors.certifications?[index];

                          // Define the certificate names for common certificates
                          final certificateNames = [
                            'OSHA_10',
                            'OSHA_30',
                            'CTS',
                            'ETC',
                            'Aerial_Scissor_Lifts',
                            'Forklift',
                          ];

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Loop through and render the common certificates
                              ...certificateNames.map((name) {
                                CertificationDetail? certificationDetail;
                                switch (name) {
                                  case 'OSHA_10':
                                    certificationDetail = certificate?.osha10;
                                    break;
                                  case 'OSHA_30':
                                    certificationDetail = certificate?.osha30;
                                    break;
                                  case 'CTS':
                                    certificationDetail = certificate?.cts;
                                    break;
                                  case 'ETC':
                                    certificationDetail = certificate?.etc;
                                    break;
                                  case 'Aerial_Scissor_Lifts':
                                    certificationDetail =
                                        certificate?.aerialScissorLifts;
                                    break;
                                  case 'Forklift':
                                    certificationDetail = certificate?.forklift;
                                    break;
                                }
                                return commonCertificationWidget(
                                    name, certificationDetail);
                              }),

                              if (certificate?.other != null)
                                otherCertificationWidget(certificate?.other),
                            ],
                          );
                        },
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: "Close"),
                      SizedBox(
                        height: 1.h,
                      ),
                    ],
                  ),
                ),
              ],
            ));
      },
    );
  }

  Widget commonCertificationWidget(
      String name, CertificationDetail? certification) {
    if (certification == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: name,
                textColor: whiteColor,
                textSize: 11,
              ),
              customSwitch(certification.status, (e) {
                if (!e) {
                  CustomAlertDialog.showAlertDialog(
                    title: "Alert",
                    subTitle:
                        "This will delete all of your certificates for $name!",
                    onTap: () async {
                      final formData = {"certificateName": name};
                      await submittedContractorsController
                          .emptyCertificateFilesApi(id!, formData);
                    },
                    btnText: "Ok",
                  );
                } else {
                  showUploadCertificateDialog(name: name);
                }
              }),
            ],
          ),
          if (certification.status) ...[
            // Show files only when the certification status is true
            SizedBox(
              height: 0.5.h,
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(certification.files.length, (index) {
                if (index % 3 == 0 && index > 0) {
                  return const SizedBox(width: double.infinity);
                }
                return GestureDetector(
                  onTap: () async {
                    final Uri fileUrl =
                        Uri.parse(certification.files[index].url);
                    if (await canLaunchUrl(fileUrl)) {
                      await launchUrl(
                        fileUrl,
                      );
                    } else {
                      CustomWidgets.errorSnackBar(
                          content:
                              "Something went wrong. Could not open this file");
                      debugPrint("Could not launch $fileUrl");
                    }
                  },
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: CustomText(
                        text: certification.files[index].fileName,
                        textColor: whiteColor,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                        textSize: 11,
                      ),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(
              height: 1.h,
            ),
          ],
          Divider(
            color: pinkColor,
            height: 2.h,
          ),
        ],
      ),
    );
  }

  Widget otherCertificationWidget(
      OtherCertificationDetail? otherCertification) {
    if (otherCertification == null) {
      return const SizedBox.shrink();
    }
    otherStatus ??= otherCertification.status;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: "Other",
                textColor: whiteColor,
                textSize: 11,
              ),
              customSwitch(otherStatus!, (e) {
                if (otherStatus == false) {
                  setState(() {
                    otherStatus = true;
                  });
                } else if (otherStatus == true &&
                    otherCertification.certificates.isEmpty) {
                  setState(() {
                    otherStatus = false;
                  });
                }
                if (!e && otherCertification.certificates.isNotEmpty) {
                  CustomAlertDialog.showAlertDialog(
                    title: "Alert",
                    subTitle:
                        "This will delete all of your certificates for Other!",
                    onTap: () async {
                      final formData = {"certificateName": "Other"};
                      await submittedContractorsController
                          .emptyCertificateFilesApi(id!, formData);
                      setState(() {
                        otherStatus = false;
                      });
                    },
                    btnText: "Ok",
                  );
                }
              }),
            ],
          ),
          SizedBox(
            height: 1.h,
          ),
          ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: otherCertification.certificates.length,
            itemBuilder: (BuildContext context, int index) {
              final certificate = otherCertification.certificates[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        text: certificate.otherCertificateName ?? "",
                        textColor: whiteColor,
                        textSize: 11,
                      ),
                      customSwitch(true, (e) {
                        CustomAlertDialog.showAlertDialog(
                          title: "Alert",
                          subTitle:
                              "This will delete all of your certificates for ${certificate.otherCertificateName}!",
                          onTap: () async {
                            final formData = {
                              "certificateName": "Other",
                              "certificateId": certificate.id
                            };
                            await submittedContractorsController
                                .emptyCertificateFilesApi(id!, formData);
                          },
                          btnText: "Ok",
                        );
                      }),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(certificate.files?.length ?? 0,
                        (fileIndex) {
                      return GestureDetector(
                        onTap: () async {
                          final Uri fileUrl =
                              Uri.parse(certificate.files![fileIndex].url);
                          if (await canLaunchUrl(fileUrl)) {
                            await launchUrl(
                              fileUrl,
                            );
                          } else {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "Something went wrong. Could not open this file");
                            debugPrint("Could not launch $fileUrl");
                          }
                        },
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 6),
                          decoration: BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: CustomText(
                              text:
                                  certificate.files?[fileIndex].fileName ?? "",
                              textColor: whiteColor,
                              maxlines: 1,
                              overflow: TextOverflow.ellipsis,
                              textSize: 11,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Divider(
                    color: pinkColor,
                    height: 2.h,
                  ),
                ],
              );
            },
          ),
          SizedBox(
            height: 1.h,
          ),
          if (otherStatus == true)
            isAddCertificate
                ? CustomTextField(
                    controller: addNewCertificate,
                    hintText: "Please enter the value...",
                    suffixIcon: "assets/images/tick.png",
                    onTapSurfix: () {
                      if (addNewCertificate.text.trim().isNotEmpty) {
                        showUploadCertificateDialog(
                            name: "Other",
                            isOtherCertificate: true,
                            otherCertificateName: addNewCertificate.text);
                        setState(() {
                          isAddCertificate = false;
                          addNewCertificate.clear();
                        });
                      }
                    },
                  )
                : InkWell(
                    onTap: () {
                      setState(() {
                        isAddCertificate = true;
                      });
                    },
                    child: const CustomText(
                      text: "Add New Certificate",
                      textSize: 12,
                      fontWeight: FontWeight.w500,
                      textColor: pinkColor,
                    )),
        ],
      ),
    );
  }

  showUploadCertificateDialog(
      {required String name,
      bool isOtherCertificate = false,
      String? otherCertificateName}) {
    return showDialog(
      context: Get.context!,
      builder: (_) {
        // List to store selected file paths
        List<String> selectedFiles = [];

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            Future<void> pickFiles() async {
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowMultiple: true,
                allowedExtensions: ["pdf", "jpeg"],
              );

              if (result != null) {
                List<PlatformFile> files = result.files;

                // Check for invalid file types
                bool hasInvalidFile = files.any((file) {
                  String fileType =
                      file.path?.split('.').last.toLowerCase() ?? "";
                  return fileType != "jpeg" && fileType != "pdf";
                });

                if (hasInvalidFile) {
                  CustomWidgets.errorSnackBar(
                      content: "Select PDF and JPEG format only.");
                  return;
                }

                // Check for exceeding file limit
                if (selectedFiles.length + files.length > 3) {
                  CustomWidgets.errorSnackBar(
                      content: "You can select up to 3 files only.");
                  return;
                }

                // Add valid files to the selectedFiles list
                setState(() {
                  selectedFiles.addAll(
                    files
                        .map((file) => file.path!)
                        .where((filePath) =>
                            filePath.endsWith(".pdf") ||
                            filePath.endsWith(".jpeg"))
                        .take(3 - selectedFiles.length), // Limit selection to 3
                  );
                });
              }
            }

            return AlertDialog(
              contentPadding: EdgeInsets.zero,
              insetPadding: EdgeInsets.zero,
              backgroundColor: Colors.black,
              content: Wrap(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: pinkColor, width: 1),
                    ),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        // Display selected file names
                        if (selectedFiles.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: selectedFiles.map((filePath) {
                              String fileName = filePath.split('/').last;
                              return GestureDetector(
                                onTap: () async {
                                  try {
                                    await OpenFilex.open(filePath);
                                  } catch (e) {
                                    CustomWidgets.errorSnackBar(
                                        content: "Failed to open file");
                                  }
                                },
                                child: Container(
                                  width: 100,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: pinkColor,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: CustomText(
                                    text: fileName,
                                    textColor: whiteColor,
                                    maxlines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textSize: 11,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        if (selectedFiles.isNotEmpty)
                          SizedBox(
                            height: 2.h,
                          ),
                        GestureDetector(
                          onTap: () async {
                            await pickFiles();
                          },
                          child: const CertificateUploadWidget(),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomStrokeBtn(
                                onTap: () {
                                  Get.back();
                                },
                                title: "Cancel",
                              ),
                            ),
                            SizedBox(
                              width: 2.h,
                            ),
                            Expanded(
                              child: CustomButton(
                                onTap: () async {
                                  if (selectedFiles.isEmpty) {
                                    await pickFiles();
                                  } else {
                                    if (selectedFiles.isNotEmpty) {
                                      Get.back();
                                      try {
                                        List<Dio.MultipartFile> uploadFiles =
                                            selectedFiles.map(
                                          (filePath) {
                                            return Dio.MultipartFile
                                                .fromFileSync(
                                              filePath,
                                              filename:
                                                  filePath.split('/').last,
                                            );
                                          },
                                        ).toList();

                                        Dio.FormData formData =
                                            Dio.FormData.fromMap({
                                          "files": uploadFiles,
                                          "certificateName": name,
                                          if (isOtherCertificate)
                                            "otherCertificateName":
                                                otherCertificateName
                                        });
                                        submittedContractorsController
                                            .hitUploadCertificateFileApi(
                                                formData, id!);
                                      } catch (e) {
                                        Get.back();
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Failed to upload files: $e");
                                      }
                                    } else {
                                      CustomWidgets.errorSnackBar(
                                          content:
                                              "Please select at least one file.");
                                    }
                                  }
                                },
                                color: pinkColor,
                                title:
                                    selectedFiles.isEmpty ? "Select" : "Upload",
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget customSwitch(bool value, Function(bool) onChanged) {
    return Transform.scale(
      scale: 0.70,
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

  void _showEditDialog(Contractor userModel, int index) {
    listRolesController.text = userModel.rolesWorked ?? "";
    whatPreferController.text = userModel.preferredPiecesOfGear != null
        ? userModel.preferredPiecesOfGear!
            .map((e) => e.equipments.toString())
            .join(', ')
        : "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";
    onboardingController.whatPreferMap.clear();

    if (userModel.rolesWorked != null) {
      // Split and clean the roles string
      // List<String> roles = userModel.rolesWorked!
      //     .split(',')
      //     .map((e) => e.trim())
      //     .where((e) => e.isNotEmpty) // Remove empty entries
      //     .toList();

      // Get unique positions that aren't already selected
      var newPositions = onboardingController.positionsList.where((position) =>
          (userModel.roleExperience
              ?.map((e) => e.role)
              .contains(position.positionName)) ??
          false);
      for (var pos in newPositions) {
        if (!onboardingController.selectedPositions
            .any((p) => p.positionName == pos.positionName)) {
          onboardingController.selectedPositions.add(pos);
        }
      }
      for (var position in onboardingController.selectedPositions) {
        final matchingRole = userModel.roleExperience?.firstWhere(
          (roleExp) => roleExp.role == position.positionName,
        );

        if (matchingRole != null) {
          position.experience = matchingRole.experience;
        }
      }
      if (userModel.roleExperience != null) {
        for (var roleExp in userModel.roleExperience!) {
          final role = roleExp.role;
          final preferredGears = roleExp.preferredPieceOfGears
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
          if (role != null) {
            onboardingController.whatPreferMap.putIfAbsent(role, () => []);
            onboardingController.whatPreferMap[role]?.addAll(preferredGears);
          }
        }
      }
      // Add only the new unique positions
      // onboardingController.selectedPositions.addAll(newPositions);
    }
    if (index == 1) {
      showDialog(
        context: Get.context!,
        builder: (_) => Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Obx(
            () => GestureDetector(
              onTap: () {
                FocusScope.of(Get.context!).unfocus();
              },
              child: Container(
                width: double.infinity,
                // height: 50.h,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pinkColor, width: 1)),
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Edit Professional Information",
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
                          children: [
                            // CustomTextField(
                            //   controller: listRolesController,
                            //   hintText: "Type here",
                            //   heading: "Roles Worked",
                            // ),
                            // SizedBox(
                            //   height: 0.5.h,
                            // ),
                            // CustomTextField(
                            //   controller: whatPreferController,
                            //   hintText: "Type here",
                            //   heading: "Preferred pieces of gear",
                            // ),
                            // SizedBox(
                            //   height: 0.5.h,
                            // ),
                            // CustomTextField(
                            //   controller: certificateController,
                            //   hintText: "Type here",
                            //   heading:
                            //       "Certifications, accreditations and/or references",
                            // ),
                            // SizedBox(
                            //   height: 0.5.h,
                            // ),
                            const CustomText(
                              text: "List roles worked.",
                              textColor: whiteColor,
                              textSize: 11,
                            ),
                            CustomSearchableDropdown(
                              items: onboardingController.positionsList,
                              selectedPositionModel:
                                  onboardingController.selectedPositions.isEmpty
                                      ? null
                                      : onboardingController.selectedPositions
                                          .toList(), // Convert RxList to List

                              onChanged: (value) {
                                onboardingController.selectedPositions.value =
                                    value;
                                onboardingController.selectedPositions
                                    .refresh();
                              },
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            if (onboardingController
                                .selectedPositions.isNotEmpty)
                              const CustomText(
                                text: "Add Experience.",
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            if (onboardingController
                                .selectedPositions.isNotEmpty)
                              SizedBox(
                                height: 1.h,
                              ),
                            Obx(() {
                              return ListView.separated(
                                  separatorBuilder: (context, index) =>
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                  shrinkWrap: true,
                                  itemCount: onboardingController
                                      .selectedPositions.length,
                                  physics: onboardingController
                                              .selectedPositions.length >
                                          5
                                      ? const BouncingScrollPhysics()
                                      : const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    Positions model = onboardingController
                                        .selectedPositions[index];
                                    // Ensure you add a value, for example an empty string or a default value

                                    return Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                              color: whiteColor, width: 1),
                                          borderRadius:
                                              BorderRadius.circular(5)),
                                      child: Column(
                                        children: [
                                          Container(
                                            margin:
                                                EdgeInsets.only(bottom: 1.h),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 15, vertical: 10),
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: whiteColor,
                                                    width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                    child: CustomText(
                                                  text:
                                                      model.positionName ?? "",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                )),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 5,
                                                      vertical: 5),
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: whiteColor,
                                                          width: 1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5)),
                                                  child: Row(
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          int experience = (model
                                                                  .experience ??
                                                              0);
                                                          if (experience != 0) {
                                                            experience--;
                                                            model.experience =
                                                                experience;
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
                                                        width: 18.w,
                                                        child: Center(
                                                          child: CustomText(
                                                            text:
                                                                "${(model.experience ?? 0)} ${(model.experience ?? 0) == 0 ? "" : (model.experience ?? 0) == 1 ? "Year" : "Years"}"
                                                                    .toString(),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 11,
                                                          ),
                                                        ),
                                                      ),
                                                      InkWell(
                                                        onTap: () {
                                                          int experience = (model
                                                                  .experience ??
                                                              0);
                                                          if (experience < 99) {
                                                            experience++;
                                                          }
                                                          model.experience =
                                                              experience;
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
                                            positionName:
                                                model.positionName ?? "",
                                            selectedPositionModel: model,
                                          )
                                        ],
                                      ),
                                    );
                                  });
                            }),

                            // SizedBox(
                            //   height: 1.h,
                            // ),
                            // CustomTextField(
                            //   controller: whatPreferController,
                            //   heading:
                            //       "What are your preferred pieces of gear?",
                            //   hintText: "Enter text here...",
                            //   maxLines: 1,
                            //   textInputType: TextInputType.text,
                            //   textInputAction: TextInputAction.next,
                            // ),
                            SizedBox(
                              height: 1.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    // Update Button
                    SizedBox(
                      height: 2.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: CustomStrokeBtn(
                                onTap: () {
                                  onboardingController.selectedPositions
                                      .clear();
                                  onboardingController.selectedPositions
                                      .refresh();
                                  Get.back();
                                },
                                title: "Close")),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                          child: CustomButton(
                            onTap: () async {
                              Get.back();
                              List<Map<String, dynamic>> experienceArrayObject =
                                  [];
                              List<String> rolesWorkedList = [];

                              for (var element
                                  in onboardingController.selectedPositions) {
                                experienceArrayObject.add({
                                  "role": element.positionName ?? "",
                                  "experience": element.experience ?? 0,
                                  "preferredPieceOfGears":
                                      onboardingController.whatPreferMap[
                                              element.positionName ?? ""] ??
                                          [],
                                  "_id": element.sId ?? ""
                                });
                                if (element.positionName != null &&
                                    element.positionName!.isNotEmpty) {
                                  rolesWorkedList.add(element.positionName!);
                                }
                              }
                              await submittedContractorsController
                                  .hitUpdateContractorsPersonalInfoApi(
                                      id: userModel.id,
                                      rolesWorked: listRolesController.text,
                                      preferredPiecesOfGear:
                                          whatPreferController.text,
                                      roleExperience: experienceArrayObject

                                      // certificatesAccreditations: certificateController.text,
                                      )
                                  .then((value) async {
                                submittedContractorsController
                                    .hitGetContractorsById(Id: userModel.id);
                                await onboardingController.updateUserProfile();
                              });
                              Get.back();
                              // refresh the page
                            },
                            color: pinkColor,
                            title: "Update",
                            textSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else if (index == 2) {
      showDialog(
        context: Get.context!,
        builder: (_) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Container(
            width: double.infinity,
            height: 50.h,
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
                    text: "Edit Highlights and Goals",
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
                      children: [
                        CustomTextField(
                          controller: tellUsCareerController,
                          hintText: "Type here",
                          heading: "Tell us about your career highlights",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: professtionalGoalController,
                          hintText: "Type here",
                          heading: "What are your professional goals?",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                // Update Button
                SizedBox(
                  height: 2.h,
                ),
                CustomButton(
                  onTap: () async {
                    await submittedContractorsController
                        .hitUpdateContractorsHighlightsGoalsInfoApi(
                      id: userModel.id,
                      careerHighlights: tellUsCareerController.text,
                      professionalGoals: professtionalGoalController.text,
                    )
                        .then((value) async {
                      submittedContractorsController.hitGetContractorsById(
                          Id: userModel.id);
                      await onboardingController.updateUserProfile();
                    });
                    Get.back();
                    // refresh the page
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
    } else if (index == 3) {
      OnboardingController onboardingController =
          Get.put(OnboardingController());
      onboardingController.hitGetPositionsApi().then((value) {
        userModel.roleExperience?.forEach((element) {
          log("Role: ${element.role} Experience: ${element.experience} Position: ${element.role}");
          int index = onboardingController.positionsList
              .indexWhere((element1) => element1.positionName == element.role);
          if (index != -1) {
            onboardingController.positionsList[index].experience =
                element.experience;
          } else {
            onboardingController.positionsList.add(Positions(
              positionName: element.role,
              experience: element.experience,
            ));
          }
        });
      });

      showDialog(
        context: Get.context!,
        builder: (_) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Container(
            width: double.infinity,

            // height: 80.h,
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
                    text: "Edit Positions and Experience",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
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

                Obx(() {
                  return Expanded(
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
                                      border: Border.all(
                                          color: whiteColor, width: 1),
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
                  );
                }), // Update Button
                SizedBox(
                  height: 2.h,
                ),
                CustomButton(
                  onTap: () async {
                    await submittedContractorsController
                        .hitUpdateContractorsRolesExperienceInfoApi(
                      id: userModel.id,
                      roleExperience: onboardingController.positionsList
                          .map((e) => {
                                "role": e.positionName,
                                "experience": e.experience ?? 0
                              })
                          .toList(),
                    )
                        .then((value) async {
                      submittedContractorsController.hitGetContractorsById(
                          Id: userModel.id);
                      await onboardingController.updateUserProfile();
                    });
                    Get.back();
                    // refresh the page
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

  // void updateNotificationPreference(String key, bool value) async {
  //   onboardingController.userModel.value =
  //       Get.find<Storage>().restoreUserData();
  //   bool profileLogin = onboardingController
  //           .userModel.value.emailNotificationPreference?.isProfileLogin ??
  //       false;
  //   bool eventAdd = onboardingController
  //           .userModel.value.emailNotificationPreference?.isEventAdd ??
  //       false;
  //   bool eventUpdate = onboardingController
  //           .userModel.value.emailNotificationPreference?.isEventUpdate ??
  //       false;
  //   bool generateEstimate = onboardingController
  //           .userModel.value.emailNotificationPreference?.isGenerateEstimate ??
  //       false;
  //   bool blockEmails = onboardingController
  //           .userModel.value.emailNotificationPreference?.isBlockAllEmails ??
  //       false;
  //   var map = {
  //     "emailNotificationPreference": {
  //       "isProfileLogin": key == "isProfileLogin" ? value : profileLogin,
  //       "isEventAdd": key == "isEventAdd" ? value : eventAdd,
  //       "isEventUpdate": key == "isEventUpdate" ? value : eventUpdate,
  //       "isGenerateEstimate":
  //           key == "isGenerateEstimate" ? value : generateEstimate,
  //       "blockAllEmails": key == "blockAllEmails" ? value : blockEmails
  //     }
  //   };

  //   CustomWidgets.showLoader();

  //   await DioClient()
  //       .put(
  //           '${ApiUrls.emailNotificationPreference}/${onboardingController.userModel.value.id}',
  //           map)
  //       .then((value) {
  //     Get.back();
  //     if (value != null) {
  //       if (value.data["status"] == 200) {
  //         onboardingController.userModel.value.emailNotificationPreference =
  //             EmailNotificationPreference.fromJson(
  //                 value.data["data"]["emailNotificationPreference"]);
  //         Get.find<Storage>()
  //             .storeUserData(onboardingController.userModel.value);
  //         setState(() {});
  //       }
  //     }
  //   });
  // }

  hitTwoFactorApi(bool isTwoFactorAuthentication) async {
    onboardingController.userModel.value =
        Get.find<Storage>().restoreUserData();

    var map = {"isTwoFactorAuthentication": isTwoFactorAuthentication};

    CustomWidgets.showLoader();

    await DioClient().patch(ApiUrls.is2FAContractor, map).then((value) {
      Get.back();
      if (value != null) {
        if (value.data["status"] == 200) {
          onboardingController.userModel.value.isTwoFactorAuthentication =
              isTwoFactorAuthentication;
          Get.find<Storage>()
              .storeUserData(onboardingController.userModel.value);
          setState(() {});
        }
      }
    });
  }
}
