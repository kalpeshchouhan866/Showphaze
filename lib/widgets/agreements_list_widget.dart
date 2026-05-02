import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

import '../network/model/agreement_document_model.dart';

class AgreementsListWidget extends StatelessWidget {
  final SubmitContractors controller;
  final String contractorType;

  const AgreementsListWidget({
    super.key,
    required this.controller,
    required this.contractorType,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allDocs = controller.availableAgreementDocuments;
      final acceptances = controller.contractorAgreementsModel.value;

      List<AgreementDocumentModel> displayList = [];

      // Logic:
      // 1. Use templates from getAgreementDocumentsForMobile as the strict base to filter by CURRENT contractorType.
      // 2. Cross-reference with acceptances from getContractorAgreementsById.
      // 3. Override URL and Date with LAST ITEM in acceptances array for THAT SPECIFIC agreement.

      final filteredDocs = allDocs
          .where((doc) =>
              doc.contractorType?.toLowerCase() == contractorType.toLowerCase())
          .toList();

      if (filteredDocs.isNotEmpty) {
        for (var doc in filteredDocs) {
          final acceptance = acceptances.agreementsMap?[doc.matchToKey ?? ""];
          final isAccepted = acceptance != null &&
              acceptance.acceptances != null &&
              acceptance.acceptances!.isNotEmpty;

          String? viewUrl = doc.url;
          String? displayDate = doc.updatedOn;

          if (isAccepted) {
            final lastAcceptance = acceptance.acceptances!.last;
            viewUrl = lastAcceptance.docUrl ?? doc.url;
            displayDate =
                _formatDate(lastAcceptance.consentedAt) ?? doc.updatedOn;
          }

          displayList.add(AgreementDocumentModel(
            title: doc.title,
            url: viewUrl,
            updatedOn: displayDate,
            matchToKey: doc.matchToKey,
            contractorType: doc.contractorType,
          ));
        }
      }

      if (displayList.isEmpty) {
        return const Center(
          child: CustomText(
            text: "No agreements found for this contractor type",
            textColor: whiteColor,
            textSize: 11,
          ),
        );
      }

      return Column(
        children: displayList.asMap().entries.map((entry) {
          final index = entry.key;
          final doc = entry.value;
          final acceptance = acceptances.agreementsMap?[doc.matchToKey ?? ""];
          final isAccepted = (acceptance != null &&
              acceptance.acceptances != null &&
              acceptance.acceptances!.any((a) => a.consent == true));

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: doc.title ?? "",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 0.5.h),
                        CustomText(
                          text: isAccepted
                              ? "Accepted on ${doc.updatedOn ?? ""}"
                              : "Updated On ${doc.updatedOn ?? ""}",
                          textColor: pinkColor.withOpacity(0.8),
                          textSize: 10,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (!isAccepted)
                        const Padding(
                          padding: EdgeInsets.only(right: 8.0),
                          child: Icon(
                            Icons.close,
                            color: Colors.red,
                            size: 18,
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(right: 8.0),
                          child: Icon(
                            Icons.check,
                            color: Colors.green,
                            size: 18,
                          ),
                        ),
                      CustomStrokeBtn(
                        onTap: () {
                          if (isAccepted || doc.url != null) {
                            _openDocumentDialog(context, doc, isAccepted);
                          }
                        },
                        title: "View",
                        width: 24.w,
                        height: 4.h,
                        textSize: 10,
                      ),
                      SizedBox(width: 2.w),
                      GestureDetector(
                        onTap: () {
                          if (isAccepted || doc.url != null) {
                            if (isAccepted) {
                              _downloadDocument(context, doc);
                            } else {
                              launchUrl(Uri.parse(doc.url!));
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: pinkColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.file_download_outlined,
                            color: whiteColor,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (index < displayList.length - 1)
                Divider(
                  color: pinkColor.withOpacity(0.3),
                  height: 3.h,
                ),
            ],
          );
        }).toList(),
      );
    });
  }

  String? _formatDate(String? date) {
    if (date == null || date.isEmpty) return null;
    if (date.contains("T")) {
      return date.split("T")[0]; // "2026-03-07"
    }
    return date;
  }

  void _openDocumentDialog(
      BuildContext context, AgreementDocumentModel doc, bool isAccepted) async {
    CustomWidgets.showLoader();
    try {
      Uint8List bytes;
      if (isAccepted) {
        final contractorId =
            controller.contractorAgreementsModel.value.contractorId;
        final pdfBytes = await ApiService.getContractPDF(
          pdfType: doc.matchToKey ?? "",
          contractorId: contractorId ?? "",
        );
        if (pdfBytes != null) {
          bytes = Uint8List.fromList(pdfBytes);
        } else {
          throw Exception("No data received from contract service");
        }
      } else {
        final response = await Dio().get(
          doc.url ?? "",
          options: Options(responseType: ResponseType.bytes),
        );
        bytes = response.data;
      }
      if (!context.mounted) return;
      CustomWidgets.hideLoader();

      _showPdfDialog(context, doc, bytes);
    } catch (e) {
      if (!context.mounted) return;
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to load document: $e");
    }
  }

  void _downloadDocument(
      BuildContext context, AgreementDocumentModel doc) async {
    CustomWidgets.showLoader();
    try {
      final contractorId =
          controller.contractorAgreementsModel.value.contractorId;
      final pdfBytes = await ApiService.getContractPDF(
        pdfType: doc.matchToKey ?? "",
        contractorId: contractorId ?? "",
      );

      if (pdfBytes != null) {
        final tempDir = await getTemporaryDirectory();
        final fileName =
            "${doc.matchToKey}_${DateTime.now().millisecondsSinceEpoch}.pdf";
        final file = File("${tempDir.path}/$fileName");
        await file.writeAsBytes(pdfBytes);

        if (!context.mounted) return;
        CustomWidgets.hideLoader();
        await OpenFilex.open(file.path);
      } else {
        throw Exception("No data received from contract service");
      }
    } catch (e) {
      if (!context.mounted) return;
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: "Failed to download document: $e");
    }
  }

  void _showPdfDialog(
      BuildContext context, AgreementDocumentModel doc, Uint8List bytes) {
    int totalPages = 0;
    int currentPage = 1;
    final PdfViewerController pdfViewerController = PdfViewerController();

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
                                Navigator.pop(ctx);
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
                                    });
                                  },
                                  onPageChanged: (details) {
                                    setModalState(() {
                                      currentPage = details.newPageNumber;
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
                      const SizedBox(height: 16),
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
}
