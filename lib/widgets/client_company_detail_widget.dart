import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/client_company_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/new_request/controllers/new_request_controller.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_searchable_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ClientCompanyDetailWidget extends StatefulWidget {
  final TextEditingController companyController;
  final TextEditingController companyAddressController;
  final TextEditingController coiAddressController;
  String selectedProfileType;
  bool selectExistingCompany;
  bool useSameAddressForCOI;
  bool? isCompareBilling;
  bool? isClientDetailsDifferent;
  final UserData? selectedClient;

  ClientCompanyDetailWidget({
    super.key,
    required this.companyController,
    required this.companyAddressController,
    required this.selectedProfileType,
    required this.selectExistingCompany,
    required this.useSameAddressForCOI,
    required this.coiAddressController,
    this.isCompareBilling = false,
    this.isClientDetailsDifferent = false,
    this.selectedClient,
  });

  @override
  State<ClientCompanyDetailWidget> createState() =>
      _ClientCompanyDetailWidgetState();
}

class _ClientCompanyDetailWidgetState extends State<ClientCompanyDetailWidget> {
  final AdminClientAddController adminClientAddController =
      Get.put(AdminClientAddController());

  @override
  void initState() {
    super.initState();
    adminClientAddController.getCompanies();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
          SizedBox(height: 1.h),
          widget.selectedProfileType == "Representative Profile"
              ? CustomSearchableDropdown<BusinessProfile>(
                  heading: "",
                  hintText: "Select Company",
                  searchHintText: "Search company...",
                  items: adminClientAddController.companiesList,
                  selectedItem:
                      adminClientAddController.selectedCompany.value.sId != null
                          ? adminClientAddController.selectedCompany.value
                          : null,
                  itemLabel: (company) => company.companyName ?? '',
                  onChanged: (BusinessProfile? value) {
                    setState(() {
                      adminClientAddController.selectedCompany.value =
                          value ?? BusinessProfile();
                      widget.companyController.text = value?.companyName ?? '';
                      widget.companyAddressController.text =
                          value?.clientDetails?.companyAddress ?? '';
                      if (widget.selectedClient != null) {
                        // Populate billing profiles from emails
                        final emails = value?.clientDetails?.emails;

                        // Clear existing profiles
                        adminClientAddController.estimateProfiles.clear();
                        adminClientAddController.depositInvoiceProfiles.clear();
                        adminClientAddController.invoiceProfiles.clear();

                        // Populate estimate profiles
                        if (emails?.estimateEmails != null) {
                          adminClientAddController.estimateProfiles.value =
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
                          adminClientAddController
                                  .depositInvoiceProfiles.value =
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
                          adminClientAddController.invoiceProfiles.value =
                              emails!.invoiceEmails!.map((contact) {
                            return {
                              'name': contact.name ?? '',
                              'email': contact.invoiceEmail ?? '',
                              'phone': contact.invoiceMobile ?? '',
                            };
                          }).toList();
                        }
                      } else {
                        final emails = value?.clientDetails?.emails;

                        // Clear existing profiles
                        adminClientAddController.newClientEstimateProfiles
                            .clear();
                        adminClientAddController.newClientDepositInvoiceProfiles
                            .clear();
                        adminClientAddController.newClientInvoiceProfiles
                            .clear();

                        // Populate estimate profiles
                        if (emails?.estimateEmails != null) {
                          adminClientAddController.newClientEstimateProfiles
                              .value = emails!.estimateEmails!.map((contact) {
                            return {
                              'name': contact.name ?? '',
                              'email': contact.estimateEmail ?? '',
                              'phone': contact.estimateMobile ?? '',
                            };
                          }).toList();
                        }

                        // Populate deposit invoice profiles
                        if (emails?.depositInvoiceEmails != null) {
                          adminClientAddController
                                  .newClientDepositInvoiceProfiles.value =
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
                          adminClientAddController.newClientInvoiceProfiles
                              .value = emails!.invoiceEmails!.map((contact) {
                            return {
                              'name': contact.name ?? '',
                              'email': contact.invoiceEmail ?? '',
                              'phone': contact.invoiceMobile ?? '',
                            };
                          }).toList();
                        }
                      }
                    });
                  },
                )
              :

              // Select Existing Company Checkbox
              Row(
                  children: [
                    Checkbox(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      value: widget.selectExistingCompany,
                      activeColor: pinkColor,
                      side: const BorderSide(color: whiteColor),
                      onChanged: (bool? value) {
                        setState(() {
                          widget.selectExistingCompany = value ?? false;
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
          if (widget.selectExistingCompany &&
              widget.selectedProfileType != "Representative Profile")
            SizedBox(
              height: 1.h,
            ),
          if (widget.selectExistingCompany &&
              widget.selectedProfileType != "Representative Profile")
            CustomSearchableDropdown<BusinessProfile>(
              heading: "",
              hintText: "Select Company",
              searchHintText: "Search company...",
              items: adminClientAddController.companiesList,
              selectedItem:
                  adminClientAddController.selectedCompany.value.sId != null
                      ? adminClientAddController.selectedCompany.value
                      : null,
              itemLabel: (company) => company.companyName ?? '',
              onChanged: (BusinessProfile? value) {
                setState(() {
                  adminClientAddController.selectedCompany.value =
                      value ?? BusinessProfile();
                  widget.companyController.text = value?.companyName ?? '';
                  widget.companyAddressController.text =
                      value?.clientDetails?.companyAddress ?? '';
                  if (widget.selectedClient != null) {
                    // Populate billing profiles from emails
                    final emails = value?.clientDetails?.emails;

                    // Clear existing profiles
                    adminClientAddController.estimateProfiles.clear();
                    adminClientAddController.depositInvoiceProfiles.clear();
                    adminClientAddController.invoiceProfiles.clear();

                    // Populate estimate profiles
                    if (emails?.estimateEmails != null) {
                      adminClientAddController.estimateProfiles.value =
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
                      adminClientAddController.depositInvoiceProfiles.value =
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
                      adminClientAddController.invoiceProfiles.value =
                          emails!.invoiceEmails!.map((contact) {
                        return {
                          'name': contact.name ?? '',
                          'email': contact.invoiceEmail ?? '',
                          'phone': contact.invoiceMobile ?? '',
                        };
                      }).toList();
                    }
                  } else {
                    final emails = value?.clientDetails?.emails;

                    // Clear existing profiles
                    adminClientAddController.newClientEstimateProfiles.clear();
                    adminClientAddController.newClientDepositInvoiceProfiles
                        .clear();
                    adminClientAddController.newClientInvoiceProfiles.clear();

                    // Populate estimate profiles
                    if (emails?.estimateEmails != null) {
                      adminClientAddController.newClientEstimateProfiles.value =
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
                      adminClientAddController.newClientDepositInvoiceProfiles
                          .value = emails!.depositInvoiceEmails!.map((contact) {
                        return {
                          'name': contact.name ?? '',
                          'email': contact.depositInvoiceEmail ?? '',
                          'phone': contact.depositInvoiceMobile ?? '',
                        };
                      }).toList();
                    }

                    // Populate invoice profiles
                    if (emails?.invoiceEmails != null) {
                      adminClientAddController.newClientInvoiceProfiles.value =
                          emails!.invoiceEmails!.map((contact) {
                        return {
                          'name': contact.name ?? '',
                          'email': contact.invoiceEmail ?? '',
                          'phone': contact.invoiceMobile ?? '',
                        };
                      }).toList();
                    }
                  }
                });
              },
            ),
          SizedBox(
            height: 0.5.h,
          ),

          // Company Name
          CustomTextField(
            controller: widget.companyController,
            hintText: "Company Name",
            heading: "Company Name",
            suffixHeadingWidget: InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    contentPadding: EdgeInsets.zero,
                    insetPadding: EdgeInsets.zero,
                    backgroundColor: Colors.black,
                    content: widget.selectedClient == null
                        ? ExistingNewClientSelectDialog(
                            isCompareBilling: widget.isCompareBilling ?? false,
                            companyController: widget.companyController,
                            companyAddressController:
                                widget.companyAddressController,
                            coiAddressController: widget.coiAddressController,
                            useSameAddressForCOI: widget.useSameAddressForCOI,
                            onUseSameAddressChanged: (value) {
                              setState(() {
                                widget.useSameAddressForCOI = value;
                              });
                            },
                            selectedClient: widget.selectedClient,
                          )
                        : ExistingClientSelectDialog(
                            // Pass controllers and callbacks
                            isCompareBilling: widget.isCompareBilling ?? false,
                            companyController: widget.companyController,
                            companyAddressController:
                                widget.companyAddressController,
                            coiAddressController: widget.coiAddressController,
                            useSameAddressForCOI: widget.useSameAddressForCOI,
                            onUseSameAddressChanged: (value) {
                              setState(() {
                                widget.useSameAddressForCOI = value;
                              });
                            },
                            selectedClient: widget.selectedClient,
                          ),
                  ),
                );
              },
              child: CustomText(
                text: "Compare Billing Information",
                textSize: 11,
                textColor: pinkColor,
                underline: true,
              ),
            ),
          ),
          SizedBox(height: 0.5.h),

          // Company Address (Google Autocomplete remains unchanged)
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
                textEditingController: widget.companyAddressController,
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
                  color: Colors.white,
                  fontSize: isTab() ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w400,
                ),
                debounceTime: 800,
                isLatLngRequired: true,
                getPlaceDetailWithLatLng: (Prediction prediction) async {
                  widget.companyAddressController.text =
                      prediction.description ?? '';
                },
                itemClick: (Prediction prediction) async {
                  widget.companyAddressController.selection =
                      TextSelection.fromPosition(
                    TextPosition(
                        offset: widget.companyAddressController.text.length),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 0.5.h),

          // Use same address for COI checkbox
          Row(
            children: [
              Checkbox(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                value: widget.useSameAddressForCOI,
                activeColor: pinkColor,
                side: const BorderSide(color: whiteColor),
                onChanged: (bool? value) {
                  setState(() {
                    widget.useSameAddressForCOI = value ?? false;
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
          SizedBox(height: 0.5.h),
          if (!widget.useSameAddressForCOI)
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
                  textEditingController: widget.coiAddressController,
                  googleAPIKey: ApiUrls.googleBaseUrl,
                  inputDecoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Type COI address",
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
                  getPlaceDetailWithLatLng: (Prediction prediction) async {
                    widget.coiAddressController.text =
                        prediction.description ?? '';
                  },
                  itemClick: (Prediction prediction) async {
                    widget.coiAddressController.selection =
                        TextSelection.fromPosition(
                      TextPosition(
                          offset: widget.coiAddressController.text.length),
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class ExistingClientSelectDialog extends StatefulWidget {
  final TextEditingController companyController;
  final TextEditingController companyAddressController;
  final TextEditingController coiAddressController;
  final bool useSameAddressForCOI;
  final bool isCompareBilling;
  final ValueChanged<bool> onUseSameAddressChanged;
  final UserData? selectedClient;

  const ExistingClientSelectDialog({
    super.key,
    required this.companyController,
    required this.companyAddressController,
    required this.coiAddressController,
    required this.useSameAddressForCOI,
    required this.onUseSameAddressChanged,
    required this.isCompareBilling,
    this.selectedClient,
  });

  @override
  State<ExistingClientSelectDialog> createState() =>
      _ExistingClientSelectDialogState();
}

class _ExistingClientSelectDialogState
    extends State<ExistingClientSelectDialog> {
  final AdminClientAddController adminClientAddController =
      Get.put(AdminClientAddController()); // Use existing instance
  final newRequestController = Get.put(NewRequestController());

  // Track selection state for Company Address (exclusive selection)
  bool isProvidedDataSelected = false;
  bool isCompanyDataSelected = false;

  // Track selection state for COI Address (exclusive selection)
  bool isProvidedCoiSelected = false;
  bool isCompanyCoiSelected = false;

  // Track selected emails for each profile type - separated by source
  // Provided Data selections
  final Set<EmailContact> selectedProvidedEstimateEmails = {};
  final Set<EmailContact> selectedProvidedDepositEmails = {};
  final Set<EmailContact> selectedProvidedInvoiceEmails = {};

  // Company Data selections
  final Set<EmailContact> selectedCompanyEstimateEmails = {};
  final Set<EmailContact> selectedCompanyDepositEmails = {};
  final Set<EmailContact> selectedCompanyInvoiceEmails = {};

  // Track explicit rejection for each profile type
  bool isProvidedEstimateRejected = false;
  bool isProvidedDepositRejected = false;
  bool isProvidedInvoiceRejected = false;
  bool isCompanyEstimateRejected = false;
  bool isCompanyDepositRejected = false;
  bool isCompanyInvoiceRejected = false;

  final AdminClientAddController controller =
      Get.put(AdminClientAddController());

  @override
  void initState() {
    super.initState();
    adminClientAddController.getCompanies();
    adminClientAddController.selectedCompany.value =
        widget.selectedClient?.businessProfileId ?? BusinessProfile();
    if (adminClientAddController.selectedCompany.value.sId == null) {
      adminClientAddController.selectedCompany.value =
          widget.selectedClient?.businessProfileId ?? BusinessProfile();
    }
  }

  // Auto-fill company details when selection changes
  void _onCompanySelected(BusinessProfile? company) {
    if (company == null || company.sId == null) return;

    setState(() {
      adminClientAddController.selectedCompany.value = company;

      // Auto-fill company name and address
      widget.companyController.text = company.companyName ?? '';
      widget.companyAddressController.text =
          company.clientDetails?.companyAddress ?? '';

      // Handle COI address checkbox
      final bool sameAddress = company.isSameAddress ?? true;
      widget.onUseSameAddressChanged(sameAddress);
      if (sameAddress) {
        widget.coiAddressController.text =
            company.clientDetails?.companyAddress ?? '';
      }

      // Pre-select all emails by default (you can change this logic)
      selectedProvidedEstimateEmails.clear();
      selectedProvidedDepositEmails.clear();
      selectedProvidedInvoiceEmails.clear();
      selectedCompanyEstimateEmails.clear();
      selectedCompanyDepositEmails.clear();
      selectedCompanyInvoiceEmails.clear();

      selectedCompanyEstimateEmails.addAll(
          (company.clientDetails?.emails?.estimateEmails ?? [])
              .cast<EmailContact>());
      selectedCompanyDepositEmails.addAll(
          (company.clientDetails?.emails?.depositInvoiceEmails ?? [])
              .cast<EmailContact>());
      selectedCompanyInvoiceEmails.addAll(
          (company.clientDetails?.emails?.invoiceEmails ?? [])
              .cast<EmailContact>());
    });
  }

  void _mergeSelectedData() {
    final selectedCompany = adminClientAddController.selectedCompany.value;
    final event = newRequestController.newRequestDetailModel.value;

    // Apply company details based on selection
    if (isProvidedDataSelected) {
      // Use provided data from event
      // adminClientAddController.companyController.value.text =
      //     event.contactInformationData?.company ?? '';
      adminClientAddController.companyAddressController.value.text =
          event.contactInformationData?.clientDetails?.companyAddress ?? '';
    } else if (isCompanyDataSelected) {
      // Use selected company data
      // widget.companyController.text = selectedCompany.companyName ?? '';
      widget.companyAddressController.text =
          selectedCompany.clientDetails?.companyAddress ?? '';
      // adminClientAddController.companyController.value.text =
      //     selectedCompany.companyName ?? '';
      adminClientAddController.companyAddressController.value.text =
          selectedCompany.clientDetails?.companyAddress ?? '';
    }

    // Apply COI address based on selection
    if (isProvidedCoiSelected) {
      // Use provided COI address from event
      final bool useSameAddress =
          event.contactInformationData?.isSameAddress ?? true;
      widget.onUseSameAddressChanged(useSameAddress);
      if (!useSameAddress) {
        widget.coiAddressController.text =
            event.contactInformationData?.clientDetails?.cOIAddress ?? '';
      }
    } else if (isCompanyCoiSelected) {
      // Use company's COI address setting
      final bool useSameAddress = selectedCompany.isSameAddress ?? true;
      widget.onUseSameAddressChanged(useSameAddress);
      if (!useSameAddress) {
        widget.coiAddressController.text =
            selectedCompany.clientDetails?.cOIAddress ?? '';
      }
    }

    // Merge selected billing emails from both Provided and Company data
    // Convert EmailContact to Map<String, String> format
    List<Map<String, String>> mergedEstimateProfiles = [];
    List<Map<String, String>> mergedDepositProfiles = [];
    List<Map<String, String>> mergedInvoiceProfiles = [];

    // Add Provided Data selections
    for (var email in selectedProvidedEstimateEmails) {
      mergedEstimateProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.estimateEmail ?? ""),
        "phone": (email.estimateMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    for (var email in selectedProvidedDepositEmails) {
      mergedDepositProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.depositInvoiceEmail ?? ""),
        "phone": (email.depositInvoiceMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    for (var email in selectedProvidedInvoiceEmails) {
      mergedInvoiceProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.invoiceEmail ?? ""),
        "phone": (email.invoiceMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    // Add Company Data selections
    for (var email in selectedCompanyEstimateEmails) {
      mergedEstimateProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.estimateEmail ?? ""),
        "phone": (email.estimateMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    for (var email in selectedCompanyDepositEmails) {
      mergedDepositProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.depositInvoiceEmail ?? ""),
        "phone": (email.depositInvoiceMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    for (var email in selectedCompanyInvoiceEmails) {
      mergedInvoiceProfiles.add({
        "email": CustomWidgets.sanitizeEmail(email.invoiceEmail ?? ""),
        "phone": (email.invoiceMobile ?? "").replaceAll("-", "").trim(),
        "name": email.name ?? "",
      });
    }

    // Set merged data to AdminClientAddController
    if (widget.isCompareBilling) {
      adminClientAddController.estimateProfiles.value = mergedEstimateProfiles;
      adminClientAddController.depositInvoiceProfiles.value =
          mergedDepositProfiles;
      adminClientAddController.invoiceProfiles.value = mergedInvoiceProfiles;
    } else {
      adminClientAddController.newClientEstimateProfiles.value =
          mergedEstimateProfiles;
      adminClientAddController.newClientDepositInvoiceProfiles.value =
          mergedDepositProfiles;
      adminClientAddController.newClientInvoiceProfiles.value =
          mergedInvoiceProfiles;
    }

    Get.back(); // Close dialog
  }

  @override
  Widget build(BuildContext context) {
    final NewRequestDetailModel event =
        newRequestController.newRequestDetailModel.value;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: pinkColor, width: 1),
      ),
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: "Select From Existing Client",
              textColor: whiteColor,
              textSize: 14,
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: 1.h),
            CustomText(
              text:
                  "Search and select a company to compare billing information with event's contact information",
              textColor: whiteColor.withOpacity(0.8),
              textSize: 10,
              fontWeight: FontWeight.w400,
            ),
            SizedBox(height: 2.h),
            CustomSearchableDropdown<BusinessProfile>(
              heading: "",
              hintText: "Select Company",
              searchHintText: "Search company...",
              items: adminClientAddController.companiesList,
              selectedItem:
                  adminClientAddController.selectedCompany.value.sId != null
                      ? adminClientAddController.selectedCompany.value
                      : null,
              itemLabel: (company) => company.companyName ?? '',
              onChanged: _onCompanySelected,
            ),
            SizedBox(height: 1.h),
            Obx(() {
              final selectedCompany =
                  adminClientAddController.selectedCompany.value;
              if (selectedCompany.sId == null) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text:
                        "The following fields differ from your provided billing information. Choose which values you want to add to your client:",
                    textColor: dimGray,
                    textSize: 9,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: 1.h),

                  // Company Details Section
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("Company Details:"),
                        SizedBox(height: 0.5.h),
                        _buildComparisonRow(
                          label: "Company Address:",
                          providedData: event.contactInformationData
                                  ?.clientDetails?.companyAddress ??
                              "N/A",
                          companyData: (selectedCompany.clientDetails
                                      ?.companyAddress?.isNotEmpty ??
                                  false)
                              ? selectedCompany.clientDetails?.companyAddress ??
                                  "N/A"
                              : "N/A",
                          onAddProvided: () {
                            // Selection state is tracked by button visual feedback
                            // Controller updates happen on Merge button click
                          },
                          onAddCompany: () {
                            widget.companyAddressController.text =
                                selectedCompany.clientDetails?.companyAddress ??
                                    '';
                          },
                          isProvidedSelected: isProvidedDataSelected,
                          isCompanySelected: isCompanyDataSelected,
                          onProvidedSelected: () {
                            setState(() {
                              isProvidedDataSelected = true;
                              isCompanyDataSelected = false;
                            });
                          },
                          onCompanySelected: () {
                            setState(() {
                              isCompanyDataSelected = true;
                              isProvidedDataSelected = false;
                            });
                          },
                          onProvidedRejected: () {
                            setState(() {
                              isProvidedDataSelected = false;
                            });
                          },
                          onCompanyRejected: () {
                            setState(() {
                              isCompanyDataSelected = false;
                            });
                          },
                        ),
                        SizedBox(height: 0.5.h),
                        if (selectedCompany.isSameAddress == false)
                          _buildComparisonRow(
                            label: "Use Same Address for COI:",
                            // TODO: get from event
                            providedData:
                                event.contactInformationData?.isSameAddress ==
                                        true
                                    ? "Yes"
                                    : "No",
                            companyData: selectedCompany.isSameAddress == true
                                ? "Yes"
                                : "No",
                            onAddProvided: () {
                              // Provided data is already set
                            },
                            onAddCompany: () {
                              widget.onUseSameAddressChanged(true);
                            },
                            isProvidedSelected: isProvidedCoiSelected,
                            isCompanySelected: isCompanyCoiSelected,
                            onProvidedSelected: () {
                              setState(() {
                                isProvidedCoiSelected = true;
                                isCompanyCoiSelected = false;
                              });
                            },
                            onCompanySelected: () {
                              setState(() {
                                isCompanyCoiSelected = true;
                                isProvidedCoiSelected = false;
                              });
                            },
                            onProvidedRejected: () {
                              setState(() {
                                isProvidedCoiSelected = false;
                              });
                            },
                            onCompanyRejected: () {
                              setState(() {
                                isCompanyCoiSelected = false;
                              });
                            },
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 1.h),

                  // Billing Information Section
                  // if (selectedCompany.clientDetails?.emails?.estimateEmails
                  //             ?.isNotEmpty ==
                  //         true ||
                  //     selectedCompany.clientDetails?.emails
                  //             ?.depositInvoiceEmails?.isNotEmpty ==
                  //         true ||
                  //     selectedCompany.clientDetails?.emails?.invoiceEmails
                  //             ?.isNotEmpty ==
                  //         true)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("Billing Information:"),
                        SizedBox(height: 0.3.h),
                        CustomText(
                          text:
                              "Click check/cross icons to select individual emails",
                          textColor: dimGray,
                          textSize: 8,
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.right,
                        ),
                        SizedBox(height: 0.5.h),

                        // Estimate Profiles
                        _buildEmailProfilesRow(
                          label: "Estimate Profiles:",
                          providedData: event.contactInformationData
                                  ?.clientDetails?.emails?.estimateEmails ??
                              [],
                          companyEmails: selectedCompany
                                  .clientDetails?.emails?.estimateEmails ??
                              [],
                          selectedProvidedEmails:
                              selectedProvidedEstimateEmails,
                          selectedCompanyEmails: selectedCompanyEstimateEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                selectedProvidedEstimateEmails.addAll((event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.estimateEmails ??
                                        [])
                                    .cast<EmailContact>());
                                isProvidedEstimateRejected = false;
                              } else {
                                selectedProvidedEstimateEmails.clear();
                                isProvidedEstimateRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                selectedCompanyEstimateEmails.addAll(
                                    (selectedCompany.clientDetails?.emails
                                                ?.estimateEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyEstimateRejected = false;
                              } else {
                                selectedCompanyEstimateEmails.clear();
                                isCompanyEstimateRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedEstimateEmails.add(email);
                                isProvidedEstimateRejected = false;
                              } else {
                                selectedProvidedEstimateEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyEstimateEmails.add(email);
                                isCompanyEstimateRejected = false;
                              } else {
                                selectedCompanyEstimateEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedEstimateRejected,
                          isCompanyRejected: isCompanyEstimateRejected,
                        ),
                        SizedBox(height: 0.5.h),
                        Divider(color: pinkColor, thickness: 1),

                        // Deposit Invoice
                        _buildEmailProfilesRow(
                          label: "Deposit Invoice Profiles:",
                          providedData: event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.emails
                                  ?.depositInvoiceEmails ??
                              [],
                          companyEmails: selectedCompany.clientDetails?.emails
                                  ?.depositInvoiceEmails ??
                              [],
                          selectedProvidedEmails: selectedProvidedDepositEmails,
                          selectedCompanyEmails: selectedCompanyDepositEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                selectedProvidedDepositEmails.addAll((event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.depositInvoiceEmails ??
                                        [])
                                    .cast<EmailContact>());
                                isProvidedDepositRejected = false;
                              } else {
                                selectedProvidedDepositEmails.clear();
                                isProvidedDepositRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                selectedCompanyDepositEmails.addAll(
                                    (selectedCompany.clientDetails?.emails
                                                ?.depositInvoiceEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyDepositRejected = false;
                              } else {
                                selectedCompanyDepositEmails.clear();
                                isCompanyDepositRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedDepositEmails.add(email);
                                isProvidedDepositRejected = false;
                              } else {
                                selectedProvidedDepositEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyDepositEmails.add(email);
                                isCompanyDepositRejected = false;
                              } else {
                                selectedCompanyDepositEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedDepositRejected,
                          isCompanyRejected: isCompanyDepositRejected,
                        ),
                        SizedBox(height: 0.5.h),
                        Divider(color: pinkColor, thickness: 1),

                        // Invoice Profiles
                        _buildEmailProfilesRow(
                          label: "Invoice Profiles:",
                          providedData: event.contactInformationData
                                  ?.clientDetails?.emails?.invoiceEmails ??
                              [],
                          companyEmails: selectedCompany
                                  .clientDetails?.emails?.invoiceEmails ??
                              [],
                          selectedProvidedEmails: selectedProvidedInvoiceEmails,
                          selectedCompanyEmails: selectedCompanyInvoiceEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                selectedProvidedInvoiceEmails.addAll((event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.invoiceEmails ??
                                        [])
                                    .cast<EmailContact>());
                                isProvidedInvoiceRejected = false;
                              } else {
                                selectedProvidedInvoiceEmails.clear();
                                isProvidedInvoiceRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                selectedCompanyInvoiceEmails.addAll(
                                    (selectedCompany.clientDetails?.emails
                                                ?.invoiceEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyInvoiceRejected = false;
                              } else {
                                selectedCompanyInvoiceEmails.clear();
                                isCompanyInvoiceRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedInvoiceEmails.add(email);
                                isProvidedInvoiceRejected = false;
                              } else {
                                selectedProvidedInvoiceEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyInvoiceEmails.add(email);
                                isCompanyInvoiceRejected = false;
                              } else {
                                selectedCompanyInvoiceEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedInvoiceRejected,
                          isCompanyRejected: isCompanyInvoiceRejected,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),

                  Row(
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () => Get.back(),
                          title: 'Cancel',
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                          onTap: _mergeSelectedData,
                          color: pinkColor,
                          title: 'Merge',
                        ),
                      ),
                    ],
                  )
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return CustomText(
      text: title,
      textColor: pinkColor,
      textSize: 12,
      fontWeight: FontWeight.w500,
    );
  }

  Widget _buildComparisonRow({
    required String label,
    required String providedData,
    required String companyData,
    required VoidCallback onAddProvided,
    required VoidCallback onAddCompany,
    required bool isProvidedSelected,
    required bool isCompanySelected,
    required VoidCallback onProvidedSelected,
    required VoidCallback onCompanySelected,
    required VoidCallback onProvidedRejected,
    required VoidCallback onCompanyRejected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w400,
        ),
        SizedBox(height: 0.5.h),
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: whiteColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Provided Data",
                          textColor: whiteColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                            onProvidedSelected,
                            isProvidedSelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isProvidedDataSelected = true;
                          //       isCompanyDataSelected = false;
                          //     });
                          //     onAddProvided();
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 4, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(
                          //         color: isProvidedDataSelected
                          //             ? Colors.green
                          //             : whiteColor,
                          //         width: isProvidedDataSelected ? 2 : 1,
                          //       ),
                          //       color: isProvidedDataSelected
                          //           ? Colors.green.withOpacity(0.2)
                          //           : Colors.transparent,
                          //     ),
                          //     child: Row(
                          //       children: [
                          //         InkWell(
                          //           child: Icon(
                          //             Icons.check_circle,
                          //             color: Colors.green,
                          //             size: 16,
                          //           ),
                          //         ),
                          //         SizedBox(width: 1.w),
                          //         CustomText(
                          //           text: "Add",
                          //           textColor: isProvidedDataSelected
                          //               ? Colors.green
                          //               : whiteColor,
                          //           textSize: 8,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(
                            onProvidedRejected,
                            !isProvidedSelected && isCompanySelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isProvidedDataSelected = false;
                          //     });
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  CustomText(
                    text: providedData,
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                ],
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Company Data",
                          textColor: pinkColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                            onCompanySelected,
                            isCompanySelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isCompanyDataSelected = true;
                          //       isProvidedDataSelected = false;
                          //     });
                          //     onAddCompany();
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(
                          //         color: isCompanyDataSelected
                          //             ? pinkColor
                          //             : whiteColor,
                          //         width: isCompanyDataSelected ? 2 : 1,
                          //       ),
                          //       color: isCompanyDataSelected
                          //           ? pinkColor.withOpacity(0.2)
                          //           : Colors.transparent,
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: isCompanyDataSelected
                          //           ? pinkColor
                          //           : whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(
                            onCompanyRejected,
                            !isCompanySelected && isProvidedSelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isCompanyDataSelected = false;
                          //     });
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  CustomText(
                    text: companyData,
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddButton(VoidCallback onTap, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.green : whiteColor,
            width: isSelected ? 2 : 1,
          ),
          color:
              isSelected ? Colors.green.withOpacity(0.2) : Colors.transparent,
        ),
        child: Row(
          children: [
            if (isSelected)
              InkWell(
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            if (isSelected) SizedBox(width: 1.w),
            CustomText(
              text: "Add",
              textColor: isSelected ? Colors.green : whiteColor,
              textSize: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectButton(VoidCallback onTap, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.red : whiteColor,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? Colors.red.withOpacity(0.2) : Colors.transparent,
        ),
        child: Row(
          children: [
            if (isSelected)
              InkWell(
                child: Icon(
                  Icons.cancel,
                  color: Colors.red,
                  size: 16,
                ),
              ),
            if (isSelected) SizedBox(width: 1.w),
            CustomText(
              text: "Reject",
              textColor: isSelected ? Colors.red : whiteColor,
              textSize: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailProfilesRow({
    required String label,
    required List<EmailContact> providedData,
    required List<EmailContact> companyEmails,
    required Set<dynamic> selectedProvidedEmails,
    required Set<dynamic> selectedCompanyEmails,
    required ValueChanged<bool> onToggleAllProvided,
    required ValueChanged<bool> onToggleAllCompany,
    required void Function(dynamic email, bool selected) onToggleSingleProvided,
    required void Function(dynamic email, bool selected) onToggleSingleCompany,
    required bool isProvidedRejected,
    required bool isCompanyRejected,
  }) {
    bool isFromEstimte = label == "Estimate Profiles:";
    bool isFromInvoice = label == "Invoice Profiles:";
    bool isFromBilling = label == "Deposit Invoice Profiles:";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w400,
        ),
        SizedBox(height: 0.5.h),
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: whiteColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Provided Data",
                          textColor: whiteColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                              () => onToggleAllProvided(true),
                              providedData.isNotEmpty &&
                                  selectedProvidedEmails.length ==
                                      providedData.length),
                          // InkWell(
                          //   onTap: () => onToggleAllProvided(true),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(() => onToggleAllProvided(false),
                              isProvidedRejected),
                          // InkWell(
                          //   onTap: () => onToggleAllProvided(false),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  // CustomText(
                  //   text: providedData,
                  //   textColor: dimGray,
                  //   textSize: 9,
                  // ),
                  if (providedData.isEmpty)
                    CustomText(
                      text: "No profiles added",
                      textColor: dimGray,
                      textSize: 9,
                    )
                  else
                    Wrap(
                      spacing: 1.w,
                      runSpacing: 0.5.h,
                      children: providedData.map((email) {
                        final bool isSelected =
                            selectedProvidedEmails.contains(email);
                        String emailName = '';
                        emailName = email.name ?? 'Unknown';

                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? greenColor.withOpacity(0.4)
                                : pinkColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: pinkColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onToggleSingleProvided(email, !isSelected);
                                },
                                onLongPressStart: (details) {
                                  showMenu(
                                    color: blackColor,
                                    context: Get.context!,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                          color: pinkColor, width: 1.5),
                                    ),
                                    position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        details.globalPosition.dx,
                                        details.globalPosition.dy),
                                    items: [
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Name:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: email.name ?? '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Phone:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: CustomWidgets.formatMobileNumber(
                                                    isFromEstimte
                                                        ? email.estimateMobile ??
                                                            ''
                                                        : isFromInvoice
                                                            ? email.invoiceMobile ??
                                                                ''
                                                            : email.depositInvoiceMobile ??
                                                                ''),
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Email:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: isFromEstimte
                                                    ? email.estimateEmail ?? ''
                                                    : isFromInvoice
                                                        ? email.invoiceEmail ??
                                                            ''
                                                        : email.depositInvoiceEmail ??
                                                            '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: CustomText(
                                  text: emailName,
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ),
                              // SizedBox(width: 1.w),
                              // if (!isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleProvided(
                              //         email, true), // Select
                              //     child: Icon(
                              //       Icons.check_circle,
                              //       color: Colors.green,
                              //       size: 18,
                              //     ),
                              //   ),
                              // if (isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleProvided(
                              //         email, false), // Deselect
                              //     child: Icon(
                              //       Icons.cancel,
                              //       color: Colors.red,
                              //       size: 18,
                              //     ),
                              //   ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Company Data",
                          textColor: pinkColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                              () => onToggleAllCompany(true),
                              companyEmails.isNotEmpty &&
                                  selectedCompanyEmails.length ==
                                      companyEmails.length),
                          // InkWell(
                          //   onTap: () => onToggleAllCompany(true),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(() => onToggleAllCompany(false),
                              isCompanyRejected),
                          // InkWell(
                          //   onTap: () => onToggleAllCompany(false),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  if (companyEmails.isEmpty)
                    CustomText(
                      text: "No profiles added",
                      textColor: dimGray,
                      textSize: 9,
                    )
                  else
                    Wrap(
                      spacing: 1.w,
                      runSpacing: 0.5.h,
                      children: companyEmails.map((email) {
                        final bool isSelected =
                            selectedCompanyEmails.contains(email);
                        String emailName = '';
                        emailName = email.name ?? 'Unknown';

                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? greenColor.withOpacity(0.4)
                                : pinkColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: pinkColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onToggleSingleCompany(email, !isSelected);
                                },
                                onLongPressStart: (details) {
                                  showMenu(
                                    color: blackColor,
                                    context: Get.context!,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                          color: pinkColor, width: 1.5),
                                    ),
                                    position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        details.globalPosition.dx,
                                        details.globalPosition.dy),
                                    items: [
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Name:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: email.name ?? '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Phone:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: CustomWidgets.formatMobileNumber(
                                                    isFromEstimte
                                                        ? email.estimateMobile ??
                                                            ''
                                                        : isFromInvoice
                                                            ? email.invoiceMobile ??
                                                                ''
                                                            : email.depositInvoiceMobile ??
                                                                ''),
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Email:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: isFromEstimte
                                                    ? email.estimateEmail ?? ''
                                                    : isFromInvoice
                                                        ? email.invoiceEmail ??
                                                            ''
                                                        : email.depositInvoiceEmail ??
                                                            '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: CustomText(
                                  text: emailName,
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ),
                              // SizedBox(width: 1.w),
                              // if (!isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleCompany(
                              //         email, true), // Select
                              //     child: Icon(
                              //       Icons.check_circle,
                              //       color: Colors.green,
                              //       size: 16,
                              //     ),
                              //   ),
                              // if (isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleCompany(
                              //         email, false), // Deselect
                              //     child: Icon(
                              //       Icons.cancel,
                              //       color: Colors.red,
                              //       size: 16,
                              //     ),
                              //   ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ExistingNewClientSelectDialog extends StatefulWidget {
  final TextEditingController companyController;
  final TextEditingController companyAddressController;
  final TextEditingController coiAddressController;
  final bool useSameAddressForCOI;
  final bool isCompareBilling;
  final ValueChanged<bool> onUseSameAddressChanged;
  final UserData? selectedClient;

  const ExistingNewClientSelectDialog({
    super.key,
    required this.companyController,
    required this.companyAddressController,
    required this.coiAddressController,
    required this.useSameAddressForCOI,
    required this.onUseSameAddressChanged,
    required this.isCompareBilling,
    this.selectedClient,
  });

  @override
  State<ExistingNewClientSelectDialog> createState() =>
      _ExistingNewClientSelectDialogState();
}

class _ExistingNewClientSelectDialogState
    extends State<ExistingNewClientSelectDialog> {
  final AdminClientAddController adminClientAddController =
      Get.put(AdminClientAddController()); // Use existing instance
  final newRequestController = Get.put(NewRequestController());

  // Track selection state for Company Address (exclusive selection)
  bool isProvidedDataSelected = false;
  bool isCompanyDataSelected = false;

  // Track selection state for COI Address (exclusive selection)
  bool isProvidedCoiSelected = false;
  bool isCompanyCoiSelected = false;

  // Track selected emails for each profile type - separated by source
  // Provided Data selections
  final Set<EmailContact> selectedProvidedEstimateEmails = {};
  final Set<EmailContact> selectedProvidedDepositEmails = {};
  final Set<EmailContact> selectedProvidedInvoiceEmails = {};

  // Company Data selections
  final Set<EmailContact> selectedCompanyEstimateEmails = {};
  final Set<EmailContact> selectedCompanyDepositEmails = {};
  final Set<EmailContact> selectedCompanyInvoiceEmails = {};

  // Track explicit rejection for each profile type
  bool isProvidedEstimateRejected = false;
  bool isProvidedDepositRejected = false;
  bool isProvidedInvoiceRejected = false;
  bool isCompanyEstimateRejected = false;
  bool isCompanyDepositRejected = false;
  bool isCompanyInvoiceRejected = false;

  final AdminClientAddController controller =
      Get.put(AdminClientAddController());

  @override
  void initState() {
    super.initState();
    adminClientAddController.getCompanies();
    adminClientAddController.providedCompany.value = BusinessProfile();
    // adminClientAddController.selectedCompany.value =
    //     widget.selectedClient?.businessProfileId ?? BusinessProfile();
    // if (adminClientAddController.selectedCompany.value.sId == null) {
    //   adminClientAddController.selectedCompany.value =
    //       widget.selectedClient?.businessProfileId ?? BusinessProfile();
    // }
  }

  // Auto-fill company details when selection changes
  void _onCompanySelected(BusinessProfile? company) {
    if (company == null || company.sId == null) return;

    setState(() {
      adminClientAddController.providedCompany.value = company;
      final providedCompany = adminClientAddController.providedCompany.value;

      // Auto-fill company name and address from providedCompany if available
      // widget.companyController.text =
      //     providedCompany.companyName ?? company.companyName ?? '';
      // widget.companyAddressController.text =
      //     providedCompany.clientDetails?.companyAddress ??
      //         company.clientDetails?.companyAddress ??
      //         '';

      // // Handle COI address checkbox - prefer providedCompany
      // final bool sameAddress =
      //     providedCompany.isSameAddress ?? company.isSameAddress ?? true;
      // widget.onUseSameAddressChanged(sameAddress);
      // if (sameAddress) {
      //   widget.coiAddressController.text =
      //       providedCompany.clientDetails?.companyAddress ??
      //           company.clientDetails?.companyAddress ??
      //           '';
      // }

      // Pre-select all emails by default (you can change this logic)
      selectedProvidedEstimateEmails.clear();
      selectedProvidedDepositEmails.clear();
      selectedProvidedInvoiceEmails.clear();
      selectedCompanyEstimateEmails.clear();
      selectedCompanyDepositEmails.clear();
      selectedCompanyInvoiceEmails.clear();

      // Pre-select emails from providedCompany instead of selectedCompany
      selectedCompanyEstimateEmails.addAll(
          (providedCompany.clientDetails?.emails?.estimateEmails ?? [])
              .cast<EmailContact>());
      selectedCompanyDepositEmails.addAll(
          (providedCompany.clientDetails?.emails?.depositInvoiceEmails ?? [])
              .cast<EmailContact>());
      selectedCompanyInvoiceEmails.addAll(
          (providedCompany.clientDetails?.emails?.invoiceEmails ?? [])
              .cast<EmailContact>());
    });
  }

  void _mergeSelectedData() {
    final selectedCompany = adminClientAddController.selectedCompany.value;
    final providedCompany = adminClientAddController.providedCompany.value;
    final event = newRequestController.newRequestDetailModel.value;

    // Apply company details based on selection
    if (isProvidedDataSelected) {
      // Use provided data from selectedCompany if available, otherwise from event
      final companyName = (selectedCompany.companyName?.isNotEmpty ?? false)
          ? selectedCompany.companyName ?? ''
          : event.contactInformationData?.company ?? '';
      final companyAddress =
          (selectedCompany.clientDetails?.companyAddress?.isNotEmpty ?? false)
              ? selectedCompany.clientDetails?.companyAddress ?? ''
              : event.contactInformationData?.clientDetails?.companyAddress ??
                  '';

      // adminClientAddController.companyController.value.text = companyName;
      adminClientAddController.companyAddressController.value.text =
          companyAddress;
    } else if (isCompanyDataSelected) {
      // Use providedCompany data
      // widget.companyController.text = providedCompany.companyName ?? '';
      widget.companyAddressController.text =
          providedCompany.clientDetails?.companyAddress ?? '';
      // adminClientAddController.companyController.value.text =
      //     providedCompany.companyName ?? '';
      adminClientAddController.companyAddressController.value.text =
          providedCompany.clientDetails?.companyAddress ?? '';
    }

    // Apply COI address based on selection
    if (isProvidedCoiSelected) {
      // Use provided COI address from selectedCompany if available, otherwise from event
      final useSameAddress = (selectedCompany.isSameAddress != null)
          ? selectedCompany.isSameAddress ?? true
          : event.contactInformationData?.isSameAddress ?? true;
      final coiAddress =
          (selectedCompany.clientDetails?.cOIAddress?.isNotEmpty ?? false)
              ? selectedCompany.clientDetails?.cOIAddress ?? ''
              : event.contactInformationData?.clientDetails?.cOIAddress ?? '';

      widget.onUseSameAddressChanged(useSameAddress);
      if (!useSameAddress) {
        widget.coiAddressController.text = coiAddress;
      }
    } else if (isCompanyCoiSelected) {
      // Use providedCompany's COI address setting
      final bool useSameAddress = providedCompany.isSameAddress ?? true;
      widget.onUseSameAddressChanged(useSameAddress);
      if (!useSameAddress) {
        widget.coiAddressController.text =
            providedCompany.clientDetails?.cOIAddress ?? '';
      }
    }

    // Merge selected billing emails from both Provided and Company data
    // Convert EmailContact to Map<String, String> format
    List<Map<String, String>> mergedEstimateProfiles = [];
    List<Map<String, String>> mergedDepositProfiles = [];
    List<Map<String, String>> mergedInvoiceProfiles = [];

    // Add Provided Data selections
    for (var email in selectedProvidedEstimateEmails) {
      mergedEstimateProfiles.add({
        "email": email.estimateEmail ?? "",
        "phone": email.estimateMobile ?? "",
        "name": email.name ?? "",
      });
    }

    for (var email in selectedProvidedDepositEmails) {
      mergedDepositProfiles.add({
        "email": email.depositInvoiceEmail ?? "",
        "phone": email.depositInvoiceMobile ?? "",
        "name": email.name ?? "",
      });
    }

    for (var email in selectedProvidedInvoiceEmails) {
      mergedInvoiceProfiles.add({
        "email": email.invoiceEmail ?? "",
        "phone": email.invoiceMobile ?? "",
        "name": email.name ?? "",
      });
    }

    // Add Company Data selections
    for (var email in selectedCompanyEstimateEmails) {
      mergedEstimateProfiles.add({
        "email": email.estimateEmail ?? "",
        "phone": email.estimateMobile ?? "",
        "name": email.name ?? "",
      });
    }

    for (var email in selectedCompanyDepositEmails) {
      mergedDepositProfiles.add({
        "email": email.depositInvoiceEmail ?? "",
        "phone": email.depositInvoiceMobile ?? "",
        "name": email.name ?? "",
      });
    }

    for (var email in selectedCompanyInvoiceEmails) {
      mergedInvoiceProfiles.add({
        "email": email.invoiceEmail ?? "",
        "phone": email.invoiceMobile ?? "",
        "name": email.name ?? "",
      });
    }

    // Set merged data to AdminClientAddController
    if (widget.isCompareBilling) {
      adminClientAddController.estimateProfiles.value = mergedEstimateProfiles;
      adminClientAddController.depositInvoiceProfiles.value =
          mergedDepositProfiles;
      adminClientAddController.invoiceProfiles.value = mergedInvoiceProfiles;
    } else {
      adminClientAddController.newClientEstimateProfiles.value =
          mergedEstimateProfiles;
      adminClientAddController.newClientDepositInvoiceProfiles.value =
          mergedDepositProfiles;
      adminClientAddController.newClientInvoiceProfiles.value =
          mergedInvoiceProfiles;
    }

    Get.back(); // Close dialog
  }

  @override
  Widget build(BuildContext context) {
    final NewRequestDetailModel event =
        newRequestController.newRequestDetailModel.value;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: pinkColor, width: 1),
      ),
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: "Select From Existing Client",
              textColor: whiteColor,
              textSize: 14,
              fontWeight: FontWeight.w500,
            ),
            SizedBox(height: 1.h),
            CustomText(
              text:
                  "Search and select a company to compare billing information with event's contact information",
              textColor: whiteColor.withOpacity(0.8),
              textSize: 10,
              fontWeight: FontWeight.w400,
            ),
            SizedBox(height: 2.h),
            CustomSearchableDropdown<BusinessProfile>(
              heading: "",
              hintText: "Select Company",
              searchHintText: "Search company...",
              items: adminClientAddController.companiesList,
              selectedItem:
                  adminClientAddController.providedCompany.value.sId != null
                      ? adminClientAddController.providedCompany.value
                      : null,
              itemLabel: (company) => company.companyName ?? '',
              onChanged: _onCompanySelected,
            ),
            SizedBox(height: 1.h),
            Obx(() {
              final providedCompany =
                  adminClientAddController.providedCompany.value;
              final selectedCompany =
                  adminClientAddController.selectedCompany.value;
              if (providedCompany.sId == null) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text:
                        "The following fields differ from your provided billing information. Choose which values you want to add to your client:",
                    textColor: dimGray,
                    textSize: 9,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: 1.h),

                  // Company Details Section
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("Company Details:"),
                        SizedBox(height: 0.5.h),
                        _buildComparisonRow(
                          label: "Company Address:",
                          // Use selectedCompany data if available, otherwise use event data
                          providedData: (selectedCompany.clientDetails
                                      ?.companyAddress?.isNotEmpty ??
                                  false)
                              ? selectedCompany.clientDetails?.companyAddress ??
                                  "N/A"
                              : event.contactInformationData?.clientDetails
                                      ?.companyAddress ??
                                  "N/A",
                          // Always use providedCompany data for companyData
                          companyData:
                              providedCompany.clientDetails?.companyAddress ??
                                  "N/A",
                          onAddProvided: () {
                            // Selection state is tracked by button visual feedback
                            // Controller updates happen on Merge button click
                          },
                          onAddCompany: () {
                            widget.companyAddressController.text =
                                providedCompany.clientDetails?.companyAddress ??
                                    '';
                          },
                          isProvidedSelected: isProvidedDataSelected,
                          isCompanySelected: isCompanyDataSelected,
                          onProvidedSelected: () {
                            setState(() {
                              isProvidedDataSelected = true;
                              isCompanyDataSelected = false;
                            });
                          },
                          onCompanySelected: () {
                            setState(() {
                              isCompanyDataSelected = true;
                              isProvidedDataSelected = false;
                            });
                          },
                          onProvidedRejected: () {
                            setState(() {
                              isProvidedDataSelected = false;
                            });
                          },
                          onCompanyRejected: () {
                            setState(() {
                              isCompanyDataSelected = false;
                            });
                          },
                        ),
                        SizedBox(height: 0.5.h),
                        if (selectedCompany.isSameAddress == false)
                          _buildComparisonRow(
                            label: "Use Same Address for COI:",
                            // TODO: get from event
                            providedData:
                                event.contactInformationData?.isSameAddress ==
                                        true
                                    ? "Yes"
                                    : "No",
                            companyData: selectedCompany.isSameAddress == true
                                ? "Yes"
                                : "No",
                            onAddProvided: () {
                              // Provided data is already set
                            },
                            onAddCompany: () {
                              widget.onUseSameAddressChanged(true);
                            },
                            isProvidedSelected: isProvidedCoiSelected,
                            isCompanySelected: isCompanyCoiSelected,
                            onProvidedSelected: () {
                              setState(() {
                                isProvidedCoiSelected = true;
                                isCompanyCoiSelected = false;
                              });
                            },
                            onCompanySelected: () {
                              setState(() {
                                isCompanyCoiSelected = true;
                                isProvidedCoiSelected = false;
                              });
                            },
                            onProvidedRejected: () {
                              setState(() {
                                isProvidedCoiSelected = false;
                              });
                            },
                            onCompanyRejected: () {
                              setState(() {
                                isCompanyCoiSelected = false;
                              });
                            },
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 1.h),

                  // Billing Information Section
                  // if (selectedCompany.clientDetails?.emails?.estimateEmails
                  //             ?.isNotEmpty ==
                  //         true ||
                  //     selectedCompany.clientDetails?.emails
                  //             ?.depositInvoiceEmails?.isNotEmpty ==
                  //         true ||
                  //     selectedCompany.clientDetails?.emails?.invoiceEmails
                  //             ?.isNotEmpty ==
                  //         true)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader("Billing Information:"),
                        SizedBox(height: 0.3.h),
                        CustomText(
                          text:
                              "Click check/cross icons to select individual emails",
                          textColor: dimGray,
                          textSize: 8,
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.right,
                        ),
                        SizedBox(height: 0.5.h),

                        // Estimate Profiles
                        _buildEmailProfilesRow(
                          label: "Estimate Profiles:",
                          // Use selectedCompany data if available, otherwise use event data
                          providedData: (selectedCompany.clientDetails?.emails
                                      ?.estimateEmails?.isNotEmpty ??
                                  false)
                              ? selectedCompany
                                      .clientDetails?.emails?.estimateEmails ??
                                  []
                              : event.contactInformationData?.clientDetails
                                      ?.emails?.estimateEmails ??
                                  [],
                          // Always use providedCompany data for companyEmails
                          companyEmails: providedCompany
                                  .clientDetails?.emails?.estimateEmails ??
                              [],
                          selectedProvidedEmails:
                              selectedProvidedEstimateEmails,
                          selectedCompanyEmails: selectedCompanyEstimateEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                // Use selectedCompany data if available, otherwise use event data
                                final emails = (selectedCompany
                                            .clientDetails
                                            ?.emails
                                            ?.estimateEmails
                                            ?.isNotEmpty ??
                                        false)
                                    ? selectedCompany.clientDetails?.emails
                                            ?.estimateEmails ??
                                        []
                                    : event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.estimateEmails ??
                                        [];
                                selectedProvidedEstimateEmails
                                    .addAll(emails.cast<EmailContact>());
                                isProvidedEstimateRejected = false;
                              } else {
                                selectedProvidedEstimateEmails.clear();
                                isProvidedEstimateRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                // Use providedCompany data
                                selectedCompanyEstimateEmails.addAll(
                                    (providedCompany.clientDetails?.emails
                                                ?.estimateEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyEstimateRejected = false;
                              } else {
                                selectedCompanyEstimateEmails.clear();
                                isCompanyEstimateRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedEstimateEmails.add(email);
                                isProvidedEstimateRejected = false;
                              } else {
                                selectedProvidedEstimateEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyEstimateEmails.add(email);
                                isCompanyEstimateRejected = false;
                              } else {
                                selectedCompanyEstimateEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedEstimateRejected,
                          isCompanyRejected: isCompanyEstimateRejected,
                        ),
                        SizedBox(height: 0.5.h),
                        Divider(color: pinkColor, thickness: 1),

                        // Deposit Invoice
                        _buildEmailProfilesRow(
                          label: "Deposit Invoice Profiles:",
                          // Use selectedCompany data if available, otherwise use event data
                          providedData: (selectedCompany.clientDetails?.emails
                                      ?.depositInvoiceEmails?.isNotEmpty ??
                                  false)
                              ? selectedCompany.clientDetails?.emails
                                      ?.depositInvoiceEmails ??
                                  []
                              : event.contactInformationData?.clientDetails
                                      ?.emails?.depositInvoiceEmails ??
                                  [],
                          // Always use providedCompany data for companyEmails
                          companyEmails: providedCompany.clientDetails?.emails
                                  ?.depositInvoiceEmails ??
                              [],
                          selectedProvidedEmails: selectedProvidedDepositEmails,
                          selectedCompanyEmails: selectedCompanyDepositEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                // Use selectedCompany data if available, otherwise use event data
                                final emails = (selectedCompany
                                            .clientDetails
                                            ?.emails
                                            ?.depositInvoiceEmails
                                            ?.isNotEmpty ??
                                        false)
                                    ? selectedCompany.clientDetails?.emails
                                            ?.depositInvoiceEmails ??
                                        []
                                    : event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.depositInvoiceEmails ??
                                        [];
                                selectedProvidedDepositEmails
                                    .addAll(emails.cast<EmailContact>());
                                isProvidedDepositRejected = false;
                              } else {
                                selectedProvidedDepositEmails.clear();
                                isProvidedDepositRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                // Use providedCompany data
                                selectedCompanyDepositEmails.addAll(
                                    (providedCompany.clientDetails?.emails
                                                ?.depositInvoiceEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyDepositRejected = false;
                              } else {
                                selectedCompanyDepositEmails.clear();
                                isCompanyDepositRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedDepositEmails.add(email);
                                isProvidedDepositRejected = false;
                              } else {
                                selectedProvidedDepositEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyDepositEmails.add(email);
                                isCompanyDepositRejected = false;
                              } else {
                                selectedCompanyDepositEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedDepositRejected,
                          isCompanyRejected: isCompanyDepositRejected,
                        ),
                        SizedBox(height: 0.5.h),
                        Divider(color: pinkColor, thickness: 1),

                        // Invoice Profiles
                        _buildEmailProfilesRow(
                          label: "Invoice Profiles:",
                          // Use selectedCompany data if available, otherwise use event data
                          providedData: (selectedCompany.clientDetails?.emails
                                      ?.invoiceEmails?.isNotEmpty ??
                                  false)
                              ? selectedCompany
                                      .clientDetails?.emails?.invoiceEmails ??
                                  []
                              : event.contactInformationData?.clientDetails
                                      ?.emails?.invoiceEmails ??
                                  [],
                          // Always use providedCompany data for companyEmails
                          companyEmails: providedCompany
                                  .clientDetails?.emails?.invoiceEmails ??
                              [],
                          selectedProvidedEmails: selectedProvidedInvoiceEmails,
                          selectedCompanyEmails: selectedCompanyInvoiceEmails,
                          onToggleAllProvided: (add) {
                            setState(() {
                              if (add) {
                                // Use selectedCompany data if available, otherwise use event data
                                final emails = (selectedCompany
                                            .clientDetails
                                            ?.emails
                                            ?.invoiceEmails
                                            ?.isNotEmpty ??
                                        false)
                                    ? selectedCompany.clientDetails?.emails
                                            ?.invoiceEmails ??
                                        []
                                    : event
                                            .contactInformationData
                                            ?.clientDetails
                                            ?.emails
                                            ?.invoiceEmails ??
                                        [];
                                selectedProvidedInvoiceEmails
                                    .addAll(emails.cast<EmailContact>());
                                isProvidedInvoiceRejected = false;
                              } else {
                                selectedProvidedInvoiceEmails.clear();
                                isProvidedInvoiceRejected = true;
                              }
                            });
                          },
                          onToggleAllCompany: (add) {
                            setState(() {
                              if (add) {
                                // Use providedCompany data
                                selectedCompanyInvoiceEmails.addAll(
                                    (providedCompany.clientDetails?.emails
                                                ?.invoiceEmails ??
                                            [])
                                        .cast<EmailContact>());
                                isCompanyInvoiceRejected = false;
                              } else {
                                selectedCompanyInvoiceEmails.clear();
                                isCompanyInvoiceRejected = true;
                              }
                            });
                          },
                          onToggleSingleProvided: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedProvidedInvoiceEmails.add(email);
                                isProvidedInvoiceRejected = false;
                              } else {
                                selectedProvidedInvoiceEmails.remove(email);
                              }
                            });
                          },
                          onToggleSingleCompany: (email, selected) {
                            setState(() {
                              if (selected) {
                                selectedCompanyInvoiceEmails.add(email);
                                isCompanyInvoiceRejected = false;
                              } else {
                                selectedCompanyInvoiceEmails.remove(email);
                              }
                            });
                          },
                          isProvidedRejected: isProvidedInvoiceRejected,
                          isCompanyRejected: isCompanyInvoiceRejected,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),

                  Row(
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: () => Get.back(),
                          title: 'Cancel',
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                          onTap: _mergeSelectedData,
                          color: pinkColor,
                          title: 'Merge',
                        ),
                      ),
                    ],
                  )
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return CustomText(
      text: title,
      textColor: pinkColor,
      textSize: 12,
      fontWeight: FontWeight.w500,
    );
  }

  Widget _buildComparisonRow({
    required String label,
    required String providedData,
    required String companyData,
    required VoidCallback onAddProvided,
    required VoidCallback onAddCompany,
    required bool isProvidedSelected,
    required bool isCompanySelected,
    required VoidCallback onProvidedSelected,
    required VoidCallback onCompanySelected,
    required VoidCallback onProvidedRejected,
    required VoidCallback onCompanyRejected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w400,
        ),
        SizedBox(height: 0.5.h),
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: whiteColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Provided Data",
                          textColor: whiteColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                            onProvidedSelected,
                            isProvidedSelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isProvidedDataSelected = true;
                          //       isCompanyDataSelected = false;
                          //     });
                          //     onAddProvided();
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 4, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(
                          //         color: isProvidedDataSelected
                          //             ? Colors.green
                          //             : whiteColor,
                          //         width: isProvidedDataSelected ? 2 : 1,
                          //       ),
                          //       color: isProvidedDataSelected
                          //           ? Colors.green.withOpacity(0.2)
                          //           : Colors.transparent,
                          //     ),
                          //     child: Row(
                          //       children: [
                          //         InkWell(
                          //           child: Icon(
                          //             Icons.check_circle,
                          //             color: Colors.green,
                          //             size: 16,
                          //           ),
                          //         ),
                          //         SizedBox(width: 1.w),
                          //         CustomText(
                          //           text: "Add",
                          //           textColor: isProvidedDataSelected
                          //               ? Colors.green
                          //               : whiteColor,
                          //           textSize: 8,
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(
                            onProvidedRejected,
                            !isProvidedSelected && isCompanySelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isProvidedDataSelected = false;
                          //     });
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  CustomText(
                    text: providedData,
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                ],
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Company Data",
                          textColor: pinkColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                            onCompanySelected,
                            isCompanySelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isCompanyDataSelected = true;
                          //       isProvidedDataSelected = false;
                          //     });
                          //     onAddCompany();
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(
                          //         color: isCompanyDataSelected
                          //             ? pinkColor
                          //             : whiteColor,
                          //         width: isCompanyDataSelected ? 2 : 1,
                          //       ),
                          //       color: isCompanyDataSelected
                          //           ? pinkColor.withOpacity(0.2)
                          //           : Colors.transparent,
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: isCompanyDataSelected
                          //           ? pinkColor
                          //           : whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(
                            onCompanyRejected,
                            !isCompanySelected && isProvidedSelected,
                          ),
                          // InkWell(
                          //   onTap: () {
                          //     setState(() {
                          //       isCompanyDataSelected = false;
                          //     });
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  CustomText(
                    text: companyData,
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddButton(VoidCallback onTap, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.green : whiteColor,
            width: isSelected ? 2 : 1,
          ),
          color:
              isSelected ? Colors.green.withOpacity(0.2) : Colors.transparent,
        ),
        child: Row(
          children: [
            if (isSelected)
              InkWell(
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            if (isSelected) SizedBox(width: 1.w),
            CustomText(
              text: "Add",
              textColor: isSelected ? Colors.green : whiteColor,
              textSize: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectButton(VoidCallback onTap, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? Colors.red : whiteColor,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? Colors.red.withOpacity(0.2) : Colors.transparent,
        ),
        child: Row(
          children: [
            if (isSelected)
              InkWell(
                child: Icon(
                  Icons.cancel,
                  color: Colors.red,
                  size: 16,
                ),
              ),
            if (isSelected) SizedBox(width: 1.w),
            CustomText(
              text: "Reject",
              textColor: isSelected ? Colors.red : whiteColor,
              textSize: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailProfilesRow({
    required String label,
    required List<EmailContact> providedData,
    required List<EmailContact> companyEmails,
    required Set<dynamic> selectedProvidedEmails,
    required Set<dynamic> selectedCompanyEmails,
    required ValueChanged<bool> onToggleAllProvided,
    required ValueChanged<bool> onToggleAllCompany,
    required void Function(dynamic email, bool selected) onToggleSingleProvided,
    required void Function(dynamic email, bool selected) onToggleSingleCompany,
    required bool isProvidedRejected,
    required bool isCompanyRejected,
  }) {
    bool isFromEstimte = label == "Estimate Profiles:";
    bool isFromInvoice = label == "Invoice Profiles:";
    bool isFromBilling = label == "Deposit Invoice Profiles:";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w400,
        ),
        SizedBox(height: 0.5.h),
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: whiteColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Provided Data",
                          textColor: whiteColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                              () => onToggleAllProvided(true),
                              providedData.isNotEmpty &&
                                  selectedProvidedEmails.length ==
                                      providedData.length),
                          // InkWell(
                          //   onTap: () => onToggleAllProvided(true),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(() => onToggleAllProvided(false),
                              isProvidedRejected),
                          // InkWell(
                          //   onTap: () => onToggleAllProvided(false),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  // CustomText(
                  //   text: providedData,
                  //   textColor: dimGray,
                  //   textSize: 9,
                  // ),
                  if (providedData.isEmpty)
                    CustomText(
                      text: "No profiles added",
                      textColor: dimGray,
                      textSize: 9,
                    )
                  else
                    Wrap(
                      spacing: 1.w,
                      runSpacing: 0.5.h,
                      children: providedData.map((email) {
                        final bool isSelected =
                            selectedProvidedEmails.contains(email);
                        String emailName = '';
                        emailName = email.name ?? 'Unknown';

                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? greenColor.withOpacity(0.4)
                                : pinkColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: pinkColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onToggleSingleProvided(email, !isSelected);
                                },
                                onLongPressStart: (details) {
                                  showMenu(
                                    color: blackColor,
                                    context: Get.context!,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                          color: pinkColor, width: 1.5),
                                    ),
                                    position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        details.globalPosition.dx,
                                        details.globalPosition.dy),
                                    items: [
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Name:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: email.name ?? '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Phone:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: CustomWidgets.formatMobileNumber(
                                                    isFromEstimte
                                                        ? email.estimateMobile ??
                                                            ''
                                                        : isFromInvoice
                                                            ? email.invoiceMobile ??
                                                                ''
                                                            : email.depositInvoiceMobile ??
                                                                ''),
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Email:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: isFromEstimte
                                                    ? email.estimateEmail ?? ''
                                                    : isFromInvoice
                                                        ? email.invoiceEmail ??
                                                            ''
                                                        : email.depositInvoiceEmail ??
                                                            '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: CustomText(
                                  text: emailName,
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ),
                              // SizedBox(width: 1.w),
                              // if (!isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleProvided(
                              //         email, true), // Select
                              //     child: Icon(
                              //       Icons.check_circle,
                              //       color: Colors.green,
                              //       size: 18,
                              //     ),
                              //   ),
                              // if (isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleProvided(
                              //         email, false), // Deselect
                              //     child: Icon(
                              //       Icons.cancel,
                              //       color: Colors.red,
                              //       size: 18,
                              //     ),
                              //   ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomText(
                          text: "Company Data",
                          textColor: pinkColor,
                          textSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          _buildAddButton(
                              () => onToggleAllCompany(true),
                              companyEmails.isNotEmpty &&
                                  selectedCompanyEmails.length ==
                                      companyEmails.length),
                          // InkWell(
                          //   onTap: () => onToggleAllCompany(true),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Add",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                          SizedBox(width: 1.w),
                          _buildRejectButton(() => onToggleAllCompany(false),
                              isCompanyRejected),
                          // InkWell(
                          //   onTap: () => onToggleAllCompany(false),
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 6, vertical: 2),
                          //     decoration: BoxDecoration(
                          //       borderRadius: BorderRadius.circular(4),
                          //       border: Border.all(color: whiteColor),
                          //     ),
                          //     child: CustomText(
                          //       text: "Reject",
                          //       textColor: whiteColor,
                          //       textSize: 8,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  if (companyEmails.isEmpty)
                    CustomText(
                      text: "No profiles added",
                      textColor: dimGray,
                      textSize: 9,
                    )
                  else
                    Wrap(
                      spacing: 1.w,
                      runSpacing: 0.5.h,
                      children: companyEmails.map((email) {
                        final bool isSelected =
                            selectedCompanyEmails.contains(email);
                        String emailName = '';
                        emailName = email.name ?? 'Unknown';

                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? greenColor.withOpacity(0.4)
                                : pinkColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: pinkColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  onToggleSingleCompany(email, !isSelected);
                                },
                                onLongPressStart: (details) {
                                  showMenu(
                                    color: blackColor,
                                    context: Get.context!,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: const BorderSide(
                                          color: pinkColor, width: 1.5),
                                    ),
                                    position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        details.globalPosition.dx,
                                        details.globalPosition.dy),
                                    items: [
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Name:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: email.name ?? '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Phone:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: CustomWidgets.formatMobileNumber(
                                                    isFromEstimte
                                                        ? email.estimateMobile ??
                                                            ''
                                                        : isFromInvoice
                                                            ? email.invoiceMobile ??
                                                                ''
                                                            : email.depositInvoiceMobile ??
                                                                ''),
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        height: 0,
                                        enabled: false,
                                        child: ListTile(
                                          horizontalTitleGap: 0,
                                          minTileHeight: 0,
                                          title: Row(
                                            children: [
                                              CustomText(
                                                text: "Email:",
                                                textSize: 10,
                                                textColor: pinkColor,
                                              ),
                                              SizedBox(width: 2.w),
                                              CustomText(
                                                text: isFromEstimte
                                                    ? email.estimateEmail ?? ''
                                                    : isFromInvoice
                                                        ? email.invoiceEmail ??
                                                            ''
                                                        : email.depositInvoiceEmail ??
                                                            '',
                                                textSize: 10,
                                                textColor: whiteColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                child: CustomText(
                                  text: emailName,
                                  textColor: whiteColor,
                                  textSize: 9,
                                ),
                              ),
                              // SizedBox(width: 1.w),
                              // if (!isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleCompany(
                              //         email, true), // Select
                              //     child: Icon(
                              //       Icons.check_circle,
                              //       color: Colors.green,
                              //       size: 16,
                              //     ),
                              //   ),
                              // if (isSelected)
                              //   InkWell(
                              //     onTap: () => onToggleSingleCompany(
                              //         email, false), // Deselect
                              //     child: Icon(
                              //       Icons.cancel,
                              //       color: Colors.red,
                              //       size: 16,
                              //     ),
                              //   ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
