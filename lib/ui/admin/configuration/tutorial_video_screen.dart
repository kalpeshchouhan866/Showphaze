import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/tutorial_video_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/configuration/controller/tutorial_video_controller.dart';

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
import 'package:showphaze/network/model/user_model.dart' as UserModels;

class TutorialVideoScreen extends StatefulWidget {
  const TutorialVideoScreen({super.key});

  @override
  State<TutorialVideoScreen> createState() => _TutorialVideoScreenState();
}

class _TutorialVideoScreenState extends State<TutorialVideoScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController youtubeVideoLinkController =
      TextEditingController();
  final videoController = Get.put(TutorialVideoController());
  UserModels.UserModel? userModel;
  // bool? isFromContractor;
  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      videoController.hitGetAllTutorialVideoApi();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      videoController.getAllTutorialVideoSearchEnable.value = false;
    });
    userModel = Get.find<Storage>().restoreUserData();

    super.initState();
  }

  TextEditingController searchController = TextEditingController();
  final List<String> options = ["Client", 'Admin', 'Coordinator', 'Contractor'];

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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: CustomText(
                        text: "Tutorial Video",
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
                                videoController.getAllTutorialVideoSearchEnable
                                    .value = true;

                                videoController.page.value = 1;
                                videoController.hitGetAllTutorialVideoApi(
                                  search: value ?? "",
                                );
                              } else {
                                videoController.getAllTutorialVideoSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if ((value ?? "").isNotEmpty) {
                              } else {
                                videoController.getAllTutorialVideoSearchEnable
                                    .value = false;
                              }
                              return null;
                            },
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        // if (!isFromContractor!)
                        if (userModel?.userRole == "superAdmin" ||
                            userModel?.userRole == "admin")
                          SizedBox(
                            width: 2.w,
                          ),
                        if (userModel?.userRole == "superAdmin" ||
                            userModel?.userRole == "admin")
                          InkWell(
                            onTap: () {
                              titleController.text = "";
                              descriptionController.text = "";
                              // videoController.selectedContractorType.value = "";
                              youtubeVideoLinkController.text = "";
                              videoController.selectedAccessUser.value = [
                                "Super Admin",
                                "Admin"
                              ];

                              // videoController.selectedVideo.value = File("");
                              // videoController.uploadYotubeLink.value = false;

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
                                    // if (videoController
                                    //     .selectedContractorType.value.isEmpty) {
                                    //   CustomWidgets.errorSnackBar(
                                    //       content:
                                    //           "Please select contractor type");
                                    //   return;
                                    // }

                                    if (videoController
                                        .selectedVideo.value.path.isEmpty) {
                                      CustomWidgets.errorSnackBar(
                                          content: "Please select video file");
                                      return;
                                    }
                                    VideoPlayerController
                                        videoPlayerController =
                                        VideoPlayerController.file(
                                      videoController.selectedVideo.value,
                                    );
                                    await videoPlayerController.initialize();

                                    Get.back();

                                    videoController.hitUploadTutorialVideo(
                                        name: titleController.text,
                                        desc: descriptionController.text,
                                        userType:
                                            videoController.selectedAccessUser,
                                        youtubeLink:
                                            youtubeVideoLinkController.text,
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
            // var matchingContractorType = options.firstWhere(
            //   (type) =>
            //       type.toLowerCase() ==
            //       videoController.selectedContractorType.value.toLowerCase(),
            //   orElse: () => "",
            // );
            Obx(
              () => Container(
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
                        text: isFromEdit
                            ? "Update Fields"
                            : "Upload Tutorial Video",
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
                      child: Stack(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton2<String>(
                                isDense: true,
                                dropdownStyleData: DropdownStyleData(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: whiteColor),
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.black,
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
                                  videoController.selectedAccessUser
                                      .add(value ?? "");
                                },
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 50,
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children:
                                    videoController.selectedAccessUser.map((e) {
                                  return Container(
                                    margin: const EdgeInsets.only(left: 10),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: whiteColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        CustomText(
                                          text: e,
                                          textColor: whiteColor,
                                          textSize: 10,
                                        ),
                                        if (e != "Super Admin")
                                          SizedBox(
                                            width: 2.w,
                                          ),
                                        if (e != "Super Admin")
                                          InkWell(
                                            onTap: () {
                                              videoController.selectedAccessUser
                                                  .remove(e);
                                            },
                                            child: const Icon(
                                              Icons.close,
                                              color: whiteColor,
                                              size: 16,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    if (!isFromEdit)
                      InkWell(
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
                                  text: videoController.selectedVideo.value.path
                                      .split("/")
                                      .last,
                                  textSize: 9,
                                  textColor: whiteColor,
                                )
                            ],
                          ),
                        ),
                      ),

                    // if (!isFromEdit)
                    //   videoController.uploadYotubeLink.value
                    //       ? CustomTextField(
                    //           controller: youtubeVideoLinkController,
                    //           heading: "YouTube link",
                    //           hintText: "Type here",
                    //           validator: (value) {
                    //             if (value == null || value.isEmpty) {
                    //               return "Please enter a YouTube link";
                    //             }
                    //             final RegExp youtubeRegex = RegExp(
                    //               r"^(https?:\/\/)?(www\.)?(youtube\.com\/(watch\?v=|embed\/|shorts\/)|youtu\.be\/)[a-zA-Z0-9_-]{11}",
                    //               caseSensitive: false,
                    //               multiLine: false,
                    //             );
                    //             if (!youtubeRegex.hasMatch(value)) {
                    //               return "Please enter a valid YouTube URL";
                    //             }
                    //             return null;
                    //           },
                    //         )
                    //       : InkWell(
                    //           onTap: () async {
                    //             FilePickerResult? result =
                    //                 await FilePicker.platform.pickFiles(
                    //               type: FileType.video,
                    //             );

                    //             if (result != null) {
                    //               videoController.selectedVideo.value =
                    //                   File(result.files.single.path!);
                    //             }
                    //           },
                    //           child: Container(
                    //             width: double.infinity,
                    //             height: 14.h,
                    //             decoration: BoxDecoration(
                    //                 borderRadius: BorderRadius.circular(20),
                    //                 border: Border.all(color: pinkColor)),
                    //             child: Column(
                    //               crossAxisAlignment: CrossAxisAlignment.center,
                    //               mainAxisAlignment: MainAxisAlignment.center,
                    //               children: [
                    //                 const Icon(
                    //                   Icons.cloud_upload,
                    //                   color: Colors.white,
                    //                   size: 60,
                    //                 ),
                    //                 CustomText(
                    //                   text: "Upload file here",
                    //                   textSize: 9,
                    //                   textColor: whiteColor,
                    //                 ),
                    //                 SizedBox(
                    //                   height: .5.h,
                    //                 ),
                    //                 if (videoController.selectedVideo.value.path
                    //                     .split("/")
                    //                     .last
                    //                     .isNotEmpty)
                    //                   CustomText(
                    //                     textAlign: TextAlign.center,
                    //                     text: videoController
                    //                         .selectedVideo.value.path
                    //                         .split("/")
                    //                         .last,
                    //                     textSize: 9,
                    //                     textColor: whiteColor,
                    //                   )
                    //               ],
                    //             ),
                    //           ),
                    //         ),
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
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget videoTile() {
    return Obx(() {
      List<TutorialVideoModel> getAllHarassmentVideoData =
          videoController.getAllTutorialVideoSearchEnable.value
              ? videoController.getAllTutorialVideoSearchList
              : videoController.getAllTutorialVideoList;

      return getAllHarassmentVideoData.isEmpty
          ? const Center(
              child: CustomText(
                text: "No videos available",
                textColor: whiteColor,
              ),
            )
          : RefreshIndicator(
              backgroundColor: pinkColor,
              color: whiteColor,
              onRefresh: () async {
                videoController.page.value = 1;
                videoController.hitGetAllTutorialVideoApi();
              },
              child: ListView.builder(
                  controller: videoController.videoStatusContractorsScroll,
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
                            // "isFromContractor": isFromContractor,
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
                              text: video.videoTitle ?? "",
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
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            trailing: userModel?.userRole == "superAdmin" ||
                                    userModel?.userRole == "admin"
                                ? ThreeDotsButton(onTapDown: (tapDownDetails) {
                                    showThreeOptionsDialog(
                                        tapDownDetails.globalPosition, video);
                                  })
                                : const SizedBox.shrink()),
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

  showThreeOptionsDialog(dynamic offset, TutorialVideoModel model) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            onTap: () {
              var isFromEdit = true;
              titleController.text = model.videoTitle ?? "";
              descriptionController.text = model.description ?? "";
              videoController.selectedAccessUser.value = model.userType ?? [];
              videoController.selectedVideo.value = File("");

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
                    if (videoController.selectedAccessUser.isEmpty) {
                      CustomWidgets.errorSnackBar(
                          content: "Please select contractor type");
                      return;
                    }
                    if (isFromEdit == false) {
                      if (videoController.selectedVideo.value.path.isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please select video file");
                        return;
                      }
                    }
                    Get.back();
                    videoController.hitUpdateTutorialVideo(
                      name: titleController.text,
                      desc: descriptionController.text,
                      userType: videoController.selectedAccessUser.toList(),
                      videoId: model.id ?? "",
                    );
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
              // Get.back();
              CustomAlertDialog.showAlertDialog(
                  onTap: () {
                    Get.back();
                    videoController.hitDeleteTutorialVideo(model.id ?? "");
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
