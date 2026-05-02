import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/non_harassment_video_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_safety_video_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class AdminSafetyAndNonHarassmentVideosScreen extends StatefulWidget {
  const AdminSafetyAndNonHarassmentVideosScreen({super.key});

  @override
  State<AdminSafetyAndNonHarassmentVideosScreen> createState() =>
      _AdminSafetyAndNonHarassmentVideosScreenState();
}

class _AdminSafetyAndNonHarassmentVideosScreenState
    extends State<AdminSafetyAndNonHarassmentVideosScreen> {
  final videoController = Get.put(AdminSafetyVideoController());

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController youtubeVideoLinkController =
      TextEditingController();

  bool? isFromContractor;
  @override
  void initState() {
    final arguments = Get.arguments;
    if (arguments != null && arguments['isFromContractor'] != null) {
      isFromContractor = arguments['isFromContractor'];
    } else {
      isFromContractor = false;
    }
    if (videoController.initialized) {
      videoController.getAllHarassmentVideoList.clear();
      videoController.page.value = 1;
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      videoController.hitGetAllHarassmentVideoApi();
    });
    super.initState();
  }

  TextEditingController searchController = TextEditingController();
  final List<String> options = ["All", '1099/W2', 'V.C.', '1099', 'W2'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 1.h,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Safety and non-harassment videos",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: searchController,
                            onSumbit: (value) {
                              if ((value ?? "").isNotEmpty) {
                                videoController
                                    .getAllHarassmentVideoSearchEnable
                                    .value = true;

                                videoController.page.value = 1;
                                videoController.hitGetAllHarassmentVideoApi(
                                  search: value ?? "",
                                );
                              } else {
                                videoController
                                    .getAllHarassmentVideoSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                videoController
                                    .getAllHarassmentVideoSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        if (!isFromContractor!)
                          SizedBox(
                            width: 2.w,
                          ),
                        if (!isFromContractor!)
                          InkWell(
                            onTap: () {
                              titleController.text = "";
                              descriptionController.text = "";
                              videoController.selectedContractorType.value = "";
                              youtubeVideoLinkController.text = "";
                              videoController.selectedVideo.value = File("");
                              videoController.uploadYotubeLink.value = false;

                              showAlertDialog(
                                  onTap: () async {
                                    if (titleController.text.isEmpty) {
                                      CustomWidgets.errorSnackBar(
                                          content: "Please enter video title");
                                      return;
                                    }
                                    if (descriptionController.text.isEmpty) {
                                      CustomWidgets.errorSnackBar(
                                          content:
                                              "Please enter video description");
                                      return;
                                    }
                                    if (videoController
                                        .selectedContractorType.value.isEmpty) {
                                      CustomWidgets.errorSnackBar(
                                          content:
                                              "Please select contractor type");
                                      return;
                                    }
                                    int videoDurationInSeconds = 0;
                                    if (videoController
                                        .uploadYotubeLink.value) {
                                      if (youtubeVideoLinkController
                                          .text.isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Please enter youtube link");
                                        return;
                                      }
                                      if (!_isValidYouTubeUrl(
                                          youtubeVideoLinkController.text)) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Please enter a valid YouTube link");
                                        return;
                                      }
                                      try {
                                        var yt = YoutubeExplode();
                                        var video = await yt.videos.get(
                                            youtubeVideoLinkController.text);
                                        videoDurationInSeconds =
                                            video.duration?.inSeconds ?? 0;
                                        yt.close();
                                      } catch (e) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Failed to get YouTube video duration");
                                        return;
                                      }
                                    } else {
                                      if (videoController
                                          .selectedVideo.value.path.isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Please select video file");
                                        return;
                                      }
                                      VideoPlayerController
                                          videoPlayerController =
                                          VideoPlayerController.file(
                                        videoController.selectedVideo.value,
                                      );
                                      await videoPlayerController.initialize();
                                      videoDurationInSeconds =
                                          videoPlayerController
                                              .value.duration.inSeconds;
                                    }

                                    Get.back();

                                    videoController.hitUploadNonHarassmentVideo(
                                        name: titleController.text,
                                        desc: descriptionController.text,
                                        contractorType: videoController
                                            .selectedContractorType.value,
                                        youtubeLink:
                                            youtubeVideoLinkController.text,
                                        videoDuration: videoDurationInSeconds,
                                        files: videoController
                                            .selectedVideo.value);
                                  },
                                  isFromEdit: false);
                              // addMessageTemplateController.text = "";
                              // _showTextMessageAddAndEditTemplate(isFromEdit: false);
                            },
                            child: Container(
                              height: 48, // Fixed height in logical pixels
                              width: 48,
                              margin: const EdgeInsets.only(bottom: 5),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF00FF),
                                      Color(0xFF8F00FF),
                                    ],
                                    begin: FractionalOffset(0.0, 0.0),
                                    end: FractionalOffset(1.0, 0.0),
                                    stops: [0.0, 1.0],
                                    tileMode: TileMode.clamp),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.add,
                                  color: whiteColor,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Expanded(child: videoTile())
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAlertDialog(
      {required VoidCallback onTap, required bool isFromEdit}) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Wrap(
          children: [
            Obx(() {
              var matchingContractorType = options.firstWhere(
                (type) =>
                    type.toLowerCase() ==
                    videoController.selectedContractorType.value.toLowerCase(),
                orElse: () => "",
              );
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pinkColor, width: 1)),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CustomText(
                        text: isFromEdit ? "Update Fields" : "Upload New Video",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomTextField(
                      controller: titleController,
                      heading: "Video Title",
                      hintText: "Type here",
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    CustomTextField(
                      controller: descriptionController,
                      heading: "Description",
                      hintText: "Type here",
                      maxLength: 150,
                      maxLines: 3,
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    const CustomText(
                      text: "Manage access:",
                      textColor: whiteColor,
                      textSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                    SizedBox(
                      height: .5.h,
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: whiteColor)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton2<String>(
                          isDense: true,
                          value: matchingContractorType.isNotEmpty
                              ? matchingContractorType
                              : null,
                          dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                              border: Border.all(color: whiteColor),
                              borderRadius: BorderRadius.circular(8),
                              color:
                                  Colors.black, // Background color for dropdown
                            ),
                          ),
                          items: options.map((item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: CustomText(
                                text: item,
                                textSize: 10,
                                textColor: whiteColor,
                              ),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            videoController.selectedContractorType.value =
                                value!;
                          },
                          hint: const Text(
                            "Select contractor type",
                            style: TextStyle(color: Colors.grey),
                          ),
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    if (!isFromEdit)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            customSwitch(videoController.uploadYotubeLink.value,
                                (value) {
                              videoController.uploadYotubeLink.value = value;
                            }),
                            const CustomText(
                              text: "Upload YouTube link",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w300,
                            ),
                          ]),
                        ],
                      ),
                    if (!isFromEdit)
                      videoController.uploadYotubeLink.value
                          ? CustomTextField(
                              controller: youtubeVideoLinkController,
                              heading: "YouTube link",
                              hintText: "Type here",
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please enter a YouTube link";
                                }
                                final RegExp youtubeRegex = RegExp(
                                  r"^(https?:\/\/)?(www\.)?(youtube\.com\/(watch\?v=|embed\/|shorts\/)|youtu\.be\/)[a-zA-Z0-9_-]{11}",
                                  caseSensitive: false,
                                  multiLine: false,
                                );
                                if (!youtubeRegex.hasMatch(value)) {
                                  return "Please enter a valid YouTube URL";
                                }
                                return null;
                              },
                            )
                          : InkWell(
                              onTap: () async {
                                FilePickerResult? result =
                                    await FilePicker.platform.pickFiles(
                                  type: FileType.video,
                                );

                                if (result != null) {
                                  videoController.selectedVideo.value =
                                      File(result.files.single.path!);
                                }
                              },
                              child: Container(
                                width: double.infinity,
                                height: 14.h,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: pinkColor)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.cloud_upload,
                                      color: Colors.white,
                                      size: 60,
                                    ),
                                    const CustomText(
                                      text: "Upload file here",
                                      textSize: 9,
                                      textColor: whiteColor,
                                    ),
                                    SizedBox(
                                      height: .5.h,
                                    ),
                                    if (videoController.selectedVideo.value.path
                                        .split("/")
                                        .last
                                        .isNotEmpty)
                                      CustomText(
                                        textAlign: TextAlign.center,
                                        text: videoController
                                            .selectedVideo.value.path
                                            .split("/")
                                            .last,
                                        textSize: 9,
                                        textColor: whiteColor,
                                      )
                                  ],
                                ),
                              ),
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
                                title: "Cancel")),
                        SizedBox(
                          width: 2.h,
                        ),
                        Expanded(
                            child: CustomButton(
                                onTap: onTap, color: pinkColor, title: "Save")),
                      ],
                    )
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget videoTile() {
    return Obx(() {
      List<NonHarassmentVideoModel> getAllHarassmentVideoData =
          videoController.getAllHarassmentVideoSearchEnable.value
              ? videoController.getAllHarassmentVideoSearchList
              : videoController.getAllHarassmentVideoList;

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          videoController.page.value = 1;
          videoController.hitGetAllHarassmentVideoApi();
        },
        child: ListView.builder(
            controller: videoController.contractorsScroll,
            shrinkWrap: true,
            // itemExtent:
            //     (MediaQuery.of(context).size.height * 0.1).clamp(60.0, 150.0),
            itemCount: getAllHarassmentVideoData.length +
                (videoController.isLoadingMore.value ? 1 : 0),
            itemBuilder: (BuildContext context, int index) {
              if (index >= getAllHarassmentVideoData.length) {
                return videoController.isLoadingMore.value
                    ? const Center(child: CircularProgressIndicator())
                    : const SizedBox.shrink();
              }
              final video = getAllHarassmentVideoData[index];
              return InkWell(
                onTap: () {
                  if (video.video?.url != null) {
                    Get.toNamed(Routes.videoPlayerScreen, arguments: {
                      "videoUrl": video.video?.url ?? "",
                      "isFromContractor": isFromContractor,
                      "videoId": video.id
                    });
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: ListTile(
                    isThreeLine: true,
                    // minTileHeight: isTab()
                    //     ? 5.5.h
                    //     : 6.h, // Set appropriate height for phones

                    title: CustomText(
                      text: video.name ?? "",
                      textColor: whiteColor,
                      textSize: 11,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: video.description ?? "",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                        CustomText(
                          text:
                              "Uploaded at ${CustomWidgets.formattedStringDateAndTime(video.updatedAt ?? "", false)}",
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                      ],
                    ),

                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    trailing: !isFromContractor!
                        ? ThreeDotsButton(onTapDown: (tapDownDetails) {
                            showThreeOptionsDialog(
                                tapDownDetails.globalPosition, video);
                          })
                        : video.videoStatus!.isNotEmpty
                            ? Chip(
                                visualDensity: VisualDensity.compact,
                                backgroundColor: dimGray,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(60)),
                                padding: EdgeInsets.zero,
                                label: const CustomText(
                                  text: "✅ Watched",
                                  textColor: whiteColor,
                                  textSize: 11,
                                ),
                              )
                            : Tooltip(
                                decoration: BoxDecoration(
                                  color: blackColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                triggerMode: TooltipTriggerMode.tap,
                                richMessage: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "⚠ Please watch the full video",
                                      style: TextStyle(color: whiteColor),
                                    ),
                                  ],
                                ),
                                child: Chip(
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: dimGray,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(60)),
                                  padding: EdgeInsets.zero,
                                  label: const CustomText(
                                    text: "⏳ Pending",
                                    textColor: whiteColor,
                                    textSize: 11,
                                  ),
                                ),
                              ),
                  ),
                ),
              );
            }),
      );
    });
  }

  Widget customSwitch(bool value, Function(bool) onChanged) {
    return Transform.scale(
      scale: 0.70,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: pinkColor,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        activeTrackColor: whiteColor,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.white,
      ),
    );
  }

  showThreeOptionsDialog(dynamic offset, NonHarassmentVideoModel model) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              var isFromEdit = true;
              titleController.text = model.name ?? "";
              descriptionController.text = model.description ?? "";
              videoController.selectedContractorType.value =
                  model.contractorType ?? "";
              videoController.selectedVideo.value = File("");
              youtubeVideoLinkController.text = model.contractorType ?? "";
              if (model.video?.url != null) {
                final isFromYoutube =
                    _isValidYouTubeUrl(model.video?.url ?? "");
                if (isFromYoutube) {
                  videoController.uploadYotubeLink.value = true;
                } else {
                  videoController.uploadYotubeLink.value = false;
                }
              }
              showAlertDialog(
                  onTap: () {
                    if (titleController.text.isEmpty) {
                      CustomWidgets.errorSnackBar(
                          content: "Please enter video title");
                      return;
                    }
                    if (descriptionController.text.isEmpty) {
                      CustomWidgets.errorSnackBar(
                          content: "Please enter video description");
                      return;
                    }
                    if (videoController.selectedContractorType.value.isEmpty) {
                      CustomWidgets.errorSnackBar(
                          content: "Please select contractor type");
                      return;
                    }
                    if (isFromEdit == false) {
                      if (videoController.uploadYotubeLink.value) {
                        if (youtubeVideoLinkController.text.isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please enter youtube link");
                          return;
                        }
                        if (!_isValidYouTubeUrl(
                            youtubeVideoLinkController.text)) {
                          CustomWidgets.errorSnackBar(
                              content: "Please enter a valid YouTube link");
                          return;
                        }
                      } else {
                        if (videoController.selectedVideo.value.path.isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please select video file");
                          return;
                        }
                      }
                    }
                    Get.back();
                    videoController.hitUpdateNonHarassmentVideo(
                        name: titleController.text,
                        desc: descriptionController.text,
                        contractorType:
                            videoController.selectedContractorType.value ?? "",
                        videoId: model.id ?? "",
                        isFromEdit: isFromEdit,
                        files: videoController.selectedVideo.value,
                        youtubeLink: youtubeVideoLinkController.text);
                  },
                  isFromEdit: isFromEdit);
            },
            child: Row(
              children: [
                Icon(
                  Icons.edit,
                  color: pinkColor,
                  size: isTab() ? 30 : 24,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Edit",
                  textColor: pinkColor,
                  textSize: isTab() ? 4.sp : 8.sp,
                ),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () async {
              Get.back();
              CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    Get.back();
                    videoController.hitDeleteNonHarassmentVideo(
                        videoId: model.id ?? "");
                    // configurationController.hitDeleteMessageTemplateApi(messageId: model.id ?? "");
                  },
                  title: "Delete Message",
                  subTitle: "Are you sure you want to delete this video?");
            },
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.delete,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                    text: "Delete",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp),
              ],
            ),
          ),
        ]);
  }

  bool _isValidYouTubeUrl(String url) {
    final RegExp regex = RegExp(
      r'^(https?\:\/\/)?(www\.youtube\.com|youtu\.?be)\/.+$',
      caseSensitive: false,
      multiLine: false,
    );
    return regex.hasMatch(url);
  }
}
