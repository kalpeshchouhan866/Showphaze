import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/ui/admin/users/admin_client_create_dialog.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ClientsDetailsScreen extends StatefulWidget {
  const ClientsDetailsScreen({super.key});

  @override
  State<ClientsDetailsScreen> createState() => _ClientsDetailsScreenState();
}

class _ClientsDetailsScreenState extends State<ClientsDetailsScreen> {
  final submittedUserAdminController = Get.put(SubmitUserAdmin());

  UserData modelId = UserData();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyController = TextEditingController();

  @override
  void initState() {
    modelId = Get.arguments;
    submittedUserAdminController.hitGetClientsUser(Id: modelId.sId);
    super.initState();
  }

  @override
  void dispose() {
    submittedUserAdminController.getAllClientsModel.value = UserData();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() {
        UserData userData =
            submittedUserAdminController.getAllClientsModel.value;
        return CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: CustomText(
                            text: (userData.firstName == '')
                                ? (userData.companyName == '')
                                    ? "N/A"
                                    : userData.companyName ?? ""
                                : "${userData.firstName ?? ""} ${userData.lastName ?? ""}",
                            textAlign: TextAlign.start,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: isTab() ? 5.sp : 12.sp,
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                showAddClientsDialog(userData: userData);
                                // _showEditDialog(userData);
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_edit_admin.png"),
                                height: 4.25.h,
                              ),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            InkWell(
                              onTap: () {
                                CustomAlertDialog.showAlertDialog(
                                    onTap: () {
                                      Get.back();
                                      hitDeleteUserInfoApi();
                                    },
                                    title: "Delete Client",
                                    subTitle:
                                        "Are you sure you want to delete this client?");
                              },
                              child: Image(
                                image: const AssetImage(
                                    "assets/images/ic_delete_admin.png"),
                                height: 4.2.h,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Email: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: userData.email ?? "N/A",
                                    textColor: whiteColor,
                                    textSize: 9,
                                    overflow: TextOverflow
                                        .visible, // Ensure text is visible
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Phone: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: CustomWidgets.formatMobileNumber(
                                        userData.mobile ?? ""),
                                    textColor: whiteColor,
                                    textSize: 9,
                                    overflow: TextOverflow
                                        .visible, // Ensure text is visible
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
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Date Added: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: CustomWidgets
                                        .formattedStringDateTimeWithFormatIOS(
                                      userData.createdAt ?? "",
                                      "E MM/dd/yyyy",
                                    ),
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Status: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: userData.isActive ?? false
                                        ? "Active"
                                        : "Inactive",
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                  Transform.scale(
                                    scale: 0.80,
                                    child: CustomSwitch(
                                      isActive: userData.isActive ?? false,
                                      onChanged: (value) {
                                        CustomAlertDialog.showAlertDialog(
                                            onTap: () async {
                                              var newValue =
                                                  userData.isActive == false
                                                      ? true
                                                      : false;

                                              Get.back();
                                              CustomWidgets.showLoader();
                                              await DioClient().patch(
                                                  "${ApiUrls.updateClientIsActive}/${userData.sId}",
                                                  {
                                                    "isActive": newValue
                                                  }).then((value) async {
                                                Get.back();
                                                if (value != null &&
                                                    value.statusCode == 200) {
                                                  var response = SingleResponse<
                                                      UserData>.fromJson(
                                                    value.data,
                                                    (json) => UserData.fromJson(
                                                        value.data),
                                                  );
                                                  if (response.success ??
                                                      false) {
                                                    CustomWidgets
                                                        .successSnackBar(
                                                            content: response
                                                                .message
                                                                .toString());
                                                    setState(() {
                                                      userData.isActive =
                                                          newValue;
                                                    });
                                                    submittedUserAdminController
                                                        .hitGetAllClientApi();
                                                    // submittedUserAdminController
                                                    //     .hitGetAllClientApi();
                                                  } else {
                                                    CustomWidgets.errorSnackBar(
                                                        content: response
                                                            .message
                                                            .toString());
                                                  }
                                                } else {
                                                  CustomWidgets.errorSnackBar(
                                                      content: value!
                                                          .statusMessage!);
                                                }
                                              });
                                            },
                                            btnText: "Proceed",
                                            title: "Alert",
                                            subTitle:
                                                "Are you sure you want to ${(userData.isActive ?? false) ? 'inactive' : 'active'} ${userData.firstName} ${userData.lastName}?");
                                      },
                                    ),
                                  ),
                                  // Transform.scale(
                                  //   scale: 0.70,
                                  //   child: Switch(
                                  //     value: userData.isActive ?? false,
                                  //     onChanged: (value) {
                                  //       setState(() {
                                  //         var value = userData.isActive == false
                                  //             ? true
                                  //             : false;
                                  //         hitUpdateAdminUserIsActiveApi(
                                  //             value: value);
                                  //       });
                                  //     },
                                  //     activeColor: pinkColor,
                                  //     activeTrackColor: whiteColor,
                                  //     inactiveThumbColor: Colors.grey,
                                  //     inactiveTrackColor: Colors.white,
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // SizedBox(height: 1.h),
                        Divider(
                          color: pinkColor,
                          height: 20,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Company Name: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: userData.companyName ?? "",
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    text: "Company Address: ",
                                    textColor: pinkColor,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: userData.businessProfileId
                                            ?.clientDetails?.companyAddress ??
                                        "",
                                    textColor: whiteColor,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if (userData
                                .businessProfileId?.clientDetails?.cOIAddress !=
                            null)
                          SizedBox(height: 1.h),
                        if (userData
                                .businessProfileId?.clientDetails?.cOIAddress !=
                            null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const CustomText(
                                text: "COI Address: ",
                                textColor: pinkColor,
                                textSize: 9,
                              ),
                              CustomText(
                                text: userData.businessProfileId?.clientDetails
                                        ?.cOIAddress ??
                                    "",
                                textColor: whiteColor,
                                textSize: 9,
                              ),
                            ],
                          ),
                        Divider(
                          color: pinkColor,
                          height: 20,
                        ),

                        Row(
                          children: [
                            CustomText(
                              text: "Approve client:",
                              textAlign: TextAlign.end,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w300,
                              textSize: isTab() ? 10 : 9,
                            ),
                            SizedBox(width: 1.w),
                            Transform.scale(
                              scale: 0.80,
                              child: CustomSwitch(
                                isActive: userData.isApproved ?? false,
                                onChanged: (value) {
                                  CustomAlertDialog.showAlertDialog(
                                      onTap: () async {
                                        var newValue =
                                            userData.isApproved == false
                                                ? true
                                                : false;
                                        Get.back();
                                        CustomWidgets.showLoader();
                                        await DioClient().put(
                                            "${ApiUrls.approveClient}?id=${userData.sId}",
                                            {}).then((value) async {
                                          Get.back();
                                          if (value != null &&
                                              value.statusCode == 200) {
                                            var response = SingleResponse<
                                                UserData>.fromJson(
                                              value.data,
                                              (json) =>
                                                  UserData.fromJson(value.data),
                                            );
                                            if (response.success ?? false) {
                                              CustomWidgets.successSnackBar(
                                                  content: response.message
                                                      .toString());
                                              setState(() {
                                                userData.isApproved = newValue;
                                              });
                                              submittedUserAdminController
                                                  .hitGetAllClientApi();
                                              // submittedUserAdminController
                                              //     .hitGetAdminUser(
                                              //         Id: userData.sId.toString());
                                            } else {
                                              CustomWidgets.errorSnackBar(
                                                  content: response.message
                                                      .toString());
                                            }
                                          } else {
                                            CustomWidgets.errorSnackBar(
                                                content: value!.statusMessage!);
                                          }
                                        });
                                      },
                                      btnText: "Proceed",
                                      title: "Alert",
                                      subTitle:
                                          "Are you sure you want to approve ${userData.firstName} ${userData.lastName}?");
                                },
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Tooltip(
                              decoration: BoxDecoration(
                                color: blackColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              triggerMode: TooltipTriggerMode.tap,
                              message: userData.approvedBy?.userId == null ||
                                      (userData.approvedBy?.userId != null &&
                                          userData.approvedBy!.userId!.isEmpty)
                                  ? "No data"
                                  : "Approved by: ${userData.approvedBy?.name ?? "N/A"}",
                              child: const Icon(Icons.info, color: whiteColor),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  // Billing Information Section
                  if (userData.businessProfileId != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Billing Information",
                            textColor: pinkColor,
                            textSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          const Divider(
                            color: pinkColor,
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CustomText(
                                      text: "Estimate Profiles: ",
                                      textColor: pinkColor,
                                      textSize: 9,
                                    ),
                                    SizedBox(height: 5),
                                    _buildProfileChip(
                                        emails: userData
                                                .businessProfileId!
                                                .clientDetails
                                                ?.emails
                                                ?.estimateEmails ??
                                            [],
                                        cameFrom: "estimate"),
                                    // Wrap(
                                    //   spacing: 8,
                                    //   runSpacing: 8,
                                    //   children: (userData
                                    //               .businessProfileId!
                                    //               .clientDetails
                                    //               ?.emails
                                    //               ?.estimateEmails ??
                                    //           [])
                                    //       .asMap()
                                    //       .entries
                                    //       .map((entry) {
                                    //     EmailContact profile = entry.value;
                                    //     return Container(
                                    //       padding: EdgeInsets.symmetric(
                                    //           horizontal: 8, vertical: 4),
                                    //       decoration: BoxDecoration(
                                    //         color: pinkColor,
                                    //         borderRadius:
                                    //             BorderRadius.circular(6),
                                    //         border: Border.all(color: pinkColor),
                                    //       ),
                                    //       child: Row(
                                    //         mainAxisSize: MainAxisSize.min,
                                    //         children: [
                                    //           CustomText(
                                    //             text: profile.name ?? '',
                                    //             textColor: whiteColor,
                                    //             textSize: 10,
                                    //           ),
                                    //           // SizedBox(width: 6),
                                    //           // InkWell(
                                    //           //   onTap: () => onRemove(index),
                                    //           //   child: Icon(
                                    //           //     Icons.close,
                                    //           //     color: whiteColor,
                                    //           //     size: 16,
                                    //           //   ),
                                    //           // ),
                                    //         ],
                                    //       ),
                                    //     );
                                    //   }).toList(),
                                    // )
                                    // CustomText(
                                    //   text: userData
                                    //           .businessProfileId?.companyName ??
                                    //       "N/A",
                                    //   textColor: whiteColor,
                                    //   textSize: 9,
                                    //   overflow: TextOverflow.visible,
                                    // ),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CustomText(
                                      text: "Deposit Invoice Profiles: ",
                                      textColor: pinkColor,
                                      textSize: 9,
                                    ),
                                    SizedBox(height: 5),
                                    _buildProfileChip(
                                        emails: userData
                                                .businessProfileId!
                                                .clientDetails
                                                ?.emails
                                                ?.depositInvoiceEmails ??
                                            [],
                                        cameFrom: "depositInvoice"),
                                    // Wrap(
                                    //   spacing: 8,
                                    //   runSpacing: 8,
                                    //   children: (userData
                                    //               .businessProfileId!
                                    //               .clientDetails
                                    //               ?.emails
                                    //               ?.depositInvoiceEmails ??
                                    //           [])
                                    //       .asMap()
                                    //       .entries
                                    //       .map((entry) {
                                    //     EmailContact profile = entry.value;
                                    //     return Container(
                                    //       padding: EdgeInsets.symmetric(
                                    //           horizontal: 8, vertical: 4),
                                    //       decoration: BoxDecoration(
                                    //         color: pinkColor,
                                    //         borderRadius:
                                    //             BorderRadius.circular(6),
                                    //         border: Border.all(color: pinkColor),
                                    //       ),
                                    //       child: Row(
                                    //         mainAxisSize: MainAxisSize.min,
                                    //         children: [
                                    //           CustomText(
                                    //             text: profile.name ?? '',
                                    //             textColor: whiteColor,
                                    //             textSize: 10,
                                    //           ),
                                    //           // SizedBox(width: 6),
                                    //           // InkWell(
                                    //           //   onTap: () => onRemove(index),
                                    //           //   child: Icon(
                                    //           //     Icons.close,
                                    //           //     color: whiteColor,
                                    //           //     size: 16,
                                    //           //   ),
                                    //           // ),
                                    //         ],
                                    //       ),
                                    //     );
                                    //   }).toList(),
                                    // )
                                    // CustomText(
                                    //   text: userData.businessProfileId
                                    //           ?.companyAddress ??
                                    //       userData.businessProfileId
                                    //           ?.clientDetails?.companyAddress ??
                                    //       "N/A",
                                    //   textColor: whiteColor,
                                    //   textSize: 9,
                                    //   overflow: TextOverflow.visible,
                                    // ),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const CustomText(
                                      text: "Invoice Profiles: ",
                                      textColor: pinkColor,
                                      textSize: 9,
                                    ),
                                    SizedBox(height: 5),
                                    _buildProfileChip(
                                        emails: userData
                                                .businessProfileId!
                                                .clientDetails
                                                ?.emails
                                                ?.invoiceEmails ??
                                            [],
                                        cameFrom: "invoice")
                                    // Wrap(
                                    //   spacing: 8,
                                    //   runSpacing: 8,
                                    //   children: (userData
                                    //               .businessProfileId!
                                    //               .clientDetails
                                    //               ?.emails
                                    //               ?.invoiceEmails ??
                                    //           [])
                                    //       .asMap()
                                    //       .entries
                                    //       .map((entry) {
                                    //     EmailContact profile = entry.value;
                                    //     return Container(
                                    //       padding: EdgeInsets.symmetric(
                                    //           horizontal: 8, vertical: 4),
                                    //       decoration: BoxDecoration(
                                    //         color: pinkColor,
                                    //         borderRadius:
                                    //             BorderRadius.circular(6),
                                    //         border: Border.all(color: pinkColor),
                                    //       ),
                                    //       child: Row(
                                    //         mainAxisSize: MainAxisSize.min,
                                    //         children: [
                                    //           CustomText(
                                    //             text: profile.name ?? '',
                                    //             textColor: whiteColor,
                                    //             textSize: 10,
                                    //           ),
                                    //           // SizedBox(width: 6),
                                    //           // InkWell(
                                    //           //   onTap: () => onRemove(index),
                                    //           //   child: Icon(
                                    //           //     Icons.close,
                                    //           //     color: whiteColor,
                                    //           //     size: 16,
                                    //           //   ),
                                    //           // ),
                                    //         ],
                                    //       ),
                                    //     );
                                    //   }).toList(),
                                    // ),
                                    // CustomText(
                                    //   text: userData
                                    //           .businessProfileId?.cOIAddress ??
                                    //       userData.businessProfileId
                                    //           ?.clientDetails?.cOIAddress ??
                                    //       "N/A",
                                    //   textColor: whiteColor,
                                    //   textSize: 9,
                                    //   overflow: TextOverflow.visible,
                                    // ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProfileChip(
      {required List<EmailContact> emails, required String cameFrom}) {
    bool isInvoice = cameFrom == "invoice";
    bool isDepositInvoice = cameFrom == "depositInvoice";
    bool isEstimate = cameFrom == "estimate";

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: emails.asMap().entries.map((entry) {
        EmailContact profile = entry.value;
        return InkWell(
          onTapDown: (details) {
            showMenu(
              color: blackColor,
              context: Get.context!,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: pinkColor, width: 1.5),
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
                          text: profile.name ?? '',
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
                          text: isEstimate
                              ? profile.estimateMobile ?? ''
                              : isInvoice
                                  ? profile.invoiceMobile ?? ''
                                  : isDepositInvoice
                                      ? profile.depositInvoiceMobile ?? ''
                                      : '',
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
                          text: isEstimate
                              ? profile.estimateEmail ?? ''
                              : isInvoice
                                  ? profile.invoiceEmail ?? ''
                                  : isDepositInvoice
                                      ? profile.depositInvoiceEmail ?? ''
                                      : '',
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
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: pinkColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: profile.name ?? '',
                  textColor: whiteColor,
                  textSize: 10,
                ),
                // SizedBox(width: 6),
                // InkWell(
                //   onTap: () => onRemove(index),
                //   child: Icon(
                //     Icons.close,
                //     color: whiteColor,
                //     size: 16,
                //   ),
                // ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  hitDeleteUserInfoApi() async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.deleteClient}/${modelId.sId}",
      {},
    ).then((value) {
      CustomWidgets.hideLoader();

      if (value != null) {
        var response = SingleResponse<UserData>.fromJson(
          value.data,
          (json) => UserData.fromJson(value.data),
        );
        if (response.success ?? false) {
          Get.back();

          CustomWidgets.successSnackBar(content: response.message.toString());
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            submittedUserAdminController.hitGetAllClientApi();
            Get.back();
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      } else {
        CustomWidgets.errorSnackBar(content: value!.statusMessage!);
      }
    });
  }

  hitUpdateAdminUserIsActiveApi({value}) async {
    CustomWidgets.showLoader();
    await DioClient().patch(
      "${ApiUrls.updateAdminIsActive}/${modelId.sId}",
      {"isActive": value},
    ).then((value) {
      Get.back();
      submittedUserAdminController.hitGetAdminUser(Id: modelId.sId.toString());
    });
  }
}
