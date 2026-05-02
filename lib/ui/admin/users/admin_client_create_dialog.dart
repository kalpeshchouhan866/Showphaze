import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/client_company_model.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/client_billing_address_widget.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/billing_contact_profile_chip.dart';
import 'package:showphaze/widgets/client_personal_details_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_searchable_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class AdminClientCreateDialog extends StatefulWidget {
  final UserData? userData;
  const AdminClientCreateDialog({super.key, this.userData});

  @override
  State<AdminClientCreateDialog> createState() =>
      _AdminClientCreateDialogState();
}

class _AdminClientCreateDialogState extends State<AdminClientCreateDialog> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final companyAddressController = TextEditingController();
  final coiAddressController = TextEditingController();

  String selectedProfileType = "Representative Profile";
  bool selectExistingCompany = false;
  bool useSameAddressForCOI = true;
  bool sendEmailToClient = true;
  final AdminClientAddController adminClientAddController =
      Get.put(AdminClientAddController());

  // Billing profile state management
  List<Map<String, String>> estimateProfiles = [];
  List<Map<String, String>> depositInvoiceProfiles = [];
  List<Map<String, String>> invoiceProfiles = [];

  // Form visibility flags
  bool showEstimateForm = false;
  bool showDepositInvoiceForm = false;
  bool showInvoiceForm = false;
  bool showAddToAllForm = false;

  // Text controllers for billing profile forms
  final billingFullNameController = TextEditingController();
  final billingEmailController = TextEditingController();
  final billingPhoneController = TextEditingController();
  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      adminClientAddController.getCompanies();
    });
    if (widget.userData != null) {
      // log("User Data: ${widget.userData!.toJson()}");
      firstNameController.text = widget.userData!.firstName ?? "";
      lastNameController.text = widget.userData!.lastName ?? "";
      emailController.text = widget.userData!.email ?? "";
      phoneController.text =
          CustomWidgets.formatMobileNumber(widget.userData!.mobile ?? "");
      companyController.text =
          widget.userData!.businessProfileId?.companyName ?? "";
      companyAddressController.text =
          widget.userData!.businessProfileId?.clientDetails?.companyAddress ??
              "";
      coiAddressController.text =
          widget.userData!.businessProfileId?.clientDetails?.cOIAddress ?? "";
      billingFullNameController.text = widget.userData!.firstName ?? "";
      billingEmailController.text = widget.userData!.email ?? "";
      billingPhoneController.text = widget.userData!.mobile ?? "";
      selectedProfileType = (widget.userData!.isBusinessProfile ?? false)
          ? "Primary Contact"
          : "Representative Profile";

      // Prefill billing profiles from existing data
      final emails = widget.userData!.businessProfileId?.clientDetails?.emails;

      if (emails != null) {
        // Prefill estimate profiles
        if (emails.estimateEmails != null) {
          estimateProfiles = emails.estimateEmails!.map((contact) {
            return {
              'name': contact.name ?? '',
              'email': contact.estimateEmail ?? '',
              'phone': contact.estimateMobile ?? '',
            };
          }).toList();
        }

        // Prefill deposit invoice profiles
        if (emails.depositInvoiceEmails != null) {
          depositInvoiceProfiles = emails.depositInvoiceEmails!.map((contact) {
            return {
              'name': contact.name ?? '',
              'email': contact.depositInvoiceEmail ?? '',
              'phone': contact.depositInvoiceMobile ?? '',
            };
          }).toList();
        }

        // Prefill invoice profiles
        if (emails.invoiceEmails != null) {
          invoiceProfiles = emails.invoiceEmails!.map((contact) {
            return {
              'name': contact.name ?? '',
              'email': contact.invoiceEmail ?? '',
              'phone': contact.invoiceMobile ?? '',
            };
          }).toList();
        }
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Container(
        width: double.infinity,
        // height: 75.h,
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
              Center(
                child: CustomText(
                  text: widget.userData != null ? "Edit Client" : "Add Client",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(
                height: 2.h,
              ),

              // Personal Details Section
              ClientPersonalDetailsWidget(
                firstNameController: firstNameController,
                lastNameController: lastNameController,
                emailController: emailController,
                phoneController: phoneController,
                selectedProfileType: selectedProfileType,
                onProfileTypeChanged: (String newProfileType) {
                  setState(() {
                    selectedProfileType = newProfileType;
                    // Reset company selection when profile type changes
                    adminClientAddController.selectedCompany.value =
                        BusinessProfile();
                    // companyController.clear();
                    // companyAddressController.clear();
                    // selectExistingCompany = false;
                  });
                },
              ),
              SizedBox(
                height: 2.h,
              ),

              // Company Details Section
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: "Company Details:",
                      textColor: pinkColor,
                      textSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    selectedProfileType == "Representative Profile"
                        ? CustomSearchableDropdown<BusinessProfile>(
                            heading: "",
                            hintText: "Select Company",
                            searchHintText: "Search company...",
                            items: adminClientAddController.companiesList,
                            selectedItem: adminClientAddController
                                        .selectedCompany.value.sId !=
                                    null
                                ? adminClientAddController.selectedCompany.value
                                : null,
                            itemLabel: (company) => company.companyName ?? '',
                            onChanged: (BusinessProfile? value) {
                              setState(() {
                                adminClientAddController.selectedCompany.value =
                                    value ?? BusinessProfile();
                                companyController.text =
                                    value?.companyName ?? '';
                                companyAddressController.text =
                                    value?.clientDetails?.companyAddress ?? '';

                                // Populate COI Address if available
                                if (value?.clientDetails?.cOIAddress != null &&
                                    value!.clientDetails!.cOIAddress!
                                        .isNotEmpty) {
                                  coiAddressController.text =
                                      value.clientDetails!.cOIAddress!;
                                  useSameAddressForCOI = false;
                                }

                                // Populate billing profiles from emails
                                final emails = value?.clientDetails?.emails;

                                // Clear existing profiles
                                estimateProfiles.clear();
                                depositInvoiceProfiles.clear();
                                invoiceProfiles.clear();

                                // Populate estimate profiles
                                if (emails?.estimateEmails != null) {
                                  estimateProfiles =
                                      emails!.estimateEmails!.map((contact) {
                                    return {
                                      'name': contact.name ?? '',
                                      'email': contact.estimateEmail ?? '',
                                      'phone': contact.estimateMobile ?? '',
                                    };
                                  }).toList();
                                }

                                // Populate deposit invoice profiles
                                if (emails?.depositInvoiceEmails != null) {
                                  depositInvoiceProfiles = emails!
                                      .depositInvoiceEmails!
                                      .map((contact) {
                                    return {
                                      'name': contact.name ?? '',
                                      'email':
                                          contact.depositInvoiceEmail ?? '',
                                      'phone':
                                          contact.depositInvoiceMobile ?? '',
                                    };
                                  }).toList();
                                }

                                // Populate invoice profiles
                                if (emails?.invoiceEmails != null) {
                                  invoiceProfiles =
                                      emails!.invoiceEmails!.map((contact) {
                                    return {
                                      'name': contact.name ?? '',
                                      'email': contact.invoiceEmail ?? '',
                                      'phone': contact.invoiceMobile ?? '',
                                    };
                                  }).toList();
                                }
                              });
                            },
                          )
                        :

                        // Select Existing Company Checkbox
                        Row(
                            children: [
                              Checkbox(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                value: selectExistingCompany,
                                activeColor: pinkColor,
                                side: const BorderSide(color: whiteColor),
                                onChanged: (bool? value) {
                                  setState(() {
                                    selectExistingCompany = value ?? false;
                                  });
                                },
                              ),
                              const Expanded(
                                child: CustomText(
                                  text: "Select Existing Company",
                                  textColor: whiteColor,
                                  textSize: 12,
                                ),
                              ),
                            ],
                          ),
                    if (selectExistingCompany &&
                        selectedProfileType != "Representative Profile")
                      SizedBox(
                        height: 1.h,
                      ),
                    if (selectExistingCompany &&
                        selectedProfileType != "Representative Profile")
                      CustomSearchableDropdown<BusinessProfile>(
                        heading: "",
                        hintText: "Select Company",
                        searchHintText: "Search company...",
                        items: adminClientAddController.companiesList,
                        selectedItem: adminClientAddController
                                    .selectedCompany.value.sId !=
                                null
                            ? adminClientAddController.selectedCompany.value
                            : null,
                        itemLabel: (company) => company.companyName ?? '',
                        onChanged: (BusinessProfile? value) {
                          setState(() {
                            adminClientAddController.selectedCompany.value =
                                value ?? BusinessProfile();
                            companyController.text = value?.companyName ?? '';
                            companyAddressController.text =
                                value?.clientDetails?.companyAddress ?? '';

                            // Populate COI Address if available
                            if (value?.clientDetails?.cOIAddress != null &&
                                value!.clientDetails!.cOIAddress!.isNotEmpty) {
                              coiAddressController.text =
                                  value.clientDetails!.cOIAddress!;
                              useSameAddressForCOI = false;
                            }

                            // Populate billing profiles from emails
                            final emails = value?.clientDetails?.emails;

                            // Clear existing profiles
                            estimateProfiles.clear();
                            depositInvoiceProfiles.clear();
                            invoiceProfiles.clear();

                            // Populate estimate profiles
                            if (emails?.estimateEmails != null) {
                              estimateProfiles =
                                  emails!.estimateEmails!.map((contact) {
                                return {
                                  'name': contact.name ?? '',
                                  'email': contact.estimateEmail ?? '',
                                  'phone': contact.estimateMobile ?? '',
                                };
                              }).toList();
                            }

                            // Populate deposit invoice profiles
                            if (emails?.depositInvoiceEmails != null) {
                              depositInvoiceProfiles =
                                  emails!.depositInvoiceEmails!.map((contact) {
                                return {
                                  'name': contact.name ?? '',
                                  'email': contact.depositInvoiceEmail ?? '',
                                  'phone': contact.depositInvoiceMobile ?? '',
                                };
                              }).toList();
                            }

                            // Populate invoice profiles
                            if (emails?.invoiceEmails != null) {
                              invoiceProfiles =
                                  emails!.invoiceEmails!.map((contact) {
                                return {
                                  'name': contact.name ?? '',
                                  'email': contact.invoiceEmail ?? '',
                                  'phone': contact.invoiceMobile ?? '',
                                };
                              }).toList();
                            }
                          });
                        },
                      ),
                    SizedBox(
                      height: 0.5.h,
                    ),

                    // Company Name
                    CustomTextField(
                      controller: companyController,
                      hintText: "Company Name",
                      heading: "Company Name",
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),

                    // Company Address
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Company Address",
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
                            constraints:
                                const BoxConstraints(maxHeight: 48), // Example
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
                            companyAddressController.text =
                                prediction.description ?? '';
                          },
                          itemClick: (Prediction prediction) async {
                            // final fullAddress = prediction.description ?? "";
                            // final parts = fullAddress.split(',');

                            // // Set Address Line 1 to the first part of the address.
                            // venueAddress1Controller.text =
                            //     parts.isNotEmpty ? parts[0].trim() : "";

                            companyAddressController.selection =
                                TextSelection.fromPosition(
                              TextPosition(
                                  offset: companyAddressController.text.length),
                            );
                          },
                        ),
                      ],
                    ),
                    // CustomTextField(
                    //   controller: companyAddressController,
                    //   hintText: "Type company address",
                    //   heading: "Company Address",
                    // ),
                    SizedBox(
                      height: 0.5.h,
                    ),

                    // Use same address for COI checkbox
                    Row(
                      children: [
                        Checkbox(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          value: useSameAddressForCOI,
                          activeColor: pinkColor,
                          side: const BorderSide(color: whiteColor),
                          onChanged: (bool? value) {
                            setState(() {
                              useSameAddressForCOI = value ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: CustomText(
                            text: "Use same address for COI as company Address",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    if (!useSameAddressForCOI)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "COI Address",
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
                            textEditingController: coiAddressController,
                            googleAPIKey: ApiUrls.googleBaseUrl,
                            inputDecoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Type COI address",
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
                              coiAddressController.text =
                                  prediction.description ?? '';
                            },
                            itemClick: (Prediction prediction) async {
                              // final fullAddress = prediction.description ?? "";
                              // final parts = fullAddress.split(',');

                              // // Set Address Line 1 to the first part of the address.
                              // venueAddress1Controller.text =
                              //     parts.isNotEmpty ? parts[0].trim() : "";

                              coiAddressController.selection =
                                  TextSelection.fromPosition(
                                TextPosition(
                                    offset: coiAddressController.text.length),
                              );
                            },
                          ),
                        ],
                      ),
                    // CustomTextField(
                    //   controller: coiAddressController,
                    //   hintText: "Type COI address",
                    //   heading: "COI Address",
                    // ),
                  ],
                ),
              ),

              SizedBox(
                height: 2.h,
              ),
              ClientBillingAddressWidget(
                  estimateProfiles: estimateProfiles,
                  depositInvoiceProfiles: depositInvoiceProfiles,
                  invoiceProfiles: invoiceProfiles,
                  coiAddressController: coiAddressController,
                  billingFullNameController: billingFullNameController,
                  billingEmailController: billingEmailController,
                  billingPhoneController: billingPhoneController),
              // Container(
              //   decoration: BoxDecoration(
              //     border: Border.all(color: pinkColor),
              //     borderRadius: BorderRadius.circular(6),
              //   ),
              //   padding: const EdgeInsets.all(8),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Row(
              //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //         children: [
              //           const CustomText(
              //             text: "Billing Informations:",
              //             textColor: pinkColor,
              //             textSize: 13,
              //             fontWeight: FontWeight.w400,
              //           ),
              //           customAddButton(
              //             text: "Add to all",
              //             onTap: () {
              //               setState(() {
              //                 showAddToAllForm = !showAddToAllForm;
              //                 if (showAddToAllForm) {
              //                   // Clear form when opening
              //                   billingFullNameController.clear();
              //                   billingEmailController.clear();
              //                   billingPhoneController.clear();
              //                 }
              //               });
              //             },
              //           ),
              //         ],
              //       ),

              //       // Add to all form
              //       if (showAddToAllForm) ...[
              //         SizedBox(height: 1.h),
              //         Column(
              //           children: [
              //             CustomTextField(
              //               controller: billingFullNameController,
              //               hintText: "Full Name",
              //               heading: "Full Name",
              //             ),
              //             SizedBox(height: 1.h),
              //             CustomTextField(
              //               controller: billingEmailController,
              //               hintText: "Email",
              //               heading: "Email",
              //               textInputType: TextInputType.emailAddress,
              //             ),
              //             SizedBox(height: 1.h),
              //             CustomTextField(
              //               controller: billingPhoneController,
              //               hintText: "Phone number",
              //               heading: "Phone number",
              //               textInputType: TextInputType.phone,
              //               inputFormatters: [
              //                 FilteringTextInputFormatter.digitsOnly,
              //                 PhoneNumberFormatter(),
              //               ],
              //               maxLength: 12,
              //             ),
              //             SizedBox(height: 1.h),
              //             // Confirm button
              //             Row(
              //               mainAxisAlignment: MainAxisAlignment.end,
              //               children: [
              //                 InkWell(
              //                   onTap: () {
              //                     if (billingFullNameController.text
              //                         .trim()
              //                         .isEmpty) {
              //                       CustomWidgets.errorSnackBar(
              //                           content: "Please enter full name");
              //                       return;
              //                     }
              //                     if (billingEmailController.text
              //                         .trim()
              //                         .isEmpty) {
              //                       CustomWidgets.errorSnackBar(
              //                           content: "Please enter email");
              //                       return;
              //                     }
              //                     if (!CustomWidgets.validateEmail(
              //                         billingEmailController.text.trim())) {
              //                       CustomWidgets.errorSnackBar(
              //                           content: "Please enter valid email");
              //                       return;
              //                     }
              //                     if (billingPhoneController.text
              //                         .trim()
              //                         .isEmpty) {
              //                       CustomWidgets.errorSnackBar(
              //                           content: "Please enter phone number");
              //                       return;
              //                     }

              //                     // Add to all sections
              //                     Map<String, String> profile = {
              //                       'name':
              //                           billingFullNameController.text.trim(),
              //                       'email': billingEmailController.text.trim(),
              //                       'phone': billingPhoneController.text.trim(),
              //                     };

              //                     setState(() {
              //                       estimateProfiles.add(profile);
              //                       depositInvoiceProfiles.add(profile);
              //                       invoiceProfiles.add(profile);
              //                       showAddToAllForm = false;
              //                       billingFullNameController.clear();
              //                       billingEmailController.clear();
              //                       billingPhoneController.clear();
              //                     });
              //                   },
              //                   child: Icon(
              //                     Icons.check,
              //                     color: whiteColor,
              //                     size: 22,
              //                   ),
              //                 ),
              //                 SizedBox(width: 1.w),
              //                 // Cancel button
              //                 InkWell(
              //                   onTap: () {
              //                     setState(() {
              //                       showAddToAllForm = false;
              //                       billingFullNameController.clear();
              //                       billingEmailController.clear();
              //                       billingPhoneController.clear();
              //                     });
              //                   },
              //                   child: Icon(
              //                     Icons.close,
              //                     color: whiteColor,
              //                     size: 22,
              //                   ),
              //                 ),
              //               ],
              //             ),
              //           ],
              //         ),
              //       ],

              //       SizedBox(
              //         height: 2.h,
              //       ),
              //       billingTextFields(
              //           "Estimate Profile",
              //           estimateProfiles,
              //           () {
              //             setState(() {
              //               showEstimateForm = !showEstimateForm;
              //               if (showEstimateForm) {
              //                 billingFullNameController.clear();
              //                 billingEmailController.clear();
              //                 billingPhoneController.clear();
              //               }
              //             });
              //           },
              //           showEstimateForm,
              //           (index) {
              //             setState(() {
              //               estimateProfiles.removeAt(index);
              //             });
              //           }),
              //       SizedBox(
              //         height: 1.h,
              //       ),
              //       billingTextFields(
              //           "Deposit Invoice Profile",
              //           depositInvoiceProfiles,
              //           () {
              //             setState(() {
              //               showDepositInvoiceForm = !showDepositInvoiceForm;
              //               if (showDepositInvoiceForm) {
              //                 billingFullNameController.clear();
              //                 billingEmailController.clear();
              //                 billingPhoneController.clear();
              //               }
              //             });
              //           },
              //           showDepositInvoiceForm,
              //           (index) {
              //             setState(() {
              //               depositInvoiceProfiles.removeAt(index);
              //             });
              //           }),
              //       SizedBox(
              //         height: 1.h,
              //       ),
              //       billingTextFields(
              //           "Invoice Profile",
              //           invoiceProfiles,
              //           () {
              //             setState(() {
              //               showInvoiceForm = !showInvoiceForm;
              //               if (showInvoiceForm) {
              //                 billingFullNameController.clear();
              //                 billingEmailController.clear();
              //                 billingPhoneController.clear();
              //               }
              //             });
              //           },
              //           showInvoiceForm,
              //           (index) {
              //             setState(() {
              //               invoiceProfiles.removeAt(index);
              //             });
              //           }),
              //     ],
              //   ),
              // ),

              SizedBox(
                height: 2.h,
              ),

              if (widget.userData == null)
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
              // Submit and Cancel buttons
              SizedBox(
                height: 5.h,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        onTap: () {
                          hitAddClientsInfoApi();
                        },
                        color: pinkColor,
                        title: 'Submit',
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
  }

  Widget billingTextFields(
    String title,
    List<Map<String, String>> profiles,
    VoidCallback onAddTap,
    bool showForm,
    Function(int) onRemove,
  ) {
    // Determine which profile list this is for
    bool isEstimate = title == "Estimate Profile";
    bool isDepositInvoice = title == "Deposit Invoice Profile";
    bool isInvoice = title == "Invoice Profile";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "$title:",
              textSize: 11,
              textColor: whiteColor,
            ),
            customAddButton(text: "Add", onTap: onAddTap)
          ],
        ),
        SizedBox(
          height: 1.h,
        ),

        // Show form if active
        if (showForm) ...[
          Column(
            children: [
              CustomTextField(
                controller: billingFullNameController,
                hintText: "Full Name",
                heading: "Full Name",
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: billingEmailController,
                hintText: "Email",
                heading: "Email",
                textInputType: TextInputType.emailAddress,
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: billingPhoneController,
                hintText: "Phone number",
                heading: "Phone number",
                textInputType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  PhoneNumberFormatter(),
                ],
                maxLength: 12,
              ),
              SizedBox(height: 1.h),
              // Confirm button
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      if (billingFullNameController.text.trim().isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter full name");
                        return;
                      }
                      if (billingEmailController.text.trim().isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter email");
                        return;
                      }
                      if (!CustomWidgets.validateEmail(
                          billingEmailController.text.trim())) {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter valid email");
                        return;
                      }
                      if (billingPhoneController.text.trim().isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter phone number");
                        return;
                      }

                      // Add to specific section
                      Map<String, String> profile = {
                        'name': billingFullNameController.text.trim(),
                        'email': CustomWidgets.sanitizeEmail(
                            billingEmailController.text),
                        'phone': billingPhoneController.text.trim(),
                      };

                      setState(() {
                        if (isEstimate) {
                          estimateProfiles.add(profile);
                          showEstimateForm = false;
                        } else if (isDepositInvoice) {
                          depositInvoiceProfiles.add(profile);
                          showDepositInvoiceForm = false;
                        } else if (isInvoice) {
                          invoiceProfiles.add(profile);
                          showInvoiceForm = false;
                        }
                        billingFullNameController.clear();
                        billingEmailController.clear();
                        billingPhoneController.clear();
                      });
                    },
                    child: Icon(
                      Icons.check,
                      color: whiteColor,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  // Cancel button
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (isEstimate) {
                          showEstimateForm = false;
                        } else if (isDepositInvoice) {
                          showDepositInvoiceForm = false;
                        } else if (isInvoice) {
                          showInvoiceForm = false;
                        }
                        billingFullNameController.clear();
                        billingEmailController.clear();
                        billingPhoneController.clear();
                      });
                    },
                    child: Icon(
                      Icons.close,
                      color: whiteColor,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 1.h),
        ],

        // Display profiles or "No profile added" message
        if (profiles.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: dimGray),
            ),
            child: CustomText(
              text: "No $title Added",
              textColor: whiteColor,
              textSize: 11,
            ),
          )
        else
          BillingContactProfileChip(
            profiles: profiles,
            onRemove: (index) => onRemove(index),
          )
      ],
    );
  }

  Widget customAddButton({required String text, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: pinkColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add,
              color: whiteColor,
              size: 18,
            ),
            CustomText(
              text: text,
              textColor: whiteColor,
              textSize: 12,
            ),
          ],
        ),
      ),
    );
  }

  hitAddClientsInfoApi() async {
    if (firstNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter first name");
      return;
    }
    if (lastNameController.text.trim().isEmpty &&
        companyController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter last name");
      return;
    }
    if (companyController.text.trim().isEmpty &&
        (firstNameController.text.trim().isEmpty ||
            lastNameController.text.trim().isEmpty)) {
      CustomWidgets.errorSnackBar(content: "Please enter company name");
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
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }
    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    // Build emails object for billing information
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

    // Determine COI address
    String coiAddress = coiAddressController.text.trim();

    var map = {
      "firstName": firstNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "mobile": phoneController.text.replaceAll("-", "").trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "isBusinessProfile": selectedProfileType == "Primary Contact",
      "companyName": companyController.text.trim(),
      "isSameAddress": useSameAddressForCOI,
      "COIAddress": coiAddress,
      "companyAddress": companyAddressController.text.trim(),
      "forceAdd": false,
      "createdBy": userModel.id,
      "sentEmailToClientOnSignup": sendEmailToClient,
    };

    // Add sentEmailToClientOnSignup only when adding a new client (not editing)

    // map["sentEmailToClientOnSignup"] = sendEmailToClient;

    // Add existingBusinessProfileId if selecting existing company
    if (selectExistingCompany &&
        adminClientAddController.selectedCompany.value.sId != null) {
      map["existingBusinessProfileId"] =
          adminClientAddController.selectedCompany.value.sId;
    }

    // Add emails and clientDetails only for Primary Contact
    // if (selectedProfileType == "Primary Contact") {
    map["emails"] = buildEmailsObject();
    map["clientDetails"] = {
      "emails": buildEmailsObject(),
      "companyAddress": companyAddressController.text.trim(),
      "COIAddress": coiAddress,
    };
    // }

    // For Representative Profile, add the selected company ID
    if (selectedProfileType == "Representative Profile" &&
        adminClientAddController.selectedCompany.value.sId != null) {
      map["existingBusinessProfileId"] =
          adminClientAddController.selectedCompany.value.sId;
    }

    CustomWidgets.showLoader();
    final dioClient = DioClient();
    final apiCall = widget.userData != null
        ? dioClient.put(
            "${ApiUrls.updateClientV4}/${widget.userData?.sId}", map)
        : dioClient.post(ApiUrls.addClientV4, map);

    await apiCall.then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          firstNameController.clear();
          lastNameController.clear();
          emailController.clear();
          phoneController.clear();
          companyController.clear();
          companyAddressController.clear();
          coiAddressController.clear();
          setState(() {
            estimateProfiles.clear();
            invoiceProfiles.clear();
            depositInvoiceProfiles.clear();
            selectExistingCompany = false;
            useSameAddressForCOI = true;
            selectedProfileType = "Primary Contact";
            adminClientAddController.selectedCompany.value = BusinessProfile();
          });
          Get.back();
          if (widget.userData != null) {
            Get.put(SubmitUserAdmin())
                .hitGetClientsUser(Id: widget.userData?.sId.toString());
          }
          Get.put(SubmitUserAdmin()).hitGetAllClientApi();
          CustomWidgets.successSnackBar(
              content: response.message ?? "Client added successfully");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}

void showAddClientsDialog({UserData? userData}) {
  showDialog(
    context: Get.context!,
    builder: (_) => AlertDialog(
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      content: AdminClientCreateDialog(
        userData: userData,
      ),
    ),
  );
}
