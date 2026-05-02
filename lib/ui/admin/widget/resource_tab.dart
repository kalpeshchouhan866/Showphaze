import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'dart:io';
import 'package:showphaze/network/model/content_model.dart';
import 'package:dio/dio.dart' as Dio;

import 'package:file_picker/file_picker.dart';
import 'package:showphaze/ui/admin/controllers/admin_approved_event_resource_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/common_models/single_model.dart';

class EstimateRequestResourceTab extends StatelessWidget {
  final TabController tabController1;
  final AdminEventResourceController adminEventResourceController;
  final dynamic eventData;
  const EstimateRequestResourceTab(
      {super.key,
      required this.tabController1,
      required this.adminEventResourceController,
      required this.eventData});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height,
        ),
        child: IntrinsicHeight(
            child: Column(children: [
          Container(
            height: 5.5.h,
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
                controller: tabController1,
                onTap: (index) {
                  if (index == 0) {
                    adminEventResourceController.hitGetScheduleApi(
                        eventId: eventData.sId);
                  } else {
                    // adminEventResourceController.eventId.value = eventData.sId!;
                    adminEventResourceController.hitGetContentApi(
                        eventId: eventData.sId);
                  }
                },
                tabs: const [
                  Tab(
                    text: 'Schedule/Run of Show',
                  ),
                  Tab(
                    text: 'Content',
                  ),
                ]),
          ),
          SizedBox(
            height: 2.h,
          ),
          Expanded(
              child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            controller: tabController1,
            children: [
              Column(
                children: [
                  Expanded(child: commonList()),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: CustomButton(
                      onTap: () async {
                        FilePickerResult? result =
                            await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowMultiple: false,
                          allowedExtensions: [
                            "xlsx",
                            "pdf",
                            "xls",
                            "doc",
                            "docx",
                            "txt",
                            "word",
                            "mp4",
                            "avi",
                            "mov",
                            "mp3",
                            "wav",
                            "aac",
                            "flac",
                            "png",
                          ],
                        );

                        if (result != null) {
                          File file = File(result.files.single.path ?? "");

                          String fileType = file.path.split('.').last;

                          if (fileType != "xlsx" &&
                              fileType != "pdf" &&
                              fileType != "xls" &&
                              fileType != "doc" &&
                              fileType != "docx" &&
                              fileType != "txt" &&
                              fileType != "word" &&
                              fileType != "mp4" &&
                              fileType != "avi" &&
                              fileType != "mov" &&
                              fileType != "mp3" &&
                              fileType != "wav" &&
                              fileType != "aac" &&
                              fileType != "flac") {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "Please upload only excel, word, text, pdf, video, and audio files");
                            return;
                          }

                          Dio.FormData formData = Dio.FormData.fromMap({
                            "files": Dio.MultipartFile.fromFileSync(
                              file.path,
                              filename: file.path.split('/').last,
                            ),
                          });
                          CustomWidgets.showLoader();
                          await DioClient()
                              .patchMultipartApi(
                                  "${ApiUrls.uploadScheduleFiles}/${eventData.sId}",
                                  formData)
                              .then((value) {
                            Get.back();
                            if (value != null) {
                              var response =
                                  SingleResponse<ContentModel>.fromJson(
                                value.data,
                                (json) => ContentModel.fromJson(json),
                              );
                              if (response.success ?? false) {
                                adminEventResourceController.hitGetScheduleApi(
                                    eventId: eventData.sId);
                              } else {
                                CustomWidgets.errorSnackBar(
                                    content: response.message.toString());
                              }
                            }
                          });
                        }
                      },
                      color: greenColor,
                      title: 'Upload Document',
                    ),
                  )
                ],
              ),
              Column(
                children: [
                  Expanded(child: commonList1()),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: CustomButton(
                      onTap: () async {
                        FilePickerResult? result =
                            await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowMultiple: true,
                          allowedExtensions: [
                            "xlsx",
                            "pdf",
                            "xls",
                            "doc",
                            "docx",
                            "txt",
                            "word",
                            "mp4",
                            "avi",
                            "mov",
                            "mp3",
                            "wav",
                            "aac",
                            "flac",
                            "png",
                          ],
                        );

                        if (result != null) {
                          if (result.files.length > 5) {
                            CustomWidgets.errorSnackBar(
                                content:
                                    "You can upload a maximum of 5 files at a time");
                            return;
                          }
                          Dio.FormData formData = Dio.FormData();
                          for (var file in result.files) {
                            String fileType = file.path!.split('.').last;

                            if (fileType != "xlsx" &&
                                fileType != "pdf" &&
                                fileType != "xls" &&
                                fileType != "doc" &&
                                fileType != "docx" &&
                                fileType != "txt" &&
                                fileType != "mp4" &&
                                fileType != "mkv" &&
                                fileType != "avi" &&
                                fileType != "mov" &&
                                fileType != "wmv" && // Video formats
                                fileType != "mp3" &&
                                fileType != "wav" &&
                                fileType != "aac" &&
                                fileType != "flac" &&
                                fileType != "ogg") {
                              // Show error if the file is not allowed
                              showDialog(
                                context: Get.context!,
                                builder: (_) => AlertDialog(
                                  contentPadding: EdgeInsets.zero,
                                  insetPadding: EdgeInsets.zero,
                                  backgroundColor: Colors.black,
                                  content: Container(
                                    width: double.infinity,
                                    height: 20.h,
                                    margin: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: blackColor,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      children: [
                                        const CustomText(
                                          text: "Invalid file format",
                                          textColor: whiteColor,
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        const CustomText(
                                          text:
                                              "Please upload only audio, video, excel, word, text, and pdf files",
                                          textColor: whiteColor,
                                          textAlign: TextAlign.center,
                                          textSize: 12,
                                        ),
                                        SizedBox(
                                          height: 2.5.h,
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
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }

                            formData.files.add(MapEntry(
                              "files",
                              Dio.MultipartFile.fromFileSync(
                                file.path!,
                                filename: file.path!.split('/').last,
                              ),
                            ));
                          }
                          CustomWidgets.showLoader();
                          await DioClient()
                              .patchMultipartApi(
                                  "${ApiUrls.uploadContentFiles}/${eventData.sId}",
                                  formData)
                              .then((value) {
                            Get.back();

                            if (value != null) {
                              var response =
                                  SingleResponse<ContentModel>.fromJson(
                                value.data,
                                (json) => ContentModel.fromJson(json),
                              );
                              if (response.success ?? false) {
                                adminEventResourceController.hitGetContentApi(
                                    eventId: eventData.sId);
                              } else {
                                CustomWidgets.errorSnackBar(
                                    content: response.message.toString());
                              }
                            }
                          });
                        }
                      },
                      color: greenColor,
                      title: 'Upload Document',
                    ),
                  )
                ],
              )
            ],
          )),
        ])));
  }

  commonList1() {
    return Obx(
      () => adminEventResourceController.contentList.isNotEmpty
          ? ListView.builder(
              shrinkWrap: true,
              itemCount: adminEventResourceController.contentList.length,
              itemBuilder: (context, index) {
                ContentModel contentModel =
                    adminEventResourceController.contentList[index];
                String fileName = contentModel.fileName ?? "";
                return InkWell(
                  onTap: () {
                    adminEventResourceController.index.value = index;
                    adminEventResourceController
                        .showDownloadDialog(contentModel);
                  },
                  // onLongPress: () => _showDialogDelete(contentModel, index, 2),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: index.isEven
                            ? whiteColor.withAlpha(30)
                            : Colors.transparent,
                        border: Border.all(
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5)),
                    child: Row(
                      children: [
                        Image(
                          image: AssetImage(
                            fileName.contains(".doc") ||
                                    fileName.contains(".docx")
                                ? "assets/images/ic_doc.png"
                                : fileName.contains(".pdf")
                                    ? "assets/images/ic_pdf.png"
                                    : fileName.contains(".txt")
                                        ? "assets/images/ic_txt.png"
                                        : fileName.contains(".mp4") ||
                                                fileName.contains(".avi") ||
                                                fileName.contains(".mov")
                                            ? "assets/images/ic_video.png"
                                            : fileName.contains(".png")
                                                ? "assets/images/ic_png.png"
                                                : fileName.contains(".mp3") ||
                                                        fileName
                                                            .contains(".wav") ||
                                                        fileName
                                                            .contains(".aac") ||
                                                        fileName
                                                            .contains(".flac")
                                                    ? "assets/images/ic_audio.png"
                                                    : "assets/images/ic_excel.png",
                          ),
                          height: 4.h,
                        ),
                        SizedBox(
                          width: 4.w,
                        ),
                        Expanded(
                          child: CustomText(
                            text: contentModel.fileName ?? '',
                            textAlign: TextAlign.start,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              })
          : const Center(
              child: CustomText(
                text: "No Files uploaded",
                textColor: whiteColor,
                fontWeight: FontWeight.w500,
                textSize: 12,
                textAlign: TextAlign.center,
              ),
            ),
    );
  }

  commonList() {
    return Obx(() => adminEventResourceController.scheduleList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: adminEventResourceController.scheduleList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  adminEventResourceController.scheduleList[index];
              String fileName = contentModel.fileName ?? "";

              return InkWell(
                onTap: () {
                  adminEventResourceController.showDownloadDialog(contentModel);
                },
                // onLongPress: () => _showDialogDelete(contentModel, index, 1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? whiteColor.withAlpha(30)
                        : Colors.transparent,
                    border:
                        Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage(
                          fileName.contains(".doc") ||
                                  fileName.contains(".docx")
                              ? "assets/images/ic_doc.png"
                              : fileName.contains(".pdf")
                                  ? "assets/images/ic_pdf.png"
                                  : fileName.contains(".txt")
                                      ? "assets/images/ic_txt.png"
                                      : fileName.contains(".mp4") ||
                                              fileName.contains(".avi") ||
                                              fileName.contains(".mov")
                                          ? "assets/images/ic_video.png"
                                          : fileName.contains(".png")
                                              ? "assets/images/ic_png.png"
                                              : fileName.contains(".mp3") ||
                                                      fileName
                                                          .contains(".wav") ||
                                                      fileName
                                                          .contains(".aac") ||
                                                      fileName.contains(".flac")
                                                  ? "assets/images/ic_audio.png"
                                                  : "assets/images/ic_excel.png",
                        ),
                        height: 4.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.fileName ?? '',
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.uploadDate != null
                              ? "Added: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(contentModel.uploadDate ?? "", "E MM/dd/yyyy")}"
                              : '',
                          textAlign: TextAlign.end,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          )
        : const Center(
            child: CustomText(
              text: "No Files uploaded",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 12,
              textAlign: TextAlign.center,
            ),
          ));
  }
}
