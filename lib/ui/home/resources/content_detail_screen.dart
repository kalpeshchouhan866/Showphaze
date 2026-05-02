import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'controller/resorcues_controller.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ContentDetailScreen extends StatefulWidget {
  const ContentDetailScreen({super.key});

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final resourcesController = Get.put(ResourcesController());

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
      body: CustomBackgroundContainer(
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
                          resourcesController.resourcesModel.value.eventName ??
                              "",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                    CustomText(
                      text:
                          "Client: ${resourcesController.resourcesModel.value.positionName ?? ""}",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                    CustomText(
                      text:
                          "Crew Lead : ${resourcesController.resourcesModel.value.venue ?? ""}",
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
                text: resourcesController.index.value == 0
                    ? 'Power Point Presentations'
                    : resourcesController.index.value == 1
                        ? 'Video Files'
                        : resourcesController.index.value == 2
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
                  int listIndex = resourcesController.index.value;

                  List<ContentModel> list = listIndex == 0
                      ? resourcesController.pptList
                      : listIndex == 1
                          ? resourcesController.videoList
                          : listIndex == 2
                              ? resourcesController.musicList
                              : resourcesController.otherList;

                  return ListView.builder(
                      shrinkWrap: true,
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        ContentModel contentModel = list[index];
                        return InkWell(
                          onTap: () async {
                            // _launchURL(contentModel.url??"");
                            resourcesController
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
                                      ? "Added: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(contentModel.uploadDate ?? "", "E MM/dd/yyyy")}"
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
              /*CustomButton(
                  onTap: () async {
                    int listIndex = resourcesController.index.value;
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

                      log(fileType);

                      if (resourcesController.index.value == 0) {
                        if (fileType != "pptx") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only pptx files");
                          return;
                        }
                      }
                      if (resourcesController.index.value == 1) {
                        if (fileType != "mp4") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only mp4 files");
                          return;
                        }
                      }
                      if (resourcesController.index.value == 2) {
                        if (fileType != "mp3") {
                          CustomWidgets.errorSnackBar(
                              content:
                              "Please upload only mp3 files");
                          return;
                        }
                      }
                      if (resourcesController.index.value == 3) {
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
                          ApiUrls.uploadContentFiles +
                              "/${resourcesController.resourcesId.value}",
                          formData)
                          .then((value) {
                        Get.back();
                        if (value != null) {
                          var response = SingleResponse<ContentModel>.fromJson(
                            value.data,
                                (json) => ContentModel.fromJson(json),
                          );
                          if (response.success ?? false) {
                            resourcesController.hitGetContentApi();
                          } else {
                            CustomWidgets.errorSnackBar(
                                content: response.message.toString());
                          }
                        }
                      });
                    }
                  },
                  color: greenColor,
                  title: resourcesController.index.value == 0
                      ? 'Upload Presentation'
                      : resourcesController.index.value == 1
                      ? 'Upload Video'
                      : resourcesController.index.value == 2
                      ? 'Upload Audio'
                      : 'Upload File'),
              SizedBox(
                height: 2.h,
              ),*/
            ],
          ),
        ),
      ),
    );
  }

}
