import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../network/model/agreement_document_model.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../network/model/user_model.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../widgets/custom_text_field.dart';
import '../../../widgets/phone_formatter.dart';

class DocumentAndContractsScreen extends StatefulWidget {
  const DocumentAndContractsScreen({super.key});

  @override
  State<DocumentAndContractsScreen> createState() =>
      _DocumentAndContractsScreenState();
}

class _DocumentAndContractsScreenState
    extends State<DocumentAndContractsScreen> {
  OnboardingController onboardingController = Get.put(OnboardingController());
  final ScrollController _scrollController = ScrollController();

  bool isFromConsent = false;

  @override
  void initState() {
    super.initState();
    if (Get.arguments != null &&
        Get.arguments is Map &&
        Get.arguments['isFromConsent'] != null) {
      isFromConsent = Get.arguments['isFromConsent'] as bool;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onboardingController.acceptedDocs.clear(); // Reset on entry
      onboardingController.hitGetAgreementDocumentsApi();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openDocumentDialog(AgreementDocumentModel doc, int index) async {
    CustomWidgets.showLoader();
    try {
      final response = await Dio().get(
        doc.url ?? "",
        options: Options(responseType: ResponseType.bytes),
      );
      final Uint8List bytes = response.data;
      if (!mounted) return;
      CustomWidgets.hideLoader();

      _showPdfDialog(doc, bytes, index);
    } catch (e) {
      if (!mounted) return;
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to load document: $e");
    }
  }

  void _showPdfDialog(AgreementDocumentModel doc, Uint8List bytes, int index) {
    final PdfViewerController pdfViewerController = PdfViewerController();
    bool hasReachedEnd = false;
    int totalPages = 0;
    int currentPage = 1;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Container(
                width: 100.w,
                decoration: BoxDecoration(
                  color: blackColor,
                  border: Border.all(color: pinkColor, width: 2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 85.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 1.5.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                doc.title ?? "",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child:
                                  const Icon(Icons.close, color: Colors.white),
                            )
                          ],
                        ),
                      ),
                      // PDF Viewer with Custom Scrollbar
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              children: [
                                SfPdfViewer.memory(
                                  bytes,
                                  controller: pdfViewerController,
                                  scrollDirection: PdfScrollDirection.vertical,
                                  canShowScrollHead: true,
                                  canShowScrollStatus: true,
                                  pageSpacing: 0,
                                  pageLayoutMode: PdfPageLayoutMode.continuous,
                                  onDocumentLoaded: (details) {
                                    setModalState(() {
                                      totalPages = details.document.pages.count;
                                      if (totalPages <= 1) {
                                        hasReachedEnd = true;
                                      }
                                    });
                                  },
                                  onPageChanged: (details) {
                                    setModalState(() {
                                      currentPage = details.newPageNumber;
                                      if (details.newPageNumber >= totalPages &&
                                          totalPages > 0) {
                                        hasReachedEnd = true;
                                      }
                                    });
                                  },
                                ),
                                // Custom Scrollbar Indicator
                                if (totalPages > 1)
                                  Positioned(
                                    right: 4,
                                    top: 10,
                                    bottom: 10,
                                    width: 8,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          double totalHeight =
                                              constraints.maxHeight;
                                          double indicatorHeight =
                                              totalHeight / totalPages;
                                          double topOffset = (currentPage - 1) *
                                              indicatorHeight;

                                          void handleScroll(Offset position) {
                                            double percentage = position.dy /
                                                constraints.maxHeight;
                                            int targetPage =
                                                (percentage * totalPages)
                                                    .ceil()
                                                    .clamp(1, totalPages);
                                            if (targetPage != currentPage) {
                                              pdfViewerController
                                                  .jumpToPage(targetPage);
                                            }
                                          }

                                          return GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onVerticalDragUpdate: (details) =>
                                                handleScroll(
                                                    details.localPosition),
                                            onTapDown: (details) =>
                                                handleScroll(
                                                    details.localPosition),
                                            child: Stack(
                                              children: [
                                                Positioned(
                                                  top: topOffset,
                                                  height: indicatorHeight,
                                                  width: 8,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: pinkColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Checkbox Acceptance Area
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (hasReachedEnd) {
                                  setModalState(() {
                                    onboardingController.acceptedDocs[index] =
                                        !(onboardingController
                                                .acceptedDocs[index] ??
                                            false);
                                  });
                                }
                              },
                              child: Container(
                                margin: EdgeInsets.only(top: 0.5.h, right: 3.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: hasReachedEnd
                                          ? pinkColor
                                          : Colors.grey),
                                  color: (onboardingController
                                              .acceptedDocs[index] ??
                                          false)
                                      ? pinkColor
                                      : Colors.transparent,
                                ),
                                width: 20,
                                height: 20,
                                child:
                                    (onboardingController.acceptedDocs[index] ??
                                            false)
                                        ? const Icon(Icons.check,
                                            size: 16, color: Colors.white)
                                        : null,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                "By clicking checkbox, I acknowledge that I have read and understand this agreement (and any related policies, agreements, and acknowledgements), and I agree to be bound by its terms. I further agree that clicking 'I Accept' constitutes my electronic signature.",
                                style: TextStyle(
                                    color: hasReachedEnd
                                        ? Colors.grey[400]
                                        : Colors.grey[700],
                                    fontSize: 9.sp),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onboardingController.acceptedDocs[index] ?? false)
                        Padding(
                          padding: EdgeInsets.only(
                              left: 4.w, right: 4.w, bottom: 2.h),
                          child: CustomButton(
                            title: "Continue",
                            color: pinkColor,
                            onTap: () {
                              Navigator.pop(context);
                              int nextIndex = index + 1;
                              if (nextIndex <
                                  onboardingController
                                      .filteredAgreementDocuments.length) {
                                _openDocumentDialog(
                                    onboardingController
                                        .filteredAgreementDocuments[nextIndex],
                                    nextIndex);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final documents = onboardingController.filteredAgreementDocuments;
      int acceptedCount = onboardingController.acceptedDocs.values
          .where((val) => val == true)
          .length;
      bool isFetching = onboardingController.isLoading.value;

      return PopScope(
        canPop: false,
        child: Scaffold(
          appBar: CustomWidgets.noAppBar(),
          backgroundColor: blackColor,
          body: CustomBackgroundContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                CommonHeading(
                    isProfileClickable: false, isNotificationClickable: false),
                Expanded(
                  child: Center(
                    child: Container(
                      margin:
                          EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                      padding: EdgeInsets.symmetric(vertical: 4.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.8),
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          // Header title
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Text(
                              "Documents and Contracts",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),

                          // Accepted Count Badge
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.w, vertical: 0.8.h),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      pinkColor.withOpacity(0.15),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(
                                      color: pinkColor.withOpacity(0.4)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "$acceptedCount/${documents.length} Accepted",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 2.h),

                          // Document List
                          Expanded(
                            child: isFetching
                                ? const Center(
                                    child: CircularProgressIndicator(
                                        color: pinkColor))
                                : documents.isEmpty
                                    ? Center(
                                        child: Text(
                                          "No documents available",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.sp),
                                        ),
                                      )
                                    : RawScrollbar(
                                        thumbVisibility: true,
                                        thumbColor: pinkColor,
                                        radius: const Radius.circular(3),
                                        thickness: 6,
                                        crossAxisMargin: 4,
                                        mainAxisMargin: 0,
                                        controller: _scrollController,
                                        child: ListView.separated(
                                          padding: EdgeInsets.only(
                                              left: 4.w,
                                              right: 4.w,
                                              top: 0,
                                              bottom: 0),
                                          controller: _scrollController,
                                          itemCount: documents.length,
                                          separatorBuilder: (context, index) =>
                                              SizedBox(height: 2.5.h),
                                          itemBuilder: (context, index) {
                                            final doc = documents[index];
                                            final isAccepted =
                                                onboardingController
                                                        .acceptedDocs[index] ??
                                                    false;
                                            return Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        doc.title ?? "",
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12.sp,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                      SizedBox(height: 0.5.h),
                                                      Text(
                                                        "Updated On ${doc.updatedOn}",
                                                        style: TextStyle(
                                                            color: Colors.grey,
                                                            fontSize: 9.sp),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: 4.w),
                                                GestureDetector(
                                                  onTap: () =>
                                                      _openDocumentDialog(
                                                          doc, index),
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 6.w,
                                                            vertical: 1.h),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color: isAccepted
                                                              ? Colors.green
                                                              : Colors
                                                                  .grey[800]!),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      color: isAccepted
                                                          ? Colors.green
                                                              .withOpacity(0.1)
                                                          : Colors.transparent,
                                                    ),
                                                    child: Text(
                                                      isAccepted
                                                          ? "Accepted"
                                                          : "View",
                                                      style: TextStyle(
                                                          color: isAccepted
                                                              ? Colors.green
                                                              : pinkColor,
                                                          fontSize: 12.sp,
                                                          fontWeight:
                                                              FontWeight.w500),
                                                    ),
                                                  ),
                                                )
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                          ),
                          SizedBox(height: 3.h),

                          // Bottom Action Buttons
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomStrokeBtn(
                                    onTap: () {
                                      onboardingController.logOutApi(
                                          showConfirm: true);
                                    },
                                    textColor: whiteColor,
                                    title: "Logout",
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: CustomButton(
                                    onTap: (documents.isNotEmpty &&
                                            acceptedCount == documents.length)
                                        ? () async {
                                            final success =
                                                await onboardingController
                                                    .hitUpdateAgreementStatusApi();
                                            if (!mounted) return;
                                            if (success) {
                                              if (isFromConsent) {
                                                Get.offAllNamed(
                                                    Routes.homeScreen);
                                              } else {
                                                Get.back();
                                              }
                                            } else {
                                              CustomWidgets.errorSnackBar(
                                                  content:
                                                      "Failed to submit agreements. Please try again.");
                                            }
                                          }
                                        : () {},
                                    title: "Submit",
                                    color: (documents.isNotEmpty &&
                                            acceptedCount == documents.length)
                                        ? pinkColor
                                        : pinkColor.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
