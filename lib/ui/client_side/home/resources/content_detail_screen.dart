import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:dio/dio.dart' as Dio;


class ContentDetailScreen extends StatefulWidget {
  const ContentDetailScreen({super.key});

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    border:
                    Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  children: [
                    CustomText(
                      text:
                      submittedEventsController.resourcesModel.value.eventName ??
                          "",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                    CustomText(
                      text:
                      "Client: ${submittedEventsController.resourcesModel.value
                          .positionName ?? ""}",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                    CustomText(
                      text:
                      "Crew Lead : ${submittedEventsController.resourcesModel.value
                          .venue ?? ""}",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomText(
                text: submittedEventsController.index.value == 0
                    ? 'Power Point Presentations'
                    : submittedEventsController.index.value == 1
                    ? 'Video Files'
                    : submittedEventsController.index.value == 2
                    ? 'Audio Files'
                    : 'Others',
                textAlign: TextAlign.start,
                textColor: greenColor,
                fontWeight: FontWeight.w600,
                textSize: 17,
              ),
              SizedBox(
                height: 2.h,
              ),
              Expanded(
                child: Obx(() {
                  int listIndex = submittedEventsController.index.value;

                  List<ContentModel> list = listIndex == 0
                      ? submittedEventsController.pptList
                      : listIndex == 1
                      ? submittedEventsController.videoList
                      : listIndex == 2
                      ? submittedEventsController.musicList
                      : submittedEventsController.otherList;

                  return ListView.builder(
                      shrinkWrap: true,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        ContentModel contentModel = list[index];
                        return InkWell(
                          onTap: () async {
                            // _launchURL(contentModel.url??"");
                            submittedEventsController
                                .showDownloadDialog(contentModel);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                                color: index.isEven
                                    ? whiteColor.withAlpha(30)
                                    : Colors.transparent,
                                border: Border.all(
                                    color: whiteColor.withAlpha(30),
                                    width: 1.5),
                                borderRadius: BorderRadius.circular(5)),
                            child: Row(
                              children: [
                                Image(
                                  image: listIndex == 0
                                      ? const AssetImage(
                                      "assets/images/ic_powerpoint.png")
                                      : listIndex == 1
                                      ? const AssetImage(
                                      "assets/images/ic_video.png")
                                      : listIndex == 2
                                      ? const AssetImage(
                                      "assets/images/ic_music.png")
                                      : const AssetImage(
                                      "assets/images/ic_folder.png"),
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
                                    )),
                                Expanded(
                                    child: CustomText(
                                      text: contentModel.uploadDate != null
                                          ? "Added: " +
                                          CustomWidgets
                                              .formattedStringDateTimeWithFormatIOS(
                                              contentModel.uploadDate ?? "",
                                              "dd MMM, yyyy")
                                          : '',
                                      textAlign: TextAlign.end,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 10,
                                    ))
                              ],
                            ),
                          ),
                        );
                      });
                }),
              ),
              /// Temporary Remove
              CustomButton(
                  onTap: () async {
                    int listIndex = submittedEventsController.index.value;
                    List<String> allowedExt = listIndex == 0
                        ? ["pptx"]
                        : listIndex == 1
                        ? ["mp4"]
                        : listIndex == 2
                        ? ['mp3']
                        : ["mp3", "ppt", "mp4", "jpg", "png"];

                    FilePickerResult? result =
                    await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowMultiple: false,
                      allowedExtensions: allowedExt,
                    );

                    if (result != null) {
                      File file =
                      File(result.files.single.path ?? "");
                      String fileType = file.path
                          .split('.')
                          .last;

                      print(fileType);

                      if (submittedEventsController.index.value == 0) {
                        if (fileType != "pptx") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only pptx files");
                          return;
                        }
                      }
                      if (submittedEventsController.index.value == 1) {
                        if (fileType != "mp4") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only mp4 files");
                          return;
                        }
                      }
                      if (submittedEventsController.index.value == 2) {
                        if (fileType != "mp3") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only mp3 files");
                          return;
                        }
                      }
                      if (submittedEventsController.index.value == 3) {
                        if (fileType != "mp3" && fileType != "ppt" &&
                            fileType != "mp4" && fileType != "jpg" &&
                            fileType != "png") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only mp3, ppt, mp4, jpg, png files");
                          return;
                        }
                      }


                      Dio.FormData formData = Dio.FormData.fromMap({
                        "files": Dio.MultipartFile.fromFileSync(file.path,
                            filename: file.path
                                .split('/')
                                .last),
                      });
                      CustomWidgets.showLoader();
                      await DioClient()
                          .patchMultipartApi(
                          "${ApiUrls.uploadContentFiles}/${submittedEventsController.eventId.value}",
                          formData)
                          .then((value) {
                        Get.back();
                        if (value != null) {
                          var response = SingleResponse<ContentModel>.fromJson(
                            value.data,
                                (json) => ContentModel.fromJson(json),
                          );
                          if (response.success ?? false) {
                            submittedEventsController.hitGetContentApi();
                          } else {
                            CustomWidgets.errorSnackBar(
                                content: response.message.toString());
                          }
                        }
                      });
                    }
                  },
                  color: greenColor,
                  title: submittedEventsController.index.value == 0
                      ? 'Upload Presentation'
                      : submittedEventsController.index.value == 1
                      ? 'Upload Video'
                      : submittedEventsController.index.value == 2
                      ? 'Upload Audio'
                      : 'Upload File'),
              SizedBox(
                height: 2.h,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $uri';
    }
  }
}
