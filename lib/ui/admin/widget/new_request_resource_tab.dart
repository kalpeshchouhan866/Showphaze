import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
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

class NewRequestResourceTab extends StatelessWidget {
  final TabController tabController1;
  final AdminEventResourceController approvedEventResourceController;
  final dynamic eventData;
  NewRequestResourceTab(
      {super.key,
      required this.tabController1,
      required this.approvedEventResourceController,
      required this.eventData});

  // List of allowed file extensions
  final List<String> allowedExtensions = [
    "xlsx", "pdf", "xls", "doc", "docx", "txt", "png",
    "mp4", "mkv", "avi", "mov", "wmv", // Video formats
    "mp3", "wav", "aac", "flac", "ogg" // Audio formats
  ];

  // Maximum file size - 25MB
  final int maxFileSizeInBytes = 25 * 1024 * 1024; // 25MB in bytes

  // Validate file extensions
  bool isValidFileExtension(String filePath) {
    String extension = filePath.split('.').last.toLowerCase();
    return allowedExtensions.contains(extension);
  }

  // Validate file size
  bool isValidFileSize(PlatformFile file) {
    return file.size <= maxFileSizeInBytes;
  }

  // Show invalid file format dialog
  void showInvalidFileDialog(String message) {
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
                text: "Invalid File",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: message,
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
                      title: "OK",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Handle file upload
  Future<void> handleFileUpload(
      {required String apiEndpoint, required int fileType}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: allowedExtensions,
    );

    if (result == null || result.files.isEmpty) return;

    // Check maximum number of files
    if (result.files.length > 5) {
      CustomWidgets.errorSnackBar(
          content: "You can upload a maximum of 5 files at a time");
      return;
    }

    // Validate all files
    bool hasInvalidFiles = false;
    String errorMessage = "";

    for (var file in result.files) {
      // Check file extension
      if (!isValidFileExtension(file.path!)) {
        hasInvalidFiles = true;
        errorMessage =
            "Please upload only audio, video, excel, word, text, and pdf files";
        break;
      }

      // Check file size
      if (!isValidFileSize(file)) {
        hasInvalidFiles = true;
        errorMessage = "File size exceeds the 25MB limit: ${file.name}";
        break;
      }
    }

    if (hasInvalidFiles) {
      showInvalidFileDialog(errorMessage);
      return;
    }

    // Create form data with valid files
    Dio.FormData formData = Dio.FormData();
    for (var file in result.files) {
      formData.files.add(MapEntry(
        "files",
        Dio.MultipartFile.fromFileSync(
          file.path!,
          filename: file.path!.split('/').last,
        ),
      ));
    }

    CustomWidgets.showLoader();
    await DioClient().patchMultipartApi(apiEndpoint, formData).then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<ContentModel>.fromJson(
          value.data,
          (json) => ContentModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (fileType == 1) {
            approvedEventResourceController.hitGetScheduleApi(
                eventId: eventData.sId);
          } else {
            approvedEventResourceController.hitGetContentApi(
                eventId: eventData.sId);
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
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
                SizedBox(
                  child: RefreshIndicator(
                    backgroundColor: pinkColor,
                    color: whiteColor,
                    onRefresh: () async {
                      await approvedEventResourceController.hitGetScheduleApi(
                          eventId: eventData.sId);
                    },
                    child: Column(
                      children: [
                        Expanded(child: commonList()),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Obx(() => Row(
                                children: [
                                  Expanded(
                                    child: CustomButton(
                                      onTap: () async {
                                        await handleFileUpload(
                                            apiEndpoint:
                                                "${ApiUrls.uploadScheduleFiles}/${eventData.sId}",
                                            fileType: 1);
                                      },
                                      color: greenColor,
                                      title: 'Upload Document',
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.h,
                                  ),
                                  if (approvedEventResourceController
                                      .scheduleList.isNotEmpty)
                                    Expanded(
                                        child: CustomButton(
                                            onTap: () {
                                              _showDialog(() async {
                                                Get.back();
                                                CustomWidgets.showLoader();
                                                await DioClient().patch(
                                                  "${ApiUrls.deleteAllScheduleFiles}?eventId=${eventData.sId}",
                                                  {},
                                                ).then((value) {
                                                  Get.back();
                                                  approvedEventResourceController
                                                      .hitGetScheduleApi(
                                                          eventId:
                                                              eventData.sId);
                                                });
                                              }, "Are you sure you want to delete all file?");
                                            },
                                            color: redColor,
                                            title: "Delete All"))
                                ],
                              )),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  child: RefreshIndicator(
                    backgroundColor: pinkColor,
                    color: whiteColor,
                    onRefresh: () async {
                      await approvedEventResourceController.hitGetContentApi(
                          eventId: eventData.sId);
                    },
                    child: Column(
                      children: [
                        Expanded(child: commonList1()),
                        Align(
                            alignment: Alignment.bottomCenter,
                            child: Obx(() => Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        onTap: () async {
                                          await handleFileUpload(
                                              apiEndpoint:
                                                  "${ApiUrls.uploadContentFiles}/${eventData.sId}",
                                              fileType: 2);
                                        },
                                        color: greenColor,
                                        title: 'Upload Document',
                                      ),
                                    ),
                                    SizedBox(
                                      width: 1.h,
                                    ),
                                    if (approvedEventResourceController
                                        .contentList.isNotEmpty)
                                      Expanded(
                                          child: CustomButton(
                                              onTap: () {
                                                _showDialog(() async {
                                                  Get.back();
                                                  CustomWidgets.showLoader();
                                                  await DioClient().patch(
                                                    "${ApiUrls.deleteAllContentFiles}?eventId=${eventData.sId}",
                                                    {},
                                                  ).then((value) {
                                                    Get.back();
                                                    approvedEventResourceController
                                                        .hitGetContentApi(
                                                            eventId:
                                                                eventData.sId);
                                                  });
                                                }, "Are you sure you want to delete all file?");
                                              },
                                              color: redColor,
                                              title: "Delete All"))
                                  ],
                                )))
                      ],
                    ),
                  ),
                )
              ],
            )),
          ]))),
    );
  }

  commonList1() {
    return Obx(() => approvedEventResourceController.contentList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: approvedEventResourceController.contentList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  approvedEventResourceController.contentList[index];
              String fileName = contentModel.fileName ?? "";

              return InkWell(
                onTap: () {
                  approvedEventResourceController.showDownloadDialog(
                      contentModel); // Add download functionality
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
                      SizedBox(
                        width: 1.h,
                      ),
                      InkWell(
                        onTap: () {
                          _showDialog(() {
                            Get.back();
                            approvedEventResourceController.hitContentDeleteApi(
                                eventId: eventData.sId,
                                contentId: contentModel.sId);
                          }, "Are you sure you want to delete this file?");
                        },
                        child: Image(
                          image: const AssetImage(
                              "assets/images/ic_delete_admin.png"),
                          height: 4.2.h,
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
          ));
  }

  commonList() {
    return Obx(() => approvedEventResourceController.scheduleList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: approvedEventResourceController.scheduleList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  approvedEventResourceController.scheduleList[index];
              String fileName = contentModel.fileName ?? "";

              return InkWell(
                onTap: () {
                  approvedEventResourceController
                      .showDownloadDialog(contentModel);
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
                              ? "Added: ${CustomWidgets.formattedStringDates(contentModel.uploadDate ?? "")}"
                              : '',
                          textAlign: TextAlign.end,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                      SizedBox(
                        width: 1.h,
                      ),
                      InkWell(
                        onTap: () {
                          _showDialog(() {
                            Get.back();
                            approvedEventResourceController
                                .hitGetScheduleDeleteApi(
                                    contentId: contentModel.sId,
                                    eventId: eventData.sId);
                          }, "Are you sure you want to delete this file?");
                        },
                        child: Image(
                          image: const AssetImage(
                              "assets/images/ic_delete_admin.png"),
                          height: 4.2.h,
                        ),
                      ),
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

  void _showDialog(VoidCallback onTap, String title) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete File",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: title,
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
                    child: CustomButton(
                      onTap: onTap,
                      color: redColor,
                      title: "Delete",
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: CustomStrokeBtn(
                      onTap: () {
                        Get.back();
                      },
                      title: "Cancel",
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
