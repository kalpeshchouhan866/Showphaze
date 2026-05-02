import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/widgets/client_billing_address_widget.dart';
import 'package:showphaze/widgets/client_company_detail_widget.dart';
import 'package:showphaze/widgets/client_personal_details_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/admin_model/admin_user.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/client/api_url.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';

class EditClientCompareBillingDialog extends StatefulWidget {
  final UserData? selectedClient;
  final Function? onSuccess;
  const EditClientCompareBillingDialog({
    super.key,
    this.selectedClient,
    this.onSuccess,
  });

  @override
  State<EditClientCompareBillingDialog> createState() =>
      _EditClientCompareBillingDialogState();
}

class _EditClientCompareBillingDialogState
    extends State<EditClientCompareBillingDialog> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final TextEditingController billingFullNameController =
      TextEditingController();
  final TextEditingController billingEmailController = TextEditingController();
  final TextEditingController billingPhoneController = TextEditingController();
  // final TextEditingController coiAddressController = TextEditingController();
  final bool selectExistingCompany = false;
  bool useSameAddressForCOI = true;
  final AdminClientAddController controller =
      Get.put(AdminClientAddController());
  // List<Map<String, String>> estimateProfiles = [];
  // List<Map<String, String>> depositInvoiceProfiles = [];
  // List<Map<String, String>> invoiceProfiles = [];
  String selectedProfileType = "";

  @override
  void initState() {
    if (widget.selectedClient != null) {
      firstNameController.text = widget.selectedClient!.firstName ?? "";
      lastNameController.text = widget.selectedClient!.lastName ?? "";
      phoneController.text =
          CustomWidgets.formatMobileNumber(widget.selectedClient!.mobile ?? "");
      emailController.text = widget.selectedClient!.email ?? "";
      controller.companyController.value.text =
          widget.selectedClient!.businessProfileId?.companyName ?? "";
      controller.companyAddressController.value.text = widget.selectedClient!
              .businessProfileId?.clientDetails?.companyAddress ??
          "";
      controller.coiAddressController.value.text =
          widget.selectedClient!.businessProfileId?.clientDetails?.cOIAddress ??
              "";
      useSameAddressForCOI =
          widget.selectedClient!.businessProfileId?.isSameAddress ?? true;
      selectedProfileType = (widget.selectedClient?.isBusinessProfile ?? false)
          ? "Primary Contact"
          : "Representative Profile";
      controller.estimateProfiles.value = widget.selectedClient!
              .businessProfileId?.clientDetails?.emails?.estimateEmails
              ?.map((e) => {
                    "email": e.estimateEmail ?? "",
                    "phone": e.estimateMobile ?? "",
                    "name": e.name ?? "",
                  })
              .toList() ??
          [];
      controller.depositInvoiceProfiles.value = widget.selectedClient!
              .businessProfileId?.clientDetails?.emails?.depositInvoiceEmails
              ?.map((e) => {
                    "email": e.depositInvoiceEmail ?? "",
                    "name": e.name ?? "",
                    "phone": e.depositInvoiceMobile ?? "",
                  })
              .toList() ??
          [];
      controller.invoiceProfiles.value = widget.selectedClient!
              .businessProfileId?.clientDetails?.emails?.invoiceEmails
              ?.map((e) => {
                    "email": e.invoiceEmail ?? "",
                    "name": e.name ?? "",
                    "phone": e.invoiceMobile ?? "",
                  })
              .toList() ??
          [];
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CustomText(
                text: "Edit Client",
                textSize: 14,
                fontWeight: FontWeight.w600,
                textColor: whiteColor,
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            ClientPersonalDetailsWidget(
              firstNameController: firstNameController,
              lastNameController: lastNameController,
              phoneController: phoneController,
              emailController: emailController,
              selectedProfileType: selectedProfileType,
              onProfileTypeChanged: (String newProfileType) {
                setState(() {
                  selectedProfileType = newProfileType;
                });
              },
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Obx(
              () => ClientCompanyDetailWidget(
                companyController: controller.companyController.value,
                companyAddressController:
                    controller.companyAddressController.value,
                selectedProfileType: selectedProfileType,
                selectExistingCompany: selectExistingCompany,
                useSameAddressForCOI: useSameAddressForCOI,
                coiAddressController: controller.coiAddressController.value,
                isCompareBilling: true,
                selectedClient: widget.selectedClient,
              ),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Obx(
              () => ClientBillingAddressWidget(
                  estimateProfiles: controller.estimateProfiles.toList(),
                  depositInvoiceProfiles:
                      controller.depositInvoiceProfiles.toList(),
                  invoiceProfiles: controller.invoiceProfiles.toList(),
                  coiAddressController: controller.coiAddressController.value,
                  billingFullNameController: billingFullNameController,
                  billingEmailController: billingEmailController,
                  billingPhoneController: billingPhoneController),
            ),
            SizedBox(
              height: 1.5.h,
            ),
            Row(
              children: [
                Expanded(
                  child: CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                    },
                    title: "Close",
                  ),
                ),
                SizedBox(
                  width: 2.w,
                ),
                Expanded(
                    child: CustomButton(
                        onTap: () {
                          hitUpdateClientApi();
                        },
                        color: pinkColor,
                        title: "Submit"))
              ],
            )
          ],
        ),
      ),
    );
  }

  hitUpdateClientApi() async {
    if (firstNameController.text.trim().isEmpty) {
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
    if (phoneController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return;
    }

    if (phoneController.text.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return;
    }

    UserModel userModel = Get.find<Storage>().restoreUserData();

    // Build emails object for billing information with formatted phone numbers
    Map<String, dynamic> buildEmailsObject() {
      return {
        "estimateEmails": controller.estimateProfiles.map((profile) {
          return {
            "name": profile['name'],
            "estimateEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "estimateMobile":
                (profile['phone'] ?? "").replaceAll("-", "").trim(),
          };
        }).toList(),
        "invoiceEmails": controller.invoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "invoiceEmail": CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "invoiceMobile":
                (profile['phone'] ?? "").replaceAll("-", "").trim(),
          };
        }).toList(),
        "depositInvoiceEmails":
            controller.depositInvoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "depositInvoiceEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "depositInvoiceMobile":
                (profile['phone'] ?? "").replaceAll("-", "").trim(),
          };
        }).toList(),
      };
    }

    // Build clientDetails emails object with unformatted phone numbers
    Map<String, dynamic> buildClientDetailsEmailsObject() {
      return {
        "estimateEmails": controller.estimateProfiles.map((profile) {
          return {
            "name": profile['name'],
            "estimateEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "estimateMobile":
                profile['phone']?.replaceAll('-', '').trim(), // Remove dashes
          };
        }).toList(),
        "invoiceEmails": controller.invoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "invoiceEmail": CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "invoiceMobile":
                profile['phone']?.replaceAll('-', '').trim(), // Remove dashes
          };
        }).toList(),
        "depositInvoiceEmails":
            controller.depositInvoiceProfiles.map((profile) {
          return {
            "name": profile['name'],
            "depositInvoiceEmail":
                CustomWidgets.sanitizeEmail(profile['email'] ?? ''),
            "depositInvoiceMobile":
                profile['phone']?.replaceAll('-', '').trim(), // Remove dashes
          };
        }).toList(),
      };
    }

    // Determine COI address
    String coiAddress = useSameAddressForCOI
        ? ""
        : controller.coiAddressController.value.text.trim();

    var map = {
      "firstName": firstNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "email": CustomWidgets.sanitizeEmail(emailController.text),
      "mobile": phoneController.text.trim().replaceAll('-', ''),
      "isBusinessProfile": selectedProfileType == "Primary Contact",
      "existingBusinessProfileId":
          widget.selectedClient?.businessProfileId?.sId,
      "companyName": controller.companyController.value.text.trim(),
      "isSameAddress": useSameAddressForCOI,
      "companyAddress": controller.companyAddressController.value.text.trim(),
      "COIAddress": coiAddress,
      "emails": buildEmailsObject(),
      "forceAdd": false,
      "clientDetails": {
        "emails": buildClientDetailsEmailsObject(),
        "companyAddress": controller.companyAddressController.value.text.trim(),
        "COIAddress": coiAddress,
      },
      "createdBy": userModel.id,
    };

    CustomWidgets.showLoader();
    final dioClient = DioClient();

    await dioClient
        .put("${ApiUrls.updateClientV4}/${widget.selectedClient?.sId}", map)
        .then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          Get.back();
          widget.onSuccess?.call();
          // Get.put(SubmitUserAdmin())
          //     .hitGetClientsUser(Id: widget.selectedClient?.sId.toString());
          // Get.put(SubmitUserAdmin()).hitGetAllClientApi();
          // CustomWidgets.successSnackBar(
          //     content: response.message ?? "Client updated successfully");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    }).catchError((error) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to update client: $error");
    });
  }
}

void showEditClientCompareBillingDialog(
    UserData? selectedClient, Function onSuccess) {
  showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            content: EditClientCompareBillingDialog(
                selectedClient: selectedClient, onSuccess: onSuccess),
          )).then((e) {
    Get.put(AdminClientAddController()).selectedCompany.value =
        BusinessProfile();
  });
}
