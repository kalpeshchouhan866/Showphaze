import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';
import 'package:showphaze/app_flavor.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_event_rate_list_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminEventRateListDetailScreen extends StatefulWidget {
  const AdminEventRateListDetailScreen({super.key});

  @override
  State<AdminEventRateListDetailScreen> createState() =>
      _AdminEventRateListDetailScreenState();
}

class _AdminEventRateListDetailScreenState
    extends State<AdminEventRateListDetailScreen>
    with SingleTickerProviderStateMixin {
  List<int>? pdfBytes;
  PdfController? pdfController;
  bool isLoading = true;
  String? errorMessage;
  Map<String, dynamic>? arguments;
  String fileName = "Rate-List";
  final AdminEventRateListController controller =
      Get.put(AdminEventRateListController());
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    Future.delayed(Duration.zero, () {
      arguments = Get.arguments as Map<String, dynamic>?;
      if (arguments != null) {
        fileName = arguments!['fileName'] ?? "Rate-List";
        arguments!.remove('fileName'); // Remove fileName from API payload
        fetchPDF();
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "No data provided";
        });
      }
      controller.fetchNewRateListWithClientDetails(
        isMaster: arguments!['isMaster'] ?? false,
        clientId: arguments!['clientId'] ?? '',
        id: arguments!['id'] ?? '',
      );
    });
  }

  Future<void> fetchPDF() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      CustomWidgets.showLoader();
      final bytes = await ApiService.fetchRateListPDF(
        additionalData: arguments!,
      );
      CustomWidgets.hideLoader();

      if (bytes != null) {
        // Create PDF controller from bytes
        setState(() {
          pdfBytes = bytes;
          pdfController = PdfController(
            document: PdfDocument.openData(Uint8List.fromList(bytes)),
          );
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "Failed to load PDF";
        });
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      setState(() {
        isLoading = false;
        errorMessage = "Failed to load PDF: ${e.toString()}";
      });
    }
  }

  Future<void> downloadPDF({Map<String, dynamic>? visibility}) async {
    if (pdfBytes == null) return;

    try {
      await ApiService.savePDFToDevice(
        pdfBytes: pdfBytes!,
        fileName: fileName,
      );
    } catch (e) {
      CustomWidgets.errorSnackBar(
        content: "Failed to save PDF: ${e.toString()}",
      );
    }
  }

  void showDownloadOptionsDialog() {
    // Observable variables for column visibility
    final RxBool showClientRate = true.obs;
    final RxBool showTechRate = true.obs;
    final RxBool showProfit = true.obs;
    final RxBool showPayrollCost = true.obs;
    final RxBool showAbvr = true.obs;
    final RxBool showDescription = false.obs;
    final RxBool showIntegrationRate = true.obs;
    final RxBool showIntegrationRates = true.obs;
    final RxBool showClientDefaultRate = true.obs;

    // client copy
    final RxBool tier3 = true.obs;
    final RxBool tier2 = true.obs;
    final RxBool tier1 = true.obs;
    final RxBool premiumTier = true.obs;

    showIntegrationRates.value =
        controller.rateListWithClient.first.includeIntegrationRate ?? false;
    showClientDefaultRate.value =
        controller.rateListWithClient.first.isDefaultRateVisibleToClient ??
            false;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
          contentPadding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          content: Container(
            width: 92.w,
            constraints: BoxConstraints(maxHeight: 70.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: blackColor,
              border: Border.all(color: pinkColor, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: pinkColor, width: 1),
                    ),
                  ),
                  child: const CustomText(
                    text: "Download Options",
                    textColor: whiteColor,
                    textSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Scrollable content
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(4.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Admin Copy Section
                        // const CustomText(
                        //   text: "Admin Copy",
                        //   textColor: whiteColor,
                        //   textSize: 16,
                        //   fontWeight: FontWeight.w600,
                        // ),
                        Container(
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor, width: 2),
                              borderRadius: BorderRadius.circular(5)),
                          child: TabBar(
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelStyle: TextStyle(
                                fontSize: isTab() ? 8.sp : 10.sp,
                                fontWeight: FontWeight.w500,
                                fontFamily: "Kanit"),
                            dividerColor: Colors.transparent,
                            indicator: const BoxDecoration(
                              color: pinkColor,
                            ),
                            labelColor: whiteColor,
                            unselectedLabelColor: whiteColor,
                            controller: tabController,
                            tabs: const [
                              Tab(text: "Admin Copy"),
                              Tab(text: "Client Copy"),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.5.h),

                        SizedBox(
                          height: 50.h, // Provide bounded height for TabBarView
                          child:
                              TabBarView(controller: tabController, children: [
                            Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(3.w),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.orange.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.orange,
                                          size: 20,
                                        ),
                                        SizedBox(width: 2.w),
                                        Expanded(
                                          child: CustomText(
                                            text:
                                                "The layout has reached A4 size. Adding more columns will require switching to an A3 page format.",
                                            textColor: Colors.orange,
                                            textSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 2.h),

                                  // Select columns text
                                  const CustomText(
                                    text: "Select columns to include in pdf:",
                                    textColor: whiteColor,
                                    textSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  SizedBox(height: 1.5.h),

                                  // Column checkboxes - Row 1
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Client Rate",
                                              isSelected: showClientRate.value,
                                              onChanged: (value) {
                                                showClientRate.value =
                                                    value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Tech Rate",
                                              isSelected: showTechRate.value,
                                              onChanged: (value) {
                                                showTechRate.value =
                                                    value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.h),

                                  // Column checkboxes - Row 2
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Profit",
                                              isSelected: showProfit.value,
                                              onChanged: (value) {
                                                showProfit.value =
                                                    value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Payroll Cost",
                                              isSelected: showPayrollCost.value,
                                              onChanged: (value) {
                                                showPayrollCost.value =
                                                    value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.h),

                                  // Column checkboxes - Row 3
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Abbreviation",
                                              isSelected: showAbvr.value,
                                              onChanged: (value) {
                                                showAbvr.value = value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Obx(() => _buildCheckboxItem(
                                              label: "Role Description",
                                              isSelected: showDescription.value,
                                              onChanged: (value) {
                                                showDescription.value =
                                                    value ?? false;
                                              },
                                              onTapDown: (details) {},
                                            )),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),

                                  // Include Integration Rate Sheet
                                  Obx(() => _buildCheckboxItem(
                                        label: "Include Integration Rate Sheet",
                                        isSelected: showIntegrationRate.value,
                                        onChanged: (value) {
                                          showIntegrationRate.value =
                                              value ?? false;
                                        },
                                        onTapDown: (details) {},
                                      )),
                                ]),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Select tiers to show",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                SizedBox(height: 1.5.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Obx(() => _buildCheckboxItem(
                                            label: "Tier 3",
                                            isSelected: tier3.value,
                                            onChanged: (value) {
                                              tier3.value = value ?? false;
                                            },
                                            onTapDown: (details) {},
                                          )),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Obx(() => _buildCheckboxItem(
                                            label: "Tier 2",
                                            isSelected: tier2.value,
                                            onChanged: (value) {
                                              tier2.value = value ?? false;
                                            },
                                            onTapDown: (details) {},
                                          )),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 1.h),

                                // Column checkboxes - Row 3
                                Row(
                                  children: [
                                    Expanded(
                                      child: Obx(() => _buildCheckboxItem(
                                            label: "Tier 1",
                                            isSelected: tier1.value,
                                            onChanged: (value) {
                                              tier1.value = value ?? false;
                                            },
                                            onTapDown: (details) {},
                                          )),
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Obx(() => _buildCheckboxItem(
                                            label: "Premium Tier",
                                            isSelected: premiumTier.value,
                                            onChanged: (value) {
                                              premiumTier.value =
                                                  value ?? false;
                                            },
                                            onTapDown: (details) {},
                                          )),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                Row(
                                  children: [
                                    CustomText(
                                      text: "Show Integration rates to client",
                                      textColor: whiteColor,
                                      textSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    SizedBox(width: 2.w),
                                    Obx(() => controller
                                            .isUpdateIncludeIntegrationLoading
                                            .value
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              color: pinkColor,
                                              strokeWidth: 2,
                                              constraints: BoxConstraints(
                                                maxHeight: 20,
                                                maxWidth: 20,
                                                minHeight: 20,
                                                minWidth: 20,
                                              ),
                                            ),
                                          )
                                        : CustomSwitch(
                                            isActive:
                                                showIntegrationRates.value,
                                            onChanged: (value) async {
                                              final result = await controller
                                                  .updateClientRateValue(
                                                      ApiUrls
                                                          .updateIncludeIntegrationRate,
                                                      arguments?['id'] ?? '',
                                                      false);
                                              if (result) {
                                                showIntegrationRates.value =
                                                    value;
                                                controller
                                                        .rateListWithClient
                                                        .first
                                                        .includeIntegrationRate =
                                                    value;
                                              }
                                              // showIntegrationRates.value = value;
                                            },
                                          ))
                                  ],
                                ),
                                SizedBox(height: 1.5.h),
                                Row(
                                  children: [
                                    CustomText(
                                      text:
                                          "Show Client default rate to client",
                                      textColor: whiteColor,
                                      textSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    SizedBox(width: 2.w),
                                    Obx(() => controller
                                            .isUpdateIsDefaultRateVisibleToClientLoading
                                            .value
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              color: pinkColor,
                                              strokeWidth: 2,
                                              constraints: BoxConstraints(
                                                maxHeight: 20,
                                                maxWidth: 20,
                                                minHeight: 20,
                                                minWidth: 20,
                                              ),
                                            ),
                                          )
                                        : CustomSwitch(
                                            isActive:
                                                showClientDefaultRate.value,
                                            onChanged: (value) async {
                                              final result = await controller
                                                  .updateClientRateValue(
                                                      ApiUrls
                                                          .updateIsDefaultRateVisibleToClient,
                                                      arguments?['id'] ?? '',
                                                      true);
                                              if (result) {
                                                showClientDefaultRate.value =
                                                    value;
                                                controller
                                                        .rateListWithClient
                                                        .first
                                                        .isDefaultRateVisibleToClient =
                                                    value;
                                              }
                                              // showClientDefaultRate.value = value;
                                            },
                                          )),
                                  ],
                                ),
                              ],
                            )
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer button
                Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Row(
                    children: [
                      Expanded(
                          child: CustomStrokeBtn(onTap: () {}, title: "Close")),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () async {
                            // Close dialog
                            Navigator.pop(context);

                            // Determine which tab is selected
                            final isAdminCopy = tabController.index == 0;

                            // Build the appropriate payload based on the selected tab
                            final Map<String, dynamic> updatedArguments;

                            if (isAdminCopy) {
                              // Admin Copy payload
                              updatedArguments = {
                                "isMaster": arguments?['isMaster'] ?? false,
                                "clientId": arguments?['clientId'] ?? "",
                                "id": arguments?['id'] ?? "",
                                "forClient": false,
                                "visibility": {
                                  "showClientRate": showClientRate.value,
                                  "showProfit": showProfit.value,
                                  "showPayrollCost": showPayrollCost.value,
                                  "showTechRate": showTechRate.value,
                                  "showAbvr": showAbvr.value,
                                  "showIntegrationRate":
                                      showIntegrationRate.value,
                                  "showDescription": showDescription.value,
                                  "showOnlyAppliedRate": false
                                },
                              };
                            } else {
                              // Client Copy payload
                              updatedArguments = {
                                "isMaster": arguments?['isMaster'] ?? false,
                                "clientId": arguments?['clientId'] ?? "",
                                "id": arguments?['id'] ?? "",
                                "forClient": true,
                                "visibility": {
                                  "showClientRate": showClientRate.value,
                                  "showTechRate": false,
                                  "showProfit": false,
                                  "showPayrollCost": false,
                                  "showOnlyAppliedRate": false,
                                  "showIntegrationRate":
                                      showIntegrationRate.value,
                                  "showDescription": showDescription.value,
                                  "showTier1": tier1.value,
                                  "showTier2": tier2.value,
                                  "showTier3": tier3.value,
                                  "showPremiumTier": premiumTier.value
                                },
                              };
                            }

                            // Fetch new PDF with updated visibility
                            try {
                              await ApiService.downloadRateListPDF(
                                fileName:
                                    "${isAdminCopy ? "Admin" : "Client"} Rate List.pdf",
                                additionalData: updatedArguments,
                              );
                              // CustomWidgets.showLoader();
                              // final bytes = await ApiService.fetchRateListPDF(
                              //   additionalData: updatedArguments,
                              // );
                              // CustomWidgets.hideLoader();

                              // if (bytes != null) {
                              //   // Download the PDF
                              //   await ApiService.savePDFToDevice(
                              //     pdfBytes: bytes,
                              //     fileName: fileName,
                              //   );
                              // } else {
                              //   CustomWidgets.errorSnackBar(
                              //     content: "Failed to generate PDF",
                              //   );
                              // }
                            } catch (e) {
                              // CustomWidgets.hideLoader();
                              CustomWidgets.errorSnackBar(
                                content:
                                    "Failed to download PDF: ${e.toString()}",
                              );
                            }
                          },
                          title: "DOWNLOAD",
                          color: pinkColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 1.h,
            ),
            Expanded(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomText(
                            text: "Event Rate List Detail",
                            textColor: whiteColor,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Expanded(
                            child: CustomButton(
                                onTap: () async {
                                  // Get rate list data
                                  final rateListData =
                                      controller.rateListWithClient;
                                  if (rateListData.isEmpty) {
                                    CustomWidgets.errorSnackBar(
                                      content: "Rate list data not available",
                                    );
                                    return;
                                  }
                                  final userModel =
                                      Get.find<Storage>().restoreUserData();

                                  final firstRateList = rateListData.first;

                                  // Build the payload
                                  final payload = {
                                    "isEdit": true,
                                    "data": {
                                      "_id": firstRateList.id,
                                      "tiers": firstRateList.tiers?.toJson(),
                                      "clientId": firstRateList.clientId,
                                      "isMaster": firstRateList.isMaster,
                                      "isActive": firstRateList.isActive,
                                      "comment": firstRateList.comment ?? "",
                                      "name": firstRateList.name,
                                      "clientVisibility":
                                          firstRateList.clientVisibility,
                                      "client": firstRateList.clientInfo != null
                                          ? {
                                              "_id":
                                                  firstRateList.clientInfo!.id,
                                              "firstName": firstRateList
                                                  .clientInfo?.firstName,
                                              "lastName": firstRateList
                                                  .clientInfo?.lastName,
                                              "companyName": firstRateList
                                                  .clientInfo?.companyName,
                                              "mobile": firstRateList
                                                  .clientInfo?.mobile
                                                  ?.replaceAll("-", "")
                                                  .trim(),
                                              "email":
                                                  CustomWidgets.sanitizeEmail(
                                                      firstRateList.clientInfo
                                                              ?.email ??
                                                          ''),
                                            }
                                          : null,
                                    }
                                  };

                                  // Convert payload to JSON string and then to base64
                                  final jsonString = jsonEncode(payload);
                                  final base64Data =
                                      base64Encode(utf8.encode(jsonString));

                                  // Build URL
                                  String baseUrl =
                                      AppFlavor.appFlavor == Flavor.prod
                                          ? "https://app.showphaze.com"
                                          : "https://dev-app.showphaze.com";

                                  // Construct the hash URL with encoded data
                                  final hashUrl =
                                      "$baseUrl/?email=true&redirect='/configuration/event-rates'&userId=${userModel.id}&data=$base64Data";

                                  // Launch URL in browser
                                  final uri = Uri.parse(hashUrl);
                                  if (await canLaunchUrl(uri)) {
                                    await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  } else {
                                    CustomWidgets.errorSnackBar(
                                      content: "Could not open browser",
                                    );
                                  }
                                },
                                color: pinkColor,
                                title: "Edit rate list"),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            // color: blackColor,
                            border: Border.all(color: pinkColor),
                          ),
                          child: isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: pinkColor,
                                  ),
                                )
                              : errorMessage != null
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            CustomText(
                                              text: errorMessage!,
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                            SizedBox(height: 2.h),
                                            CustomButton(
                                              onTap: fetchPDF,
                                              title: "Retry",
                                              color: pinkColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : pdfController != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: PdfView(
                                            controller: pdfController!,
                                            scrollDirection: Axis.vertical,

                                            // backgroundColor: blackColor,
                                            builders: PdfViewBuilders<
                                                DefaultBuilderOptions>(
                                              options: DefaultBuilderOptions(),
                                              documentLoaderBuilder: (_) =>
                                                  const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color: pinkColor,
                                                ),
                                              ),
                                              pageLoaderBuilder: (_) =>
                                                  const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color: pinkColor,
                                                ),
                                              ),
                                              errorBuilder: (_, error) =>
                                                  Center(
                                                child: CustomText(
                                                  text: 'Error: $error',
                                                  textColor: whiteColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : const Center(
                                          child: CustomText(
                                            text: "No PDF data available",
                                            textColor: whiteColor,
                                          ),
                                        ),
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      if (pdfController != null)
                        Row(
                          children: [
                            // Expanded(
                            //   child: Container(
                            //     padding: const EdgeInsets.symmetric(
                            //         horizontal: 12, vertical: 12),
                            //     decoration: BoxDecoration(
                            //       borderRadius: BorderRadius.circular(8),
                            //       color: blackColor,
                            //       border: Border.all(color: pinkColor),
                            //     ),
                            //     child: PdfPageNumber(
                            //       controller: pdfController!,
                            //       builder: (_, loadingState, page, pagesCount) {
                            //         return Center(
                            //           child: CustomText(
                            //             text: loadingState ==
                            //                     PdfLoadingState.loading
                            //                 ? "Loading..."
                            //                 : "Page ${page ?? 0} of ${pagesCount ?? 0}",
                            //             textColor: whiteColor,
                            //             textSize: 11,
                            //           ),
                            //         );
                            //       },
                            //     ),
                            //   ),
                            // ),
                            Expanded(
                              child: CustomButton(
                                  onTap: () {
                                    showClientDetailDialog();
                                  },
                                  color: pinkColor,
                                  title: arguments?['isMaster']
                                      ? "Share"
                                      : "Share with client"),
                            ),
                            SizedBox(width: 1.w),
                            Expanded(
                              child: CustomButton(
                                onTap: showDownloadOptionsDialog,
                                title: "Download",
                                color: pinkColor,
                              ),
                            ),
                          ],
                        ),
                      SizedBox(
                        height: 1.h,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showClientDetailDialog() {
    // Observable variables for the dialog state
    final RxBool showIntegrationRates = false.obs;
    final RxBool showClientDefaultRate = false.obs;
    showIntegrationRates.value =
        controller.rateListWithClient.first.includeIntegrationRate ?? false;
    showClientDefaultRate.value =
        controller.rateListWithClient.first.isDefaultRateVisibleToClient ??
            false;

    final RxBool includePDF = false.obs;
    final RxBool includeLink = true.obs;

    final RxList<String> selectedClientEmails = <String>[].obs;
    final RxList<String> selectedBusinessEmails = <String>[].obs;
    final RxList<Map<String, dynamic>> additionalEmails =
        <Map<String, dynamic>>[].obs;
    final RxList<String> selectedAdditionalEmails = <String>[].obs;
    // final RxList<Map<String, dynamic>> clientEmailList =
    //     <Map<String, dynamic>>[].obs;
    final RxBool tier3 = true.obs;
    final RxBool tier2 = true.obs;
    final RxBool tier1 = true.obs;
    final RxBool premiumTier = true.obs;

    tier1.value = controller.rateListWithClient.first.isTier1Visible ?? false;
    tier2.value = controller.rateListWithClient.first.isTier2Visible ?? false;
    tier3.value = controller.rateListWithClient.first.isTier3Visible ?? false;
    premiumTier.value =
        controller.rateListWithClient.first.isPremiumTierVisible ?? false;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
          contentPadding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          content: Container(
            width: 92.w,
            constraints: BoxConstraints(maxHeight: 85.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: blackColor,
              border: Border.all(color: pinkColor, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: pinkColor, width: 1),
                    ),
                  ),
                  child: const CustomText(
                    text: "Share With:",
                    textColor: whiteColor,
                    textSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Scrollable content
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(4.w),
                    child: Obx(() {
                      final rateListData = controller.rateListWithClient;
                      final clientInfo = rateListData.isNotEmpty
                          ? rateListData.first.clientInfo
                          : null;
                      final businessProfileInfo = rateListData.isNotEmpty
                          ? rateListData.first.businessProfileInfo
                          : null;

                      // Get email lists
                      final estimateEmails = businessProfileInfo
                              ?.clientDetails?.emails?.estimateEmails ??
                          [];
                      final invoiceEmails = businessProfileInfo
                              ?.clientDetails?.emails?.invoiceEmails ??
                          [];
                      final depositInvoiceEmails = businessProfileInfo
                              ?.clientDetails?.emails?.depositInvoiceEmails ??
                          [];
                      final List<Map<String, dynamic>> clientEmailList = [
                        if (clientInfo?.id != null)
                          {
                            "id": clientInfo?.id,
                            "name":
                                "${clientInfo?.firstName} ${clientInfo?.lastName}",
                            "email": clientInfo?.email,
                          },
                        ...rateListData.first.businessProfileList?.map((e) => {
                                  "id": e.id,
                                  "name": "${e.firstName} ${e.lastName}",
                                  "email": e.email,
                                }) ??
                            []
                      ];

                      // Auto-select all client emails on first load
                      if (selectedClientEmails.isEmpty &&
                          clientEmailList.isNotEmpty) {
                        selectedClientEmails.addAll(
                          clientEmailList
                              .where((item) => item['email'] != null)
                              .map((item) => item['email'] as String)
                              .toList(),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (arguments?['isMaster'] == true)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Emails To Send:",
                                  textColor: whiteColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 1.h),
                                if (additionalEmails.isEmpty)
                                  CustomText(
                                    text: "No Emails To Send",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ...additionalEmails
                                    .map((email) => _buildCheckboxItem(
                                          label: email['name'] ?? 'Unknown',
                                          isSelected: selectedAdditionalEmails
                                              .contains(email['email'] ?? ''),
                                          onChanged: (value) {
                                            if (value == true &&
                                                email['email'] != null) {
                                              selectedAdditionalEmails
                                                  .add(email['email']!);
                                            } else {
                                              selectedAdditionalEmails
                                                  .remove(email['email']);
                                            }
                                          },
                                          onTapDown: (details) {
                                            showClientDetailPopup(
                                                details,
                                                email['name'] ?? "",
                                                email['email'] ?? "");
                                          },
                                        )),

                                SizedBox(height: 2.h),

                                // Add More button
                                GestureDetector(
                                  onTap: () {
                                    _showAddEmailDialog(additionalEmails,
                                        selectedAdditionalEmails);
                                  },
                                  child: const CustomText(
                                    text: "+ Add More",
                                    textColor: pinkColor,
                                    textSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          if (arguments?['isMaster'] != true)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText(
                                  text: "Client Email:",
                                  textColor: whiteColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 1.h),
                                if (clientEmailList.isNotEmpty)
                                  ...clientEmailList
                                      .map((email) => _buildCheckboxItem(
                                            label: email['name'] ?? '',
                                            isSelected: selectedClientEmails
                                                .contains(email['email']),
                                            onChanged: (value) {
                                              if (value == true) {
                                                selectedClientEmails
                                                    .add(email['email']);
                                              } else {
                                                selectedClientEmails
                                                    .remove(email['email']);
                                              }
                                            },
                                            onTapDown: (details) {
                                              showClientDetailPopup(
                                                  details,
                                                  email['name'],
                                                  email['email']);
                                            },
                                          )),

                                SizedBox(height: 2.h),

                                // Business Email Section
                                const CustomText(
                                  text: "Business Email:",
                                  textColor: whiteColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 1.h),

                                // Estimate Emails
                                ...estimateEmails
                                    .map((email) => _buildCheckboxItem(
                                          label:
                                              "${email.name ?? 'Unknown'} (Estimate)",
                                          isSelected: selectedBusinessEmails
                                              .contains(email.estimateEmail),
                                          onChanged: (value) {
                                            if (value == true &&
                                                email.estimateEmail != null) {
                                              selectedBusinessEmails
                                                  .add(email.estimateEmail!);
                                            } else {
                                              selectedBusinessEmails
                                                  .remove(email.estimateEmail);
                                            }
                                          },
                                          onTapDown: (details) {
                                            showClientDetailPopup(
                                                details,
                                                email.name ?? "",
                                                email.estimateEmail ?? "");
                                          },
                                        )),

                                // Invoice Emails
                                ...invoiceEmails
                                    .map((email) => _buildCheckboxItem(
                                          label:
                                              "${email.name ?? 'Unknown'} (Invoice)",
                                          isSelected: selectedBusinessEmails
                                              .contains(email.invoiceEmail),
                                          onChanged: (value) {
                                            if (value == true &&
                                                email.invoiceEmail != null) {
                                              selectedBusinessEmails
                                                  .add(email.invoiceEmail!);
                                            } else {
                                              selectedBusinessEmails
                                                  .remove(email.invoiceEmail);
                                            }
                                          },
                                          onTapDown: (details) {
                                            showClientDetailPopup(
                                                details,
                                                email.name ?? "",
                                                email.invoiceEmail ?? "");
                                          },
                                        )),

                                // Deposit Invoice Emails
                                ...depositInvoiceEmails.map((email) =>
                                    _buildCheckboxItem(
                                      label:
                                          "${email.name ?? 'Unknown'} (Deposit Invoice)",
                                      isSelected: selectedBusinessEmails
                                          .contains(email.depositInvoiceEmail),
                                      onChanged: (value) {
                                        if (value == true &&
                                            email.depositInvoiceEmail != null) {
                                          selectedBusinessEmails
                                              .add(email.depositInvoiceEmail!);
                                        } else {
                                          selectedBusinessEmails.remove(
                                              email.depositInvoiceEmail);
                                        }
                                      },
                                      onTapDown: (details) {
                                        showClientDetailPopup(
                                            details,
                                            email.name ?? "",
                                            email.depositInvoiceEmail ?? "");
                                      },
                                    )),

                                SizedBox(height: 2.h),

                                // Client Rep Section
                                const CustomText(
                                  text: "Client Rep:",
                                  textColor: whiteColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 1.h),
                                const CustomText(
                                  text: "No Representative Available",
                                  textColor: whiteColor,
                                  textSize: 12,
                                ),

                                SizedBox(height: 2.h),

                                // Additional Email Section
                                const CustomText(
                                  text: "Additional Email:",
                                  textColor: whiteColor,
                                  textSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: 1.h),

                                // Display added additional emails
                                if (additionalEmails.isEmpty)
                                  CustomText(
                                    text: "No Additional Emails",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  ),
                                ...additionalEmails
                                    .map((email) => _buildCheckboxItem(
                                          label: email['name'] ?? 'Unknown',
                                          isSelected: selectedAdditionalEmails
                                              .contains(email['email'] ?? ''),
                                          onChanged: (value) {
                                            if (value == true &&
                                                email['email'] != null) {
                                              selectedAdditionalEmails
                                                  .add(email['email']!);
                                            } else {
                                              selectedAdditionalEmails
                                                  .remove(email['email']);
                                            }
                                          },
                                          onTapDown: (details) {
                                            showClientDetailPopup(
                                                details,
                                                email['name'] ?? "",
                                                email['email'] ?? "");
                                          },
                                        )),

                                SizedBox(height: 2.h),

                                // Add More button
                                GestureDetector(
                                  onTap: () {
                                    _showAddEmailDialog(additionalEmails,
                                        selectedAdditionalEmails);
                                  },
                                  child: const CustomText(
                                    text: "+ Add More",
                                    textColor: pinkColor,
                                    textSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          // Client Email Section

                          SizedBox(height: 2.h),
                          const CustomText(
                            text: "Select tiers to show:",
                            textColor: whiteColor,
                            textSize: 14,
                            fontWeight: FontWeight.w600,
                          ),

                          SizedBox(height: 1.5.h),
                          Row(
                            children: [
                              Expanded(
                                child: Obx(() => _buildCheckboxItem(
                                      label: "Tier 3",
                                      isSelected: tier3.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .toggleTierVisibleKeys(
                                                arguments!['id'],
                                                'isTier3Visible');
                                        if (result) {
                                          tier3.value = value ?? false;
                                          controller.rateListWithClient.first
                                              .isTier3Visible = value ?? false;
                                        }
                                      },
                                      onTapDown: (details) {},
                                    )),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Obx(() => _buildCheckboxItem(
                                      label: "Tier 2",
                                      isSelected: tier2.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .toggleTierVisibleKeys(
                                                arguments!['id'],
                                                'isTier2Visible');
                                        if (result) {
                                          tier2.value = value ?? false;
                                          controller.rateListWithClient.first
                                              .isTier2Visible = value ?? false;
                                        }
                                      },
                                      onTapDown: (details) {},
                                    )),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),

                          // Column checkboxes - Row 3
                          Row(
                            children: [
                              Expanded(
                                child: Obx(() => _buildCheckboxItem(
                                      label: "Tier 1",
                                      isSelected: tier1.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .toggleTierVisibleKeys(
                                                arguments!['id'],
                                                'isTier1Visible');
                                        if (result) {
                                          tier1.value = value ?? false;
                                          controller.rateListWithClient.first
                                              .isTier1Visible = value ?? false;
                                        }
                                      },
                                      onTapDown: (details) {},
                                    )),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Obx(() => _buildCheckboxItem(
                                      label: "Premium Tier",
                                      isSelected: premiumTier.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .toggleTierVisibleKeys(
                                                arguments!['id'],
                                                'isPremiumTierVisible');
                                        if (result) {
                                          premiumTier.value = value ?? false;
                                          controller.rateListWithClient.first
                                                  .isPremiumTierVisible =
                                              value ?? false;
                                        }
                                      },
                                      onTapDown: (details) {},
                                    )),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Row(
                            children: [
                              CustomText(
                                text: "Show Integration rates to client",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                              SizedBox(width: 2.w),
                              Obx(() => controller
                                      .isUpdateIncludeIntegrationLoading.value
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: pinkColor,
                                        strokeWidth: 2,
                                        constraints: BoxConstraints(
                                          maxHeight: 20,
                                          maxWidth: 20,
                                          minHeight: 20,
                                          minWidth: 20,
                                        ),
                                      ),
                                    )
                                  : CustomSwitch(
                                      isActive: showIntegrationRates.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .updateClientRateValue(
                                                ApiUrls
                                                    .updateIncludeIntegrationRate,
                                                arguments?['id'] ?? '',
                                                false);
                                        if (result) {
                                          showIntegrationRates.value = value;
                                          controller.rateListWithClient.first
                                              .includeIntegrationRate = value;
                                        }
                                        // showIntegrationRates.value = value;
                                      },
                                    ))
                            ],
                          ),
                          SizedBox(height: 1.h),

                          // Show Integration rates toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const CustomText(
                                text: "Show Integration rates to client",
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                              Obx(() => controller
                                      .isUpdateIncludeIntegrationLoading.value
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: pinkColor,
                                        strokeWidth: 2,
                                        constraints: BoxConstraints(
                                          maxHeight: 20,
                                          maxWidth: 20,
                                          minHeight: 20,
                                          minWidth: 20,
                                        ),
                                      ),
                                    )
                                  : CustomSwitch(
                                      isActive: showIntegrationRates.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .updateClientRateValue(
                                                ApiUrls
                                                    .updateIncludeIntegrationRate,
                                                arguments?['id'] ?? '',
                                                false);
                                        if (result) {
                                          showIntegrationRates.value = value;
                                          controller.rateListWithClient.first
                                              .includeIntegrationRate = value;
                                        }
                                        // showIntegrationRates.value = value;
                                      },
                                    )),
                            ],
                          ),

                          SizedBox(height: 1.5.h),

                          // Show Client default rate toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const CustomText(
                                text: "Show Client default rate to client",
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                              Obx(() => controller
                                      .isUpdateIsDefaultRateVisibleToClientLoading
                                      .value
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: pinkColor,
                                        strokeWidth: 2,
                                        constraints: BoxConstraints(
                                          maxHeight: 20,
                                          maxWidth: 20,
                                          minHeight: 20,
                                          minWidth: 20,
                                        ),
                                      ),
                                    )
                                  : CustomSwitch(
                                      isActive: showClientDefaultRate.value,
                                      onChanged: (value) async {
                                        final result = await controller
                                            .updateClientRateValue(
                                                ApiUrls
                                                    .updateIsDefaultRateVisibleToClient,
                                                arguments?['id'] ?? '',
                                                true);
                                        if (result) {
                                          showClientDefaultRate.value = value;
                                          controller.rateListWithClient.first
                                                  .isDefaultRateVisibleToClient =
                                              value;
                                        }
                                        // showClientDefaultRate.value = value;
                                      },
                                    )),
                            ],
                          ),

                          SizedBox(height: 2.h),

                          // Include PDF and Link checkboxes
                          Row(
                            children: [
                              Obx(() => _buildCheckboxItem(
                                    label: "Include PDF",
                                    isSelected: includePDF.value,
                                    onChanged: (value) {
                                      includePDF.value = value ?? false;
                                    },
                                    onTapDown: (details) {
                                      // showClientDetailPopup(details, "", "");
                                    },
                                  )),
                              SizedBox(width: 4.w),
                              Obx(() => _buildCheckboxItem(
                                    label: "Include Link",
                                    isSelected: includeLink.value,
                                    onChanged: (value) {
                                      includeLink.value = value ?? false;
                                    },
                                    onTapDown: (details) {
                                      // showClientDetailPopup(details, "", "");
                                    },
                                  )),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                ),

                // Footer buttons
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: pinkColor, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            Get.back();
                          },
                          title: "CLOSE",
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () async {
                            // Validate that at least one email is selected
                            // if (selectedClientEmails.isEmpty &&
                            //     selectedBusinessEmails.isEmpty) {
                            //   CustomWidgets.errorSnackBar(
                            //     content: "Please select at least one email",
                            //   );
                            //   return;
                            // }

                            // Get rate list data
                            final rateListData = controller.rateListWithClient;
                            if (rateListData.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                content: "Rate list data not available",
                              );
                              return;
                            }

                            final firstRateList = rateListData.first;
                            final clientInfo = firstRateList.clientInfo;
                            final businessProfileList =
                                firstRateList.businessProfileList ?? [];

                            // Build client email list with IDs
                            final List<Map<String, dynamic>> clientEmailList = [
                              if (clientInfo?.id != null)
                                {
                                  "id": clientInfo?.id,
                                  "name":
                                      "${clientInfo?.firstName ?? ''} ${clientInfo?.lastName ?? ''}",
                                  "email": clientInfo?.email,
                                },
                              ...businessProfileList.map((e) => {
                                    "id": e.id,
                                    "name":
                                        "${e.firstName ?? ''} ${e.lastName ?? ''}",
                                    "email": e.email,
                                  })
                            ];

                            // Build business email list with IDs
                            final businessProfileInfo =
                                firstRateList.businessProfileInfo;
                            final estimateEmails = businessProfileInfo
                                    ?.clientDetails?.emails?.estimateEmails ??
                                [];
                            final invoiceEmails = businessProfileInfo
                                    ?.clientDetails?.emails?.invoiceEmails ??
                                [];
                            final depositInvoiceEmails = businessProfileInfo
                                    ?.clientDetails
                                    ?.emails
                                    ?.depositInvoiceEmails ??
                                [];

                            // Collect all selected emails with their details
                            final List<Map<String, dynamic>> rateListDataArray =
                                [];

                            // Add selected client emails
                            for (var email in selectedClientEmails) {
                              final clientData = clientEmailList.firstWhere(
                                (item) => item['email'] == email,
                                orElse: () => {},
                              );
                              if (clientData.isNotEmpty) {
                                rateListDataArray.add({
                                  "hasLink": includeLink.value,
                                  "isMaster": arguments?['isMaster'] ?? false,
                                  "clientId": arguments?['clientId'],
                                  "id": arguments?['id'] ?? '',
                                  "email": CustomWidgets.sanitizeEmail(
                                      clientData['email']),
                                  "name": clientData['name'],
                                });
                              }
                            }

                            // Add selected business emails (estimate)
                            for (var emailObj in estimateEmails) {
                              if (selectedBusinessEmails
                                  .contains(emailObj.estimateEmail)) {
                                rateListDataArray.add({
                                  "hasLink": includeLink.value,
                                  "isMaster": arguments?['isMaster'] ?? false,
                                  "clientId": arguments?['clientId'] ?? '',
                                  "id": arguments?['id'] ?? '',
                                  "email": emailObj.estimateEmail,
                                  "name": emailObj.name ?? '',
                                });
                              }
                            }

                            // Add selected business emails (invoice)
                            for (var emailObj in invoiceEmails) {
                              if (selectedBusinessEmails
                                  .contains(emailObj.invoiceEmail)) {
                                rateListDataArray.add({
                                  "hasLink": includeLink.value,
                                  "isMaster": arguments?['isMaster'] ?? false,
                                  "clientId": arguments?['clientId'] ?? '',
                                  "id": arguments?['id'] ?? '',
                                  "email": emailObj.invoiceEmail,
                                  "name": emailObj.name ?? '',
                                });
                              }
                            }

                            // Add selected business emails (deposit invoice)
                            for (var emailObj in depositInvoiceEmails) {
                              if (selectedBusinessEmails
                                  .contains(emailObj.depositInvoiceEmail)) {
                                rateListDataArray.add({
                                  "hasLink": includeLink.value,
                                  "isMaster": arguments?['isMaster'] ?? false,
                                  "clientId": arguments?['clientId'] ?? '',
                                  "id": arguments?['id'] ?? '',
                                  "email": emailObj.depositInvoiceEmail,
                                  "name": emailObj.name ?? '',
                                });
                              }
                            }

                            // Add selected additional emails only
                            for (var emailData in additionalEmails) {
                              if (selectedAdditionalEmails
                                  .contains(emailData['email'])) {
                                rateListDataArray.add({
                                  "hasLink": includeLink.value,
                                  "isMaster": arguments?['isMaster'] ?? false,
                                  "clientId": arguments?['clientId'] ?? '',
                                  "id": arguments?['id'] ?? '',
                                  "email": emailData['email'],
                                  "name": emailData['name'],
                                });
                              }
                            }

                            // Build final body
                            final Map<String, dynamic> body = {
                              "rateListData": rateListDataArray,
                            };

                            Get.back();

                            // Fetch PDF if includePDF is enabled
                            if (includePDF.value) {
                              try {
                                // Fetch PDF binary data
                                // CustomWidgets.showLoader();
                                final pdfBytes =
                                    await ApiService.fetchRateListPDF(
                                  additionalData: {
                                    'isMaster': arguments?['isMaster'] ?? false,
                                    'clientId': arguments?['clientId'] ?? '',
                                    'id': arguments?['id'] ?? '',
                                    'includeIntegrationRate':
                                        showIntegrationRates.value,
                                    'isDefaultRateVisibleToClient':
                                        showClientDefaultRate.value,
                                  },
                                );
                                // CustomWidgets.hideLoader();
                                if (pdfBytes != null) {
                                  // Share with PDF attachment
                                  await controller.shareRateList(body,
                                      pdfBytes: pdfBytes);
                                } else {
                                  CustomWidgets.errorSnackBar(
                                    content: 'Failed to fetch PDF',
                                  );
                                }
                              } catch (e) {
                                debugPrint('Error fetching PDF: $e');
                                // CustomWidgets.errorSnackBar(
                                //   content:
                                //       'Error fetching PDF: ${e.toString()}',
                                // );
                              }
                            } else {
                              // Share without PDF
                              await controller.shareRateList(body);
                            }
                          },
                          title: "Send",
                          color: pinkColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCheckboxItem({
    required String label,
    required bool isSelected,
    required Function(bool?) onChanged,
    required Function(TapDownDetails details) onTapDown,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: isSelected,
              onChanged: onChanged,
              activeColor: pinkColor,
              checkColor: whiteColor,
              side: const BorderSide(color: pinkColor, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Flexible(
            fit: FlexFit.loose,
            child: InkWell(
              onTapDown: onTapDown,
              child: CustomText(
                text: label,
                textColor: whiteColor,
                textSize: 12,
                textAlign: TextAlign.start,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showClientDetailPopup(
      TapDownDetails details, String clientName, String clientEmail) {
    return showMenu(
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
                  text: clientName,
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
                  text: clientEmail,
                  textSize: 10,
                  textColor: whiteColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAddEmailDialog(RxList<Map<String, dynamic>> additionalEmails,
      RxList<String> selectedAdditionalEmails) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
          contentPadding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          content: Container(
            width: 92.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: blackColor,
              border: Border.all(color: pinkColor, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: pinkColor, width: 1),
                    ),
                  ),
                  child: const CustomText(
                    text: "Add Additional Email",
                    textColor: whiteColor,
                    textSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Content
                Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name field
                      const CustomText(
                        text: "Name:",
                        textColor: whiteColor,
                        textSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      SizedBox(height: 1.h),
                      TextField(
                        controller: nameController,
                        style: const TextStyle(color: whiteColor),
                        decoration: InputDecoration(
                          hintText: "Enter name",
                          hintStyle: TextStyle(
                            color: whiteColor.withOpacity(0.5),
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: pinkColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: pinkColor.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: pinkColor),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 1.5.h,
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // Email field
                      const CustomText(
                        text: "Email:",
                        textColor: whiteColor,
                        textSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      SizedBox(height: 1.h),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: whiteColor),
                        decoration: InputDecoration(
                          hintText: "Enter email address",
                          hintStyle: TextStyle(
                            color: whiteColor.withOpacity(0.5),
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: pinkColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: pinkColor.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: pinkColor),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 1.5.h,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer buttons
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: pinkColor, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            Get.back();
                          },
                          title: "CANCEL",
                          color: Colors.grey.shade800,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            // Validate inputs
                            final name = nameController.text.trim();
                            final email = emailController.text.trim();

                            if (name.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                content: "Please enter a name",
                              );
                              return;
                            }

                            if (email.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                content: "Please enter an email address",
                              );
                              return;
                            }

                            // Basic email validation
                            final emailRegex = RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            );
                            if (!emailRegex.hasMatch(email)) {
                              CustomWidgets.errorSnackBar(
                                content: "Please enter a valid email address",
                              );
                              return;
                            }

                            // Add to both lists (auto-select by default)
                            additionalEmails.add({
                              'name': name,
                              'email': CustomWidgets.sanitizeEmail(email),
                            });
                            selectedAdditionalEmails
                                .add(CustomWidgets.sanitizeEmail(email));

                            Get.back();
                            CustomWidgets.successSnackBar(
                              content: "Email added successfully",
                            );
                          },
                          title: "ADD",
                          color: pinkColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
