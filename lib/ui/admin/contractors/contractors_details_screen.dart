import 'dart:developer';

import 'dart:io';

import 'package:dio/dio.dart' as Dio;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:open_filex/open_filex.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/admin_model/contractor_agreements_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/edit_contractor_dialog.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/widget/preferred_gear_custom_textfield.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/airport_selection_inputbox.dart';
import 'package:showphaze/widgets/agreements_list_widget.dart';
import 'package:showphaze/widgets/certificate_upload_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import 'package:url_launcher/url_launcher.dart';

class ContractorsDetailsScreen extends StatefulWidget {
  const ContractorsDetailsScreen({super.key});

  @override
  State<ContractorsDetailsScreen> createState() =>
      _ContractorsDetailsScreenState();
}

class _ContractorsDetailsScreenState extends State<ContractorsDetailsScreen> {
  // Contractor model = Contractor();
  UserModel? userModel;

  String? id;
  final submittedContractorsController = Get.put(SubmitContractors());

  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final postalCodeController = TextEditingController();
  final companyNameController = TextEditingController();
  final preferredNameController = TextEditingController();
  final workerIdAdpController = TextEditingController();
  final emergencyContactNameController = TextEditingController();
  final emergencyContactNumberController = TextEditingController();
  final ageController = TextEditingController();
  final birthDateController = TextEditingController();
  // final einNumberController = TextEditingController();

  final listRolesController = TextEditingController();
  final whatPreferController = TextEditingController();
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();
  final addNewCertificate = TextEditingController();
  Map<String, dynamic> arguments = Get.arguments;

  OnboardingController onboardingController = Get.put(OnboardingController());

  String? selectedItem;
  final List<String> options = ['w2', '1099', 'V.C.', 'TBD'];

  @override
  void initState() {
    // model = Get.arguments;
    id = arguments['id'] as String?;

    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    Get.put(OnboardingLinksController());
    onboardingController.hitGetPositionsApi();

    submittedContractorsController.hitGetContractorsById(Id: id);
    if (id != null) {
      submittedContractorsController.hitGetContractorAgreementsById(
          contractorId: id!);
    }
    super.initState();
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
  void dispose() {
    submittedContractorsController.additionalAirports.clear();
    submittedContractorsController.localAirports.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Contractor contractors =
            submittedContractorsController.getAllContractorsModel.value;
        if (contractors.contractorType != null &&
            options.contains(contractors.contractorType)) {
          selectedItem = contractors.contractorType;
        } else {
          selectedItem = null;
        }
        return CustomBackgroundContainer(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Container(
                      height: 14.h,
                      width: 14.h,
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(100),
                        border: const Border(
                          top: BorderSide(
                            color: Color(0xff00BFCD),
                            width: 2,
                          ),
                        ),
                      ),
                      child: contractors.profileImage != null
                          ? CustomWidgets.cachedNetworkImageCustom(
                              imageUrl: contractors.profileImage ?? "")
                          : const Image(
                              image: AssetImage(
                                  'assets/images/ic_user_placeholder.png'),
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CustomText(
                          text: "Contractor Information",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                          maxlines: 1,
                        ),
                        if (userModel!.userRole != "coordinator")
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  _showEditDialog(contractors, 0);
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
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "First Name: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.firstName ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Middle Name: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.middleName?.isNotEmpty ??
                                            false
                                        ? contractors.middleName!
                                        : "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Last Name: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: contractors.lastName ?? "N/A",
                                      textColor: whiteColor,
                                      textSize: isTab() ? 10 : 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Contractor ID: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.profileId ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (contractors.contractorType == '1099' ||
                            contractors.contractorType == 'V.C.') ...[
                          const Divider(
                            color: pinkColor,
                            height: 20,
                          ),
                          Row(
                            children: [
                              CustomText(
                                text: "WorkMarket ID: ",
                                textColor: pinkColor,
                                textSize: isTab() ? 10 : 9,
                              ),
                              CustomText(
                                text: contractors.workBookId ?? "N/A",
                                textColor: whiteColor,
                                textSize: isTab() ? 10 : 9,
                              ),
                            ],
                          ),
                        ],
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          children: [
                            CustomText(
                              text: "Preferred Name: ",
                              textColor: pinkColor,
                              textSize: isTab() ? 10 : 9,
                            ),
                            Expanded(
                              child: CustomText(
                                text: contractors.preferredName ?? "N/A",
                                textColor: whiteColor,
                                textSize: isTab() ? 10 : 9,
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Email: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: CustomWidgets.getDisplayEmail(
                                                  contractors.email)
                                              .isEmpty
                                          ? "⚠ Missing Info"
                                          : contractors.email!,
                                      textColor: CustomWidgets.getDisplayEmail(
                                                  contractors.email)
                                              .isEmpty
                                          ? orangeColor
                                          : whiteColor,
                                      textSize: isTab() ? 10 : 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Phone: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.mobile == null ||
                                            contractors.mobile!.isEmpty
                                        ? "⚠ Missing Info"
                                        : CustomWidgets.formatMobileNumber(
                                            contractors.mobile!),
                                    style: TextStyle(
                                      color: (contractors.mobile == null ||
                                              contractors.mobile!.isEmpty)
                                          ? orangeColor
                                          : whiteColor,
                                    ),
                                    textSize: isTab() ? 10 : 9,
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Mailing Address: ",
                              textColor: pinkColor,
                              textSize: isTab() ? 10 : 9,
                            ),
                            Expanded(
                              child: CustomText(
                                text: contractors.mailingAddress ?? "",
                                textColor: whiteColor,
                                textSize: isTab() ? 10 : 9,
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CustomText(
                                  text: "City: ",
                                  textColor: pinkColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                CustomText(
                                  text: contractors.city ?? "",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: "State: ",
                                  textColor: pinkColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                CustomText(
                                  text: contractors.state ?? "",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: "Zip: ",
                                  textColor: pinkColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                CustomText(
                                  text: contractors.zipCode ?? "",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                              ],
                            )
                          ],
                        ),

                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Date of Birth: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.dateOfBirth ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "Age: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text:
                                        "${contractors.age ?? 'N/A'}" ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "Emergency Contact Name: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.emergencyContactName ??
                                        "N/A",
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "Emergency Contact Number: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: PhoneNumberFormatter
                                        .formattedPhoneNumber(contractors
                                                .emergencyContactNumber ??
                                            "N/A"),
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (contractors.companyName != null &&
                                contractors.companyName != '')
                              Row(
                                children: [
                                  CustomText(
                                    text: "Company Name: ",
                                    textColor: pinkColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                  CustomText(
                                    text: contractors.companyName.toString(),
                                    textColor: whiteColor,
                                    textSize: isTab() ? 10 : 9,
                                  ),
                                ],
                              ),
                            // Row(
                            //   children: [
                            //     CustomText(
                            //       text: "EIN Number: ",
                            //       textColor: pinkColor,
                            //       textSize: isTab() ? 10 : 9,

                            //     ),
                            //     CustomText(
                            //       text:
                            //       contractors.einNumber.toString() == 'null'
                            //           ? 'N/A'
                            //           : contractors.einNumber.toString(),
                            //       textColor: whiteColor,
                            //       textSize: isTab() ? 10 : 9,

                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                        if (contractors.companyName != null &&
                            contractors.companyName != '')
                          const Divider(
                            color: pinkColor,
                            height: 20,
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.start,
                            //   children: [
                            //     CustomText(
                            //       text: "Info: ",
                            //       textColor: pinkColor,
                            //       textSize: isTab() ? 10 : 9,

                            //     ),
                            //     CustomText(
                            //       text: contractors.ownCompany == true
                            //           ? "Vendor contractor"
                            //           : "1099/w2 contractor",
                            //       textColor: whiteColor,
                            //       textSize: isTab() ? 10 : 9,

                            //     ),
                            //   ],
                            // ),

                            if (userModel!.userRole == "coordinator")
                              Row(
                                children: [
                                  // if (userModel!.userRole != "coordinator")
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Verify Profile: ",
                                        textColor: pinkColor,
                                        textSize: 11,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      // if (contractors.approvedBy?.name == null ||
                                      //     contractors.approvedBy!.name!.isEmpty)
                                      if (userModel!.userRole == "coordinator")
                                        Transform.scale(
                                          scale: 0.70,
                                          child: Switch(
                                            value:
                                                contractors.isApproved ?? false,
                                            onChanged: (value) {
                                              hitUpdateContractorsIsApproveApi(
                                                  value: contractors.id);
                                            },
                                            activeColor: pinkColor,
                                            activeTrackColor: whiteColor,
                                            inactiveThumbColor: Colors.grey,
                                            inactiveTrackColor: Colors.white,
                                          ),
                                        ),
                                      if (contractors.approvedBy?.name != null)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              text:
                                                  "Approved by ${contractors.approvedBy?.name}",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: isTab() ? 10 : 9,
                                            ),
                                            CustomText(
                                              text: "on ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                    contractors.approvedOn ??
                                                        "",
                                                    "E MM/dd/yyyy",
                                                  ) == '' ? 'N/A' : CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                  contractors.approvedOn ?? "",
                                                  "MMM dd,yyyy",
                                                )}",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: isTab() ? 10 : 9,
                                            ),
                                          ],
                                        )
                                    ],
                                  ),
                                ],
                              ),
                            Row(
                              children: [
                                CustomText(
                                  text: "Status: ",
                                  textColor: pinkColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                CustomText(
                                  text: contractors.isActive ?? false
                                      ? "Active"
                                      : "Inactive",
                                  textColor: whiteColor,
                                  textSize: isTab() ? 10 : 9,
                                ),
                                Transform.scale(
                                  scale: 0.70,
                                  child: Switch(
                                    value: contractors.isActive ?? false,
                                    onChanged: (value) {
                                      setState(() {
                                        var value =
                                            contractors.isActive == false
                                                ? true
                                                : false;
                                        hitUpdateContractorsIsActiveApi(
                                            value: value);
                                      });
                                    },
                                    activeColor: pinkColor,
                                    activeTrackColor: whiteColor,
                                    inactiveThumbColor: Colors.grey,
                                    inactiveTrackColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // if (userModel!.userRole != "coordinator")
                        const Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        // if (userModel!.userRole != "coordinator")
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (contractors.contractorType != "thirdParty" &&
                                contractors.contractorType != "outSource" &&
                                (userModel!.userRole == "superAdmin" ||
                                    userModel?.canManageGusto == true))
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (contractors.contractorType !=
                                          "thirdParty" &&
                                      contractors.contractorType !=
                                          "outSource" &&
                                      (userModel!.userRole == "superAdmin" ||
                                          userModel?.canManageGusto == true))
                                    const CustomText(
                                      text: "HR Approved: ",
                                      textColor: pinkColor,
                                      textSize: 11,
                                    ),
                                  SizedBox(
                                    height: 0.5.h,
                                  ),
                                  // if (contractors.gustoApprovedBy?.name == null ||
                                  //     contractors.gustoApprovedBy!.name!.isEmpty)
                                  if (contractors.contractorType !=
                                          "thirdParty" &&
                                      contractors.contractorType !=
                                          "outSource" &&
                                      (userModel!.userRole == "superAdmin" ||
                                          userModel?.canManageGusto == true))
                                    Column(
                                      children: [
                                        // CustomText(
                                        //   text: "Not Approved",
                                        //   textColor: whiteColor,
                                        //   fontWeight: FontWeight.w300,
                                        //   textSize: isTab() ? 10 : 9,

                                        // ),
                                        // if (userModel!.userRole !=
                                        //     "coordinator")
                                        Row(
                                          children: [
                                            Transform.scale(
                                              scale: 0.70,
                                              child: Switch(
                                                value: contractors
                                                        .isGustoApproved ??
                                                    false,
                                                onChanged: (value) {
                                                  if (contractors
                                                              .contractorType !=
                                                          null &&
                                                      contractors
                                                              .contractorType !=
                                                          'NA') {
                                                    // print(model.contractorType);
                                                    CustomAlertDialog
                                                        .showAlertDialog(
                                                      onTap: () {
                                                        Get.back();
                                                        hitToggleGustoContractor(
                                                            value:
                                                                contractors.id);
                                                      },
                                                      title: "Alert!",
                                                      subTitle:
                                                          "Are you sure you want to ${value ? "HR approve" : "HR unapprove"} ${contractors.firstName} ${contractors.lastName}?",
                                                      btnText: "Proceed",
                                                    );
                                                    // ShowPasswordDialog
                                                    //     .showConfirmTextFieldDialog(
                                                    //         onTap: () {
                                                    //           Get.back();
                                                    //           hitToggleGustoContractor(
                                                    //               value: contractors
                                                    //                   .id);
                                                    //         },
                                                    //         title:
                                                    //             'Please type "Confirm" to approve ${contractors.firstName ?? "N/A"} ${contractors.lastName ?? "N/A"}');
                                                  } else if (contractors
                                                          .isApproved ==
                                                      false) {
                                                    CustomWidgets.errorSnackBar(
                                                        content:
                                                            'You have to verify contractor first.');
                                                  } else {
                                                    CustomWidgets.errorSnackBar(
                                                        content:
                                                            'You have to assign contractor type first.');
                                                  }
                                                },
                                                activeColor: pinkColor,
                                                activeTrackColor: whiteColor,
                                                inactiveThumbColor: Colors.grey,
                                                inactiveTrackColor:
                                                    Colors.white,
                                              ),
                                            ),
                                            contractors.gustoData == null ||
                                                    contractors
                                                        .gustoData!.isEmpty
                                                ? Tooltip(
                                                    decoration: BoxDecoration(
                                                      color: blackColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                    ),
                                                    triggerMode:
                                                        TooltipTriggerMode.tap,
                                                    message:
                                                        "No saved data found",
                                                    child: const Icon(
                                                        Icons.info,
                                                        color: whiteColor),
                                                  )
                                                : IconButton(
                                                    onPressed: () {
                                                      showDialog(
                                                        context: Get.context!,
                                                        builder: (context) {
                                                          return Dialog(
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              decoration:
                                                                  BoxDecoration(
                                                                color:
                                                                    blackColor,
                                                                border: Border.all(
                                                                    color:
                                                                        pinkColor),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            5),
                                                              ),
                                                              child:
                                                                  SingleChildScrollView(
                                                                child: Column(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .min,
                                                                  children: [
                                                                    ListView
                                                                        .builder(
                                                                      physics:
                                                                          const NeverScrollableScrollPhysics(),
                                                                      shrinkWrap:
                                                                          true,
                                                                      itemCount: contractors
                                                                          .gustoData
                                                                          ?.length,
                                                                      padding:
                                                                          EdgeInsets
                                                                              .zero,
                                                                      itemBuilder:
                                                                          (context,
                                                                              index) {
                                                                        final data =
                                                                            contractors.gustoData?[index];
                                                                        final isApproved =
                                                                            data?.gustoApprovedBy !=
                                                                                null;
                                                                        final title = isApproved
                                                                            ? "Approved"
                                                                            : "Unapproved";

                                                                        return Padding(
                                                                          padding: const EdgeInsets
                                                                              .all(
                                                                              8.0),
                                                                          child:
                                                                              Column(
                                                                            children: [
                                                                              Row(
                                                                                children: [
                                                                                  CustomText(
                                                                                    text: "$title by: ",
                                                                                    textColor: greenColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                  CustomText(
                                                                                    text: isApproved ? data?.gustoApprovedBy?.name ?? "N/A" : data?.gustoUnApprovedBy?.name ?? "N/A",
                                                                                    textColor: whiteColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              SizedBox(height: .5.h),
                                                                              Row(
                                                                                children: [
                                                                                  CustomText(
                                                                                    text: "$title at: ",
                                                                                    textColor: greenColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                  CustomText(
                                                                                    text: isApproved ? CustomWidgets.formattedStringDateYy(data?.gustoApprovedOn ?? "") : CustomWidgets.formattedStringDateYy(data?.gustoUnApprovedOn ?? ""),
                                                                                    textColor: whiteColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              SizedBox(height: .5.h),
                                                                              Row(
                                                                                children: [
                                                                                  const CustomText(
                                                                                    text: "Contractor Type: ",
                                                                                    textColor: greenColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                  CustomText(
                                                                                    text: isApproved ? data?.approveContractorType ?? "N/A" : data?.unApproveContractorType ?? "N/A",
                                                                                    textColor: whiteColor,
                                                                                    textSize: 10,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                              const Divider(color: pinkColor),
                                                                            ],
                                                                          ),
                                                                        );
                                                                      },
                                                                    ),
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          8.0),
                                                                      child:
                                                                          CustomButton(
                                                                        onTap:
                                                                            () {
                                                                          Get.back();
                                                                        },
                                                                        color:
                                                                            pinkColor,
                                                                        title:
                                                                            "Close",
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      );
                                                    },
                                                    icon: const Icon(Icons.info,
                                                        color: whiteColor),
                                                  )
                                          ],
                                        ),
                                        // SizedBox(
                                        //   height: isTab() ? 3.h : 4.5.h,
                                        //   width: isTab() ? 18.w : 35.w,
                                        //   child: CustomButton(
                                        //     onTap: () {
                                        //       if (contractors.contractorType !=
                                        //               null &&
                                        //           contractors.contractorType !=
                                        //               'NA') {
                                        //         // print(model.contractorType);
                                        //         ShowPasswordDialog
                                        //             .showConfirmTextFieldDialog(
                                        //                 onTap: () {
                                        //                   Get.back();
                                        //                   hitUpdateContractorsIsGustoApproveApi(
                                        //                       value:
                                        //                           contractors.id);
                                        //                 },
                                        //                 title:
                                        //                     'Please type "Confirm" to approve ${contractors.firstName ?? "N/A"} ${contractors.lastName ?? "N/A"}');
                                        //       } else {
                                        //         CustomWidgets.errorSnackBar(
                                        //             content:
                                        //                 'You have to assign contractor type first.');
                                        //       }
                                        //       // hitUpdateContractorsIsApproveApi(
                                        //       //     value: contractors.id);
                                        //     },
                                        //     color: pinkColor,
                                        //     title: "APPROVE",
                                        //     textSize: isTab() ? 12 : 7.sp,
                                        //   ),
                                        // )
                                      ],
                                    ),

                                  /////
                                  ///

                                  if (contractors.contractorType ==
                                          "thirdParty" &&
                                      (userModel!.userRole == "superAdmin" ||
                                          userModel!.canManageGusto == true))
                                    InkWell(
                                      onTap: () async {
                                        // Show confirmation dialog for offboarding
                                        if (contractors.isOnBoarding == true) {
                                          CustomAlertDialog.showAlertDialog(
                                            onTap: () async {
                                              Get.back(); // Close confirmation dialog
                                              await submittedContractorsController
                                                  .hitToggleOnboardingContractor(
                                                contractorId: contractors.id!,
                                              );
                                            },
                                            title: "Alert",
                                            subTitle:
                                                "Are you sure you want to offboard this third-party contractor?",
                                            btnText: "Offboard",
                                          );
                                        } else {
                                          // Direct onboarding without confirmation
                                          await submittedContractorsController
                                              .hitToggleOnboardingContractor(
                                            contractorId: contractors.id!,
                                          );
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Icon(
                                            contractors.isOnBoarding!
                                                ? Icons.person_remove
                                                : Icons.person_add,
                                            color: pinkColor,
                                            size: isTab() ? 30 : 24,
                                          ),
                                          SizedBox(
                                            width: 2.w,
                                          ),
                                          CustomText(
                                            text: contractors.isOnBoarding!
                                                ? "Offboard Contractor"
                                                : "Onboard Contractor",
                                            textColor: pinkColor,
                                            textSize: isTab() ? 4.sp : 8.sp,
                                          ),
                                        ],
                                      ),
                                    ),

                                  // if (contractors.gustoApprovedBy?.name != null)
                                  //   Column(
                                  //     crossAxisAlignment:
                                  //         CrossAxisAlignment.start,
                                  //     children: [
                                  //       CustomText(
                                  //         text:
                                  //             "by ${contractors.gustoApprovedBy?.name}",
                                  //         textColor: whiteColor,
                                  //         fontWeight: FontWeight.w300,
                                  //         textSize: isTab() ? 10 : 9,
                                  //       ),
                                  //       CustomText(
                                  //         text: "on ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                  //               contractors.gustoApprovedOn ?? "",
                                  //               "E MM/dd/yyyy",
                                  //             ) == '' ? 'N/A' : CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                  //             contractors.gustoApprovedOn ?? "",
                                  //             "MMM dd,yyyy",
                                  //           )}",
                                  //         textColor: whiteColor,
                                  //         fontWeight: FontWeight.w300,
                                  //         textSize: isTab() ? 10 : 9,
                                  //       ),
                                  //     ],
                                  //   )
                                  // : userModel!.userRole == "coordinator"
                                  //     ? SizedBox.shrink()
                                  // : SizedBox(
                                  //     height: 4.h,
                                  //     width: 25.w,
                                  //     child: CustomButton(
                                  //       onTap: () {
                                  //         hitUpdateContractorsIsApproveApi(
                                  //             value: model.id);
                                  //       },
                                  //       color: pinkColor,
                                  //       title: "Approve",
                                  //       textSize: 5.sp,
                                  //     ),
                                  //   )
                                ],
                              ),
                            // CustomText(text: "Select contractor type",textSize: 11,textColor: pinkColor,),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Contractor type",
                                  textSize: 11,
                                  textColor: pinkColor,
                                ),
                                SizedBox(
                                  height: 0.5.h,
                                ),
                                // Conditional widget: Show value or dropdown
                                (contractors.contractorType == "thirdParty" ||
                                        contractors.contractorType ==
                                            "outSource" ||
                                        userModel?.userRole == "coordinator")
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12, horizontal: 16),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(color: whiteColor),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CustomText(
                                              text: userModel?.userRole ==
                                                      "coordinator"
                                                  ? (contractors
                                                          .contractorType ??
                                                      "N/A")
                                                  : contractors
                                                              .contractorType ==
                                                          "thirdParty"
                                                      ? "Third Party"
                                                      : "Out Source",
                                              textSize: 10,
                                              textColor: whiteColor,
                                            ),
                                            // Only show icon for third party contractors
                                            if (contractors.contractorType ==
                                                "thirdParty") ...[
                                              const SizedBox(width: 8),
                                              Icon(
                                                contractors.isOnBoarding ==
                                                        false
                                                    ? Icons
                                                        .cancel // Red X icon for false
                                                    : Icons
                                                        .check_circle, // Green checkmark for true
                                                size: 16,
                                                color:
                                                    contractors.isOnBoarding ==
                                                            false
                                                        ? Colors.red
                                                        : Colors.green,
                                              ),
                                            ],
                                          ],
                                        ),
                                      )
                                    :
                                    // Show the dropdown for other contractor types
                                    Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border:
                                                Border.all(color: whiteColor)),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton2<String>(
                                            isDense: true,
                                            value: selectedItem,
                                            dropdownStyleData:
                                                DropdownStyleData(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: whiteColor),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                color: Colors
                                                    .black, // Background color for dropdown
                                              ),
                                            ),
                                            items: options.map((item) {
                                              return DropdownMenuItem<String>(
                                                value: item,
                                                child: CustomText(
                                                  text: item,
                                                  textSize: 10,
                                                  textColor: whiteColor,
                                                ),
                                              );
                                            }).toList(),
                                            onChanged: (String? value) {
                                              // Get onboarding links controller
                                              final onboardingLinksController =
                                                  Get.put(
                                                      OnboardingLinksController());

                                              // Check if the selected contractor type has an onboarding link
                                              bool hasOnboardingLink =
                                                  onboardingLinksController
                                                      .contractorTypeLinks
                                                      .any((link) =>
                                                          link.contractorType ==
                                                          value);

                                              // Create a reactive variable for the toggle
                                              RxBool sendOnboardingLink =
                                                  false.obs;

                                              // Create additional widgets for the dialog
                                              List<Widget> additionalWidgets =
                                                  [];
                                              if (value != "TBD" &&
                                                  value != "w2") {
                                                additionalWidgets.add(
                                                  Obx(() =>
                                                      SendOnboardingLinkWidget(
                                                        contractorType: value,
                                                        sendOnboardingLink:
                                                            sendOnboardingLink
                                                                .value,
                                                        onChanged: (val) =>
                                                            sendOnboardingLink
                                                                    .value =
                                                                val ?? false,
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 8.0),
                                                        textSize: 12.0,
                                                        linkMessageTextSize:
                                                            16.0,
                                                        useCheckbox: false,
                                                      )),
                                                );
                                              }

                                              CustomAlertDialog.showAlertDialog(
                                                onTap: () {
                                                  Get.back();
                                                  submittedContractorsController
                                                      .hitToggleContractorTypeApi(
                                                          id: contractors.id!,
                                                          value: value!,
                                                          contractorsId:
                                                              contractors.id,
                                                          triggerEmail:
                                                              sendOnboardingLink
                                                                  .value);
                                                },
                                                title: "Confirmation!",
                                                subTitle:
                                                    "Are you sure you want to assign type '$value' to '${contractors.firstName ?? "N/A"} ${contractors.lastName ?? "N/A"}'?",
                                                btnText: "Assign Type",
                                                additionalWidgets:
                                                    additionalWidgets,
                                              );
                                            },
                                            hint: const Text(
                                              "Select Options",
                                              style:
                                                  TextStyle(color: Colors.grey),
                                            ),
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                        ),
                                      ),
                              ],
                            )

                            // ContractorTypeDropdown(
                            //   contractorType: contractors.contractorType,
                            //   contractorsId: contractors.id,
                            //   options: const ['w2', '1099', 'V.C.'],
                            //   model: contractors,
                            //   onClearFilters: () {},
                            // )
                          ],
                        ),
                        // if (contractors.contractorType != "thirdParty" &&
                        //     contractors.contractorType != "outSource" &&
                        //     (userModel!.userRole == "superAdmin" ||
                        //         userModel?.canManageGusto == true))
                        if (contractors.resume != null)
                          Divider(
                            color: pinkColor,
                            height: 2.h,
                          ),
                        if (contractors.resume != null)
                          CustomStrokeBtn(
                              onTap: () {
                                if (contractors.resume != null) {
                                  launchUrl(Uri.parse(contractors.resume!));
                                }
                              },
                              title: "View Resume")

                        // CustomText(
                        //   text: "Preferred Airports:",
                        //   textColor: pinkColor,
                        //   textSize: 11,
                        // ),

                        // contractors.preferredAirports == null
                        //     ? CustomText(
                        //         text: "N/A",
                        //         textColor: whiteColor,
                        //         textSize: 12,
                        //       )
                        //     : PreferredAirportsChips(
                        //         preferredAirports:
                        //             contractors.preferredAirports ?? []),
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
                        const CustomText(
                          text: "Professional Information",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                          maxlines: 1,
                        ),
                        if (userModel!.userRole != "coordinator")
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
                        // contractors.rolesWorked == '' ||
                        //         contractors.rolesWorked == null
                        //     ? CustomText(
                        //         text: "N/A",
                        //         textColor: whiteColor,
                        //         textSize: 12,
                        //       )
                        //     : RolesChips(
                        //         rolesWorked: contractors.rolesWorked ?? ""),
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
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.white),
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
                        // Divider(
                        //   color: pinkColor,
                        //   height: 2.h,
                        // ),
                        // CustomText(
                        //   text:
                        //       "certifications, accreditations and/or references.: ",
                        //   textColor: pinkColor,
                        //   textSize: 11,
                        // ),
                        // contractors.certificatesAccreditations == '' ||
                        //         contractors.certificatesAccreditations == null
                        //     ? CustomText(
                        //         text: "N/A",
                        //         textColor: whiteColor,
                        //         textSize: 12,
                        //       )
                        //     : RolesChips(
                        //         rolesWorked:
                        //             contractors.certificatesAccreditations ??
                        //                 ""),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),

                  // Highlights and Goals
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CustomText(
                          text: "Highlights and Goals",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                          maxlines: 1,
                        ),
                        if (userModel!.userRole != "coordinator")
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
                          text: "Tell us about your career highlights:",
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
                          text: "What are your professional goals?:",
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
                  // Accepted Agreements
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "Accepted Agreements",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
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
                    height: 2.h,
                  ),
                  // Positions and experience
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       CustomText(
                  //         text: "Positions and Experience",
                  //         textAlign: TextAlign.center,
                  //         textColor: whiteColor,
                  //         fontWeight: FontWeight.w300,
                  //         textSize: 12,
                  //         maxlines: 1,
                  //       ),
                  //       if (userModel!.userRole != "coordinator")
                  //         InkWell(
                  //           onTap: () {
                  //             _showEditDialog(contractors, 3);
                  //           },
                  //           child: Image(
                  //             image: const AssetImage(
                  //                 "assets/images/ic_edit_admin.png"),
                  //             height: 4.25.h,
                  //           ),
                  //         ),
                  //     ],
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: 2.h,
                  // ),
                  // Container(
                  //   width: double.infinity,
                  //   decoration: BoxDecoration(
                  //       border: Border.all(color: pinkColor),
                  //       borderRadius: BorderRadius.circular(5)),
                  //   padding: const EdgeInsets.all(15),
                  //   child: Column(
                  //     children: [
                  //       ListView.separated(
                  //         padding: EdgeInsets.zero,
                  //         shrinkWrap: true,
                  //         physics: const NeverScrollableScrollPhysics(),
                  //         itemCount: contractors.roleExperience
                  //                 ?.where((e) => e.experience != 0)
                  //                 .length ??
                  //             0,
                  //         separatorBuilder: (context, index) => Divider(
                  //           color: pinkColor,
                  //           height: 2.h,
                  //         ),
                  //         itemBuilder: (context, index) {
                  //           return Column(
                  //             crossAxisAlignment: CrossAxisAlignment.start,
                  //             children: [
                  //               CustomText(
                  //                 text:
                  //                     "Position: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].role}",
                  //                 textColor: pinkColor,
                  //                 textSize: 11,
                  //               ),
                  //               CustomText(
                  //                 text:
                  //                     "Experience: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].experience} Year",
                  //                 textColor: whiteColor,
                  //                 textSize: 12,
                  //               ),
                  //             ],
                  //           );
                  //         },
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: 2.h,
                  // ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "Certifications",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                          maxlines: 1,
                        ),
                        // hasAnyCertificateUploaded(contractors)
                        //     ? InkWell(
                        //         onTap: () {
                        //           showCertificateDialog(contractors);
                        //         },
                        //         child: Image(
                        //           image: const AssetImage(
                        //               "assets/images/ic_edit_admin.png"),
                        //           height: 4.25.h,
                        //         ),
                        //       )
                        //     : SizedBox.shrink(),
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
                            itemCount: contractors.certifications?.length ?? 0,
                            itemBuilder: (BuildContext context, int index) {
                              final certificate =
                                  contractors.certifications?[index];
                              submittedContractorsController.otherStatus.value =
                                  certificate?.other?.status ?? false;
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
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                text: "Airports",
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: isTab() ? 4.sp : 12.sp,
                                maxlines: 1,
                              ),
                              // Row(
                              //   children: [
                              //     InkWell(
                              //       onTap: () {
                              //         _showEditDialog(contractors, 2);
                              //       },
                              //       child: Image(
                              //         image: const AssetImage(
                              //             "assets/images/ic_edit_admin.png"),
                              //         height: 4.25.h,
                              //       ),
                              //     ),
                              //   ],
                              // ),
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
                                children:
                                    contractors.preferredAirportIds?.map((e) {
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
                                children:
                                    contractors.additionalAirportIds?.map((e) {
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

                  if (userModel!.userRole != "coordinator")
                    InkWell(
                      onTap: () {
                        CustomAlertDialog.showAlertDialog(
                          title: "Confirmation!",
                          subTitle:
                              "Are you sure you want to delete ${contractors.firstName ?? "N/A"} ${contractors.lastName ?? "N/A"}?",
                          onTap: () async {
                            Get.back();
                            submittedContractorsController
                                .hitDeleteContractorsInfoApi(
                                    Id: contractors.id);
                          },
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: redColor,
                            borderRadius: BorderRadius.circular(5)),
                        padding: const EdgeInsets.all(15),
                        alignment: Alignment.center,
                        child: const CustomText(
                          text: "Delete",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(
                    height: 2.h,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  void showCertificateDialog(Contractor contractors) {
    submittedContractorsController.otherStatus.value = false;
    showDialog(
      context: Get.context!,
      builder: (context) {
        return StatefulBuilder(builder: (setState, context) {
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
                                      certificationDetail =
                                          certificate?.forklift;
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
        });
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
      // margin: const EdgeInsets.symmetric(vertical: 8),
      // decoration: BoxDecoration(
      //   border: Border.all(color: pinkColor),
      //   borderRadius: BorderRadius.circular(5),
      // ),
      // padding: const EdgeInsets.all(8),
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

    return Obx(
      () => Container(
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
                customSwitch(submittedContractorsController.otherStatus.value,
                    (e) {
                  if (submittedContractorsController.otherStatus.value ==
                      false) {
                    submittedContractorsController.otherStatus.value = true;
                  } else if (submittedContractorsController.otherStatus.value ==
                          true &&
                      otherCertification.certificates.isEmpty) {
                    submittedContractorsController.otherStatus.value = false;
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

                        submittedContractorsController.otherStatus.value =
                            false;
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
                                text: certificate.files?[fileIndex].fileName ??
                                    "",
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
            if (submittedContractorsController.otherStatus.value == true)
              submittedContractorsController.isAddCertificate.value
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

                          submittedContractorsController
                              .isAddCertificate.value = false;
                          addNewCertificate.clear();
                        }
                      },
                    )
                  : InkWell(
                      onTap: () {
                        submittedContractorsController.isAddCertificate.value =
                            true;
                      },
                      child: const CustomText(
                        text: "Add New Certificate",
                        textSize: 12,
                        fontWeight: FontWeight.w500,
                        textColor: pinkColor,
                      )),
          ],
        ),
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
                                    Get.back();
                                    if (selectedFiles.isNotEmpty) {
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

  hitUpdateContractorsIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/$id",
      {"isActive": value},
    ).then((value) async {
      Get.back();
      if (value?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(content: value?.data['message'] ?? "");
        await Future.delayed(const Duration(milliseconds: 700));

        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          submittedContractorsController.hitGetContractorsById(Id: id);
          submittedContractorsController.hitGetAllContractorsApi();
          // hitGetAllContractorsApi();
          Get.back();
        });
      } else {
        CustomWidgets.errorSnackBar(content: value?.data['message'] ?? "");
      }
    });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) async {
      Get.back();
      if (value?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(content: value?.data['message'] ?? "");
        await Future.delayed(const Duration(milliseconds: 700));

        WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
          // hitGetAllContractorsApi();
          submittedContractorsController.hitGetContractorsById(Id: id);

          submittedContractorsController.hitGetAllContractorsApi();
          Get.back();
        });
      } else {
        CustomWidgets.errorSnackBar(content: value?.data['message'] ?? "");
      }
      Get.back();
    });
  }

  hitUpdateContractorsIsGustoApproveApi({value}) async {
    print("value $value");
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.gustoApproveContractor}?contractorId=$value",
      {},
    ).then((value) {
      Get.back();
      submittedContractorsController.hitGetContractorsById(Id: id);
    });
  }

  hitToggleGustoContractor({value}) async {
    CustomWidgets.showLoader();
    await DioClient().put(
      "${ApiUrls.toggleGustoContractor}?contractorId=$value",
      {},
    ).then((value) async {
      Get.back();
      if (value != null) {
        if (value.data['success'] == true) {
          CustomWidgets.successSnackBar(content: value.data['message'] ?? "");
          await Future.delayed(const Duration(milliseconds: 700));

          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            // hitGetAllContractorsApi();
            submittedContractorsController.hitGetContractorsById(Id: id);
            submittedContractorsController.hitGetAllContractorsApi();
            // submittedContractorsController.hitGetAllContractorsApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: value.data['message']);
        }
      }
    });
  }

  void _showEditDialog(Contractor userModel, int index) {
    //userModel = Get.find<Storage>().restoreUserData();
    submittedContractorsController.selectedPlaces.clear();
    submittedContractorsController.additionalAirports.clear();
    submittedContractorsController.localAirports.clear();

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
    workerIdAdpController.text = userModel.profileId ?? "";
    workerIdAdpController.text = userModel.profileId ?? "";
    emergencyContactNameController.text = userModel.emergencyContactName ?? "";
    emergencyContactNumberController.text =
        PhoneNumberFormatter.formattedPhoneNumber(
            userModel.emergencyContactNumber ?? "");
    birthDateController.text = userModel.dateOfBirth ?? "";
    if (userModel.age != null) {
      ageController.text = userModel.age.toString();
    }

    userModel.preferredAirports?.forEach((airport) {
      submittedContractorsController.selectedPlaces.add({
        "name": airport.value ?? "",
        "type": airport.type ?? "",
      });
    });

    userModel.preferredAirportIds?.forEach((airport) {
      if (airport.id is Id) {
        final Id id = airport.id as Id;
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
            radius:
                airport.radius?.toInt() ?? 50, // using radius from AirportId
          ),
        );
      }
    });
    userModel.additionalAirportIds?.forEach((airport) {
      if (airport.id is Id) {
        final Id id = airport.id as Id;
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
            radius:
                airport.radius?.toInt() ?? 50, // using radius from AirportId
          ),
        );
      }
    });

    // einNumberController.text = (userModel.einNumber ?? '').toString();

    /*if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }
    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }*/
    listRolesController.text = userModel.rolesWorked ?? "";

    onboardingController.whatPreferMap.clear();
    if (userModel.rolesWorked != null) {
      // Split and clean the roles string
      // List<String> roles = userModel.rolesWorked!
      //     .split(',')
      //     .map((e) => e.trim())
      //     .where((e) => e.isNotEmpty) // Remove empty entries
      //     .toList();

      // Get unique positions that aren't already selected
      // var newPositions = onboardingController.positionsList
      //     .where((position) =>
      //         userModel.roleExperience.(position.positionName) &&
      //         !onboardingController.selectedPositions
      //             .any((p) => p.positionName == position.positionName))
      //     .toList();
      var newPositions = onboardingController.positionsList.where((position) =>
          (userModel.roleExperience
              ?.map((e) => e.role)
              .contains(position.positionName)) ??
          false);

      // Add only the new unique positions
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
      // onboardingController.selectedPositions.addAll(newPositions);
      // Update whatPreferMap for each role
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
    }

    whatPreferController.text = userModel.preferredPiecesOfGear != null
        ? userModel.preferredPiecesOfGear!
            .map((e) => e.equipments.toString())
            .join(', ')
        : "";

    // certificateController.text = userModel.certificatesAccreditations ?? "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";
    if (index == 0) {
      EditContractorDialog.show(
        context: Get.context!,
        userModel: userModel,
        submittedContractorsController: submittedContractorsController,
        onboardingController: onboardingController,
        onUpdateSuccess: () {
          submittedContractorsController.hitGetContractorsById(
              Id: userModel.id);
          submittedContractorsController.hitGetAllContractorsApi();
        },
      );
    } else if (index == 1) {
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
                            // CustomTextField(
                            //   controller: listRolesController,
                            //   heading: "List roles worked.",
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
                                      rolesWorked: rolesWorkedList.join(", "),
                                      preferredPiecesOfGear:
                                          whatPreferController.text,
                                      roleExperience: experienceArrayObject
                                      // certificatesAccreditations: certificateController.text,
                                      )
                                  .then((value) {
                                submittedContractorsController
                                    .hitGetContractorsById(Id: userModel.id);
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
      ).then((_) {
        onboardingController.selectedPositions.clear();
      });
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
                    if (validate()) {
                      await submittedContractorsController
                          .hitUpdateContractorsHighlightsGoalsInfoApi(
                        id: userModel.id,
                        careerHighlights: tellUsCareerController.text,
                        professionalGoals: professtionalGoalController.text,
                      )
                          .then((value) {
                        submittedContractorsController.hitGetContractorsById(
                            Id: userModel.id);
                      });
                      Get.back();
                      // refresh the page
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: "Please fill all the fields");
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
            width: double.maxFinite,
            height: 80.h,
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
                    if (validate()) {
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
                          .then((value) {
                        submittedContractorsController.hitGetContractorsById(
                            Id: userModel.id);
                      });
                      Get.back();
                      // refresh the page
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: "Please fill all the fields");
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

  bool validate() {
    if (nameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return false;
    }
    if (lastNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return false;
    }
    if (emailController.text.trim().isNotEmpty &&
        !CustomWidgets.validateEmail(emailController.text.trim())) {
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
}

class RolesChips extends StatelessWidget {
  final String rolesWorked;

  const RolesChips({super.key, required this.rolesWorked});

  @override
  Widget build(BuildContext context) {
    List<String> roles =
        rolesWorked.split(',').map((role) => role.trim()).toList();

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: roles
          .map((role) => Chip(
                label: Text(
                  role,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}

class PreferredAirportsChips extends StatelessWidget {
  final List<PreferredAirport> preferredAirports;

  const PreferredAirportsChips({super.key, required this.preferredAirports});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: preferredAirports
          .map((airport) => Chip(
                label: CustomText(
                  text: airport.value ?? "",
                  textColor: whiteColor,
                  textSize: 10,
                ),
                backgroundColor:
                    (airport.type == "cities") ? pinkColor : redColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      50), // Adjust to make the chip cylindrical
                ),
              ))
          .toList(),
    );
  }
}
