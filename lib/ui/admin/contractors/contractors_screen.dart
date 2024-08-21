import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/admin_model/cordinators.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class ContractorsScreen extends StatefulWidget {
  const ContractorsScreen({super.key});

  @override
  State<ContractorsScreen> createState() => _ContractorsScreenState();
}

class _ContractorsScreenState extends State<ContractorsScreen> {
  final submittedContractorsController = Get.put(SubmitContractors());

  @override
  void initState() {
    submittedContractorsController.hitGetAllContractorsApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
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
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 1.h,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    CustomText(
                      text: "Contractors",
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: TextEditingController(),
                            onSumbit: (value) {
                              if ((value ?? "").isNotEmpty) {
                                submittedContractorsController
                                    .getAllContractorsListSearchEnable
                                    .value = true;
                                submittedContractorsController
                                    .hitGetAllContractorsApi(
                                        search: value ?? "");
                              } else {
                                submittedContractorsController
                                    .getAllContractorsListSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                submittedContractorsController
                                    .getAllContractorsListSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        InkWell(
                          onTap: () {
                            Get.toNamed(Routes.onboardingScreen,
                                arguments: {"isFromLogin": false, "page": 8});
                          },
                          child: Container(
                            height: 5.5.h,
                            width: 5.5.h,
                            margin: const EdgeInsets.only(bottom: 5),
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
                            child: const Center(
                              child: Icon(
                                Icons.add,
                                color: whiteColor,
                                size: 25,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    commonList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.approveContractor}/$value",
      {},
    ).then((value) {
      Get.back();
      submittedContractorsController.hitGetAllContractorsApi();
    });
  }

  void _showEditDialog(Contractor userModel) {
    TextEditingController nameController = TextEditingController();
    TextEditingController lastNameController = TextEditingController();
    TextEditingController emailController = TextEditingController();
    TextEditingController numberController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    TextEditingController cityController = TextEditingController();
    TextEditingController stateController = TextEditingController();
    TextEditingController postalCodeController = TextEditingController();
    TextEditingController companyNameController = TextEditingController();
    TextEditingController einNumberController = TextEditingController();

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
                    submittedContractorsController.hitGetAllContractorsApi();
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

  // Three options dialog
  showThreeOptionsDialog(dynamic offset, Contractor model) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            child: InkWell(
              onTap: () {
                // Edit
                Get.back();
                _showEditDialog(model);
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.edit,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Edit",
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          ),
          PopupMenuItem(
            child: InkWell(
              onTap: () async {
                Get.back();
                // Delete
                CustomWidgets.showLoader();
                await DioClient().patch(
                  "${ApiUrls.deleteCoordinator}/${model.id}",
                  {},
                ).then((value) {
                  Get.back();
                  submittedContractorsController.hitGetAllContractorsApi();
                });
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.delete,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Delete",
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          ),
          PopupMenuItem(
            child: InkWell(
              onTap: () {
                Get.back();
                // View
                Get.toNamed(Routes.adminContractorsDetailsScreen,
                    arguments: model);
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.remove_red_eye,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "View",
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          ),
        ]);
  }

  /// Admin Common List
  commonList() {
    return Expanded(child: Obx(() {
      List<Contractor> getAllAdminUserData =
          submittedContractorsController.getAllContractorsListSearchEnable.value
              ? submittedContractorsController.getAllContractorsSearchList
              : submittedContractorsController.getAllContractorsList;
      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          await submittedContractorsController.hitGetAllContractorsApi();
        },
        child: ListView.builder(
            shrinkWrap: true,
            itemCount: getAllAdminUserData.length,
            itemBuilder: (context, index) {
              Contractor model = getAllAdminUserData[index];
              return InkWell(
                onTap: () {
                  Get.toNamed(Routes.adminContractorsDetailsScreen,
                      arguments: model);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                          child: CustomText(
                        text:
                            "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}",
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 9,
                        // maxlines: 1,
                      )),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Mobile",
                            textAlign: TextAlign.center,
                            textColor: pinkColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                            maxlines: 1,
                          ),
                          CustomText(
                            text:
                                CustomWidgets.formatMobileNumber(model.mobile),
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                            maxlines: 1,
                          )
                        ],
                      )),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            CustomText(
                              text: "Gusto Approved",
                              textColor: pinkColor,
                              textSize: 9,
                            ),
                            // space
                            SizedBox(
                              height: 1.h,
                            ),
                            (model.approvedBy?.name != null)
                                ? Column(
                                    children: [
                                      CustomText(
                                        text: "by ${model.approvedBy?.name}",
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
                                        // refresh the page
                                        submittedContractorsController
                                            .hitGetAllContractorsApi();
                                      },
                                      color: pinkColor,
                                      title: "Approve",
                                      textSize: 5.sp,
                                    ),
                                  )
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      // three dots
                      GestureDetector(
                        onTapDown: (tapDownDetails) {
                          // get the position of the tap

                          // Open three options dialog - Edit, Delete, View
                          showThreeOptionsDialog(
                              tapDownDetails.globalPosition, model);
                        },
                        child: Container(
                          height: 3.h,
                          width: 3.h,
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
                          child: const Center(
                            child: Icon(
                              Icons.more_vert,
                              color: whiteColor,
                              size: 15,
                            ),
                          ),
                        ),
                      ),

                      // SizedBox(width: 2.w),
                      // Expanded(
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       // Status row
                      //       Row(
                      //         children: [
                      //           CustomText(
                      //             text: "Status:",
                      //             textAlign: TextAlign.end,
                      //             textColor: whiteColor,
                      //             fontWeight: FontWeight.w300,
                      //             textSize: 9,
                      //           ),
                      //           SizedBox(width: 1.w),
                      //           // Spacer between label and value
                      //           Expanded(
                      //             child: RichText(
                      //               text: TextSpan(
                      //                 style: const TextStyle(
                      //                   color: whiteColor,
                      //                   fontSize: 12,
                      //                   fontWeight: FontWeight.w300,
                      //                 ),
                      //                 children: [
                      //                   TextSpan(
                      //                     text: model.isActive ?? false
                      //                         ? "Active"
                      //                         : "Inactive",
                      //                     style: const TextStyle(
                      //                       fontWeight: FontWeight.bold,
                      //                     ),
                      //                   ),
                      //                 ],
                      //               ),
                      //             ),
                      //           ),
                      //         ],
                      //       ),

                      //       // Added row
                      //       Row(
                      //         children: [
                      //           CustomText(
                      //             text: "Added: ",
                      //             textAlign: TextAlign.end,
                      //             textColor: whiteColor,
                      //             fontWeight: FontWeight.w300,
                      //             textSize: 9,
                      //           ),
                      //           SizedBox(width: 1.w),
                      //           // Spacer between label and value
                      //           Expanded(
                      //             child: RichText(
                      //               text: TextSpan(
                      //                 style: const TextStyle(
                      //                   color: whiteColor,
                      //                   fontSize: 9,
                      //                   fontWeight: FontWeight.w300,
                      //                 ),
                      //                 children: [
                      //                   TextSpan(
                      //                     text: CustomWidgets
                      //                         .formattedStringDateTimeWithFormatIOS(
                      //                       model.createdAt ?? "",
                      //                       "MM/dd/yyyy",
                      //                     ),
                      //                     style: const TextStyle(
                      //                       fontSize: 12,
                      //                       fontWeight: FontWeight.bold,
                      //                     ),
                      //                   ),
                      //                 ],
                      //               ),
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     ],
                      //   ),
                      // )
                    ],
                  ),
                ),
              );
            }),
      );
    }));
  }
}
