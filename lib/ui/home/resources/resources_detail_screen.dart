import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/home/resources/controller/resorcues_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/widgets/custom_background_container.dart';

class ResourceDetailScreen extends StatefulWidget {
  const ResourceDetailScreen({super.key});

  @override
  State<ResourceDetailScreen> createState() => _ResourceDetailScreenState();
}

class _ResourceDetailScreenState extends State<ResourceDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final resourcesController = Get.put(ResourcesController());

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });

    resourcesController.hitGetScheduleApi();
    resourcesController.hitGetContentApi();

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
                          "Position: ${resourcesController.resourcesModel.value.positionName ?? ""}",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                    CustomText(
                      text:
                          "Venue : ${resourcesController.resourcesModel.value.venue ?? ""}",
                      textColor: whiteColor,
                      textAlign: TextAlign.center,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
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
                    controller: tabController,
                    onTap: (index) {
                      // if (index == 0) {
                      //   resourcesController.hitGetScheduleApi();
                      // } else {
                      //   resourcesController.hitGetContentApi();
                      // }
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
                      controller: tabController,
                      children: [
                    Column(
                      children: [
                        Expanded(child: commonList()),

                        /// Temporary Remove
                        /*CustomButton(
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
                                    "word"
                                  ],
                                );

                                if (result != null) {
                                  File file =
                                      File(result.files.single.path ?? "");

                                  String fileType = file.path.split('.').last;

                                  log(fileType);

                                  if (fileType != "xlsx" &&
                                      fileType != "pdf" &&
                                      fileType != "xls" &&
                                      fileType != "doc" &&
                                      fileType != "docx" &&
                                      fileType != "txt" &&
                                      fileType != "word") {
                                    CustomWidgets.errorSnackBar(
                                        content:
                                            "Please upload only excel, word, text and pdf files");
                                    return;
                                  }

                                  Dio.FormData formData = Dio.FormData.fromMap({
                                    "files": Dio.MultipartFile.fromFileSync(
                                        file.path,
                                        filename: file.path.split('/').last),
                                  });
                                  CustomWidgets.showLoader();
                                  await DioClient()
                                      .patchMultipartApi(
                                          ApiUrls.uploadScheduleFiles +
                                              "/${resourcesController.resourcesId.value}",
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
                                        resourcesController.hitGetScheduleApi();
                                      } else {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                response.message.toString());
                                      }
                                    }
                                  });
                                }
                              },
                              color: greenColor,
                              title: 'Upload Document'),
                          SizedBox(
                            height: 2.h,
                          )*/
                      ],
                    ),
                    commonList1()
                  ])),
            ],
          ),
        ),
      ),
    );
  }

  commonList() {
    if (resourcesController.scheduleList.isEmpty) {
      return const Center(
        child: CustomText(
          text: "No Schedule/Run of Show available",
          textColor: whiteColor,
          fontWeight: FontWeight.w500,
          textSize: 12,
        ),
      );
    }
    return Obx(() => ListView.builder(
          shrinkWrap: true,
          itemCount: resourcesController.scheduleList.length,
          itemBuilder: (context, index) {
            ContentModel contentModel = resourcesController.scheduleList[index];
            String fileName = contentModel.fileName ?? "";

            return InkWell(
              onTap: () {
                resourcesController.showDownloadDialog(contentModel);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                        fileName.contains(".doc") || fileName.contains(".docx")
                            ? "assets/images/ic_doc.png"
                            : fileName.contains(".pdf")
                                ? "assets/images/ic_pdf.png"
                                : fileName.contains(".png")
                                    ? "assets/images/ic_png.png"
                                    : fileName.contains(".txt")
                                        ? "assets/images/ic_txt.png"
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
        ));
  }

  commonList1() {
    return Obx(() {
      List<Map<String, dynamic>> categories = [];
      if (resourcesController.pptList.isNotEmpty) {
        categories.add({'name': 'Power Point Presentations', 'index': 0});
      }
      if (resourcesController.videoList.isNotEmpty) {
        categories.add({'name': 'Video Files', 'index': 1});
      }
      if (resourcesController.musicList.isNotEmpty) {
        categories.add({'name': 'Audio Files', 'index': 2});
      }
      if (resourcesController.otherList.isNotEmpty) {
        categories.add({'name': 'Others', 'index': 3});
      }
      if (categories.isEmpty) {
        return const Center(
          child: CustomText(
            text: "No Content available",
            textColor: whiteColor,
            fontWeight: FontWeight.w500,
            textSize: 12,
          ),
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          var cat = categories[index];
          return InkWell(
            onTap: () {
              resourcesController.index.value = cat['index'];
              Get.toNamed(Routes.contentDetailScreen);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: index.isEven
                    ? whiteColor.withAlpha(30)
                    : Colors.transparent,
                border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  Image(
                    image: AssetImage(_getIconForIndex(cat['index'])),
                    height: 4.h,
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: CustomText(
                      text: cat['name'],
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
        },
      );
    });
  }

  String _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return "assets/images/ic_powerpoint.png";
      case 1:
        return "assets/images/ic_video.png";
      case 2:
        return "assets/images/ic_music.png";
      case 3:
        return "assets/images/ic_folder.png";
      default:
        return "assets/images/ic_folder.png";
    }
  }
}
