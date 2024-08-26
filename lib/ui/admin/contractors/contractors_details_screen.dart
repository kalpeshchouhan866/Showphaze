import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class ContractorsDetailsScreen extends StatefulWidget {
  const ContractorsDetailsScreen({super.key});

  @override
  State<ContractorsDetailsScreen> createState() =>
      _ContractorsDetailsScreenState();
}

class _ContractorsDetailsScreenState extends State<ContractorsDetailsScreen> {
  Contractor model = Contractor();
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
  final einNumberController = TextEditingController();

  final listRolesController = TextEditingController();
  final whatPreferController = TextEditingController();
  final certificateController = TextEditingController();

  final tellUsCareerController = TextEditingController();
  final professtionalGoalController = TextEditingController();
  @override
  void initState() {
    model = Get.arguments;
    submittedContractorsController.hitGetContractorsById(Id: model.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        Contractor contractors =
            submittedContractorsController.getAllContractorsModel.value;
        return Container(
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage("assets/images/ic_loginbg.png"),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7),
                BlendMode.darken,
              ),
            ),
          ),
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
                            width: 5,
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
                        CustomText(
                          text: "Contractor Information",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12.sp,
                          maxlines: 1,
                        ),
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
                                    text: "FirstName: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: contractors.firstName ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Row(
                                children: [
                                  CustomText(
                                    text: "LastName: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: contractors.lastName ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: 9,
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
                                    text: "Email: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: contractors.email ?? "N/A",
                                      textColor: whiteColor,
                                      textSize: 9,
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
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: CustomWidgets.formatMobileNumber(
                                        contractors.mobile ?? ""),
                                    textColor: whiteColor,
                                    textSize: 9,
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
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            CustomText(
                              text: "Mailing Address: ",
                              textColor: pinkColor,
                              textSize: 9,
                            ),
                            Expanded(
                              child: CustomText(
                                text: contractors.mailingAddress ?? "",
                                textColor: whiteColor,
                                textSize: 9,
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
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: contractors.city ?? "",
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: "State: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: contractors.state ?? "",
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: "Zip: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: contractors.zipCode ?? "",
                                  textColor: whiteColor,
                                  textSize: 9,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CustomText(
                                  text: "Company: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: contractors.companyName == ''
                                      ? 'N/A'
                                      : contractors.companyName.toString(),
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: "EIN Number: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text:
                                      contractors.einNumber.toString() == 'null'
                                          ? 'N/A'
                                          : contractors.einNumber.toString(),
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ],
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
                              text: "Info: ",
                              textColor: pinkColor,
                              textSize: 9,
                            ),
                            CustomText(
                              text: contractors.ownCompany == true
                                  ? "Own Company"
                                  : "Work Individual",
                              textColor: whiteColor,
                              textSize: 9,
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
                                  text: "Status: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                CustomText(
                                  text: contractors.isActive ?? false
                                      ? "Active"
                                      : "Inactive",
                                  textColor: whiteColor,
                                  textSize: 9,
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
                            Row(
                              children: [
                                CustomText(
                                  text: "Gusto Approved: ",
                                  textColor: pinkColor,
                                  textSize: 9,
                                ),
                                (model.approvedBy?.name != null)
                                    ? Column(
                                        children: [
                                          CustomText(
                                            text:
                                                "by ${model.approvedBy?.name}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                          ),
                                          CustomText(
                                            text: "on ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                  model.approvedOn ?? "",
                                                  "MM/dd/yyyy",
                                                ) == '' ? 'N/A' : CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                model.approvedOn ?? "",
                                                "MMM dd,yyyy",
                                              )}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 9,
                                          ),
                                        ],
                                      )
                                    : SizedBox(
                                        height: 4.h,
                                        width: 25.w,
                                        child: CustomButton(
                                          onTap: () {
                                            hitUpdateContractorsIsApproveApi(
                                                value: model.id);
                                          },
                                          color: pinkColor,
                                          title: "Approve",
                                          textSize: 5.sp,
                                        ),
                                      )
                              ],
                            )
                          ],
                        )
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
                          text: "Professional Information",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12.sp,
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
                        CustomText(
                          text: "Roles Worked:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        contractors.rolesWorked == '' ||
                                contractors.rolesWorked == null
                            ? CustomText(
                                text: "N/A",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(
                                rolesWorked: contractors.rolesWorked ?? ""),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text: "preferred pieces of gear:",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        CustomText(
                          text: contractors.preferredPiecesOfGear ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        CustomText(
                          text:
                              "certifications, accreditations and/or references.: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        contractors.certificatesAccreditations == '' ||
                                contractors.certificatesAccreditations == null
                            ? CustomText(
                                text: "N/A",
                                textColor: whiteColor,
                                textSize: 12,
                              )
                            : RolesChips(
                                rolesWorked:
                                    contractors.certificatesAccreditations ??
                                        ""),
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
                        CustomText(
                          text: "Highlights and Goals",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12.sp,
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
                        CustomText(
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
                        CustomText(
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
                  // Positions and experience
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "Positions and Experience",
                          textAlign: TextAlign.center,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12.sp,
                          maxlines: 1,
                        ),
                        InkWell(
                          onTap: () {
                            _showEditDialog(contractors, 3);
                          },
                          child: Image(
                            image: const AssetImage(
                                "assets/images/ic_edit_admin.png"),
                            height: 4.25.h,
                          ),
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
                      children: [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: contractors.roleExperience
                                  ?.where((e) => e.experience != 0)
                                  .length ??
                              0,
                          separatorBuilder: (context, index) => Divider(
                            color: pinkColor,
                            height: 2.h,
                          ),
                          itemBuilder: (context, index) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text:
                                      "Position: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].role}",
                                  textColor: pinkColor,
                                  textSize: 11,
                                ),
                                CustomText(
                                  text:
                                      "Experience: ${contractors.roleExperience?.where((e) => e.experience != 0).toList()[index].experience}",
                                  textColor: whiteColor,
                                  textSize: 12,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  InkWell(
                    onTap: () {
                      submittedContractorsController
                          .hitDeleteContractorsInfoApi(Id: contractors.id);
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          color: redColor,
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(15),
                      alignment: Alignment.center,
                      child: CustomText(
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

  hitUpdateContractorsIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateContractorIsActive}/${model.id}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedContractorsController.hitGetContractorsById(Id: model.id);
    });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) {
      Get.back();
      submittedContractorsController.hitGetContractorsById(Id: model.id);
    });
  }

  void _showEditDialog(Contractor userModel, int index) {
    //userModel = Get.find<Storage>().restoreUserData();

    nameController.text = (userModel.firstName ?? "");
    lastNameController.text = (userModel.lastName ?? "");
    emailController.text = userModel.email ?? "";
    numberController.text =
        CustomWidgets.formatMobileNumber(userModel.mobile ?? "");
    addressController.text = userModel.mailingAddress ?? "";
    cityController.text = userModel.city ?? "";
    stateController.text = userModel.state ?? "";
    postalCodeController.text = userModel.zipCode ?? "";
    companyNameController.text = userModel.companyName ?? "";
    einNumberController.text = (userModel.einNumber ?? '').toString();

    /*if (userModel.ownCompany ?? false) {
      onboardingController.radioOption.value = 0;
    }

    if (userModel.workIndividual ?? false) {
      onboardingController.radioOption.value = 1;
    }*/

    listRolesController.text = userModel.rolesWorked ?? "";
    whatPreferController.text = userModel.preferredPiecesOfGear ?? "";
    certificateController.text = userModel.certificatesAccreditations ?? "";
    tellUsCareerController.text = userModel.careerHighlights ?? "";
    professtionalGoalController.text = userModel.professionalGoals ?? "";
    if (index == 0) {
      showDialog(
        context: Get.context!,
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
                Center(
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
                      children: [
                        CustomTextField(
                          controller: nameController,
                          hintText: "Type here",
                          heading: "First Name",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: lastNameController,
                          hintText: "Type here",
                          heading: "Last Name",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: emailController,
                          hintText: "Type here",
                          heading: "Email",
                          isDisableText: true,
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
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: cityController,
                          hintText: "Type here",
                          heading: "City",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: stateController,
                          hintText: "Type here",
                          heading: "State",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: postalCodeController,
                          hintText: "Type here",
                          heading: "Zip",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        if (userModel.ownCompany == true)
                          CustomTextField(
                            controller: companyNameController,
                            hintText: "Type here",
                            heading: "Company",
                          ),
                        if (userModel.ownCompany == true)
                          SizedBox(
                            height: 0.5.h,
                          ),
                        if (userModel.ownCompany == true)
                          CustomTextField(
                            controller: einNumberController,
                            hintText: "Type here",
                            heading: "EIN Number",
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
                          .hitUpdateContractorsInfoApi(
                        id: userModel.id,
                        firstName: nameController.text,
                        lastName: lastNameController.text,
                        email: emailController.text,
                        mobile: numberController.text,
                        mailingAddress: addressController.text,
                        city: cityController.text,
                        state: stateController.text,
                        zipCode: postalCodeController.text,
                        companyName: companyNameController.text,
                        einNumber: einNumberController.text,
                      );
                      Get.back();
                      // refresh the page
                      submittedContractorsController.hitGetContractorsById(
                          Id: userModel.id);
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
    } else if (index == 1) {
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
                Center(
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
                        CustomTextField(
                          controller: listRolesController,
                          hintText: "Type here",
                          heading: "Roles Worked",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: whatPreferController,
                          hintText: "Type here",
                          heading: "Preferred pieces of gear",
                        ),
                        SizedBox(
                          height: 0.5.h,
                        ),
                        CustomTextField(
                          controller: certificateController,
                          hintText: "Type here",
                          heading:
                              "Certifications, accreditations and/or references",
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
                          .hitUpdateContractorsPersonalInfoApi(
                        id: userModel.id,
                        rolesWorked: listRolesController.text,
                        preferredPiecesOfGear: whatPreferController.text,
                        certificatesAccreditations: certificateController.text,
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
                Center(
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
                Center(
                  child: CustomText(
                    text: "Edit Positions and Experience",
                    textColor: whiteColor,
                    textSize: 15,
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        text: "Roles",
                        textColor: const Color(0xff00EEC5),
                        textSize: 12,
                      ),
                    ),
                    CustomText(
                      text: "Years of experience",
                      textColor: const Color(0xff00EEC5),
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
    if (numberController.text.length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return false;
    }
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

    return true;
  }
}

class RolesChips extends StatelessWidget {
  final String rolesWorked;

  RolesChips({required this.rolesWorked});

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
