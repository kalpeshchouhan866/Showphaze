import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_safety_video_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class VideoStatusScreen extends StatefulWidget {
  const VideoStatusScreen({super.key});

  @override
  State<VideoStatusScreen> createState() => _VideoStatusScreenState();
}

class _VideoStatusScreenState extends State<VideoStatusScreen> {
  AdminSafetyVideoController adminSafetyVideoController =
      Get.put(AdminSafetyVideoController());

  @override
  void initState() {
    super.initState();
    adminSafetyVideoController.contractorId.value = Get.arguments['id'];
    adminSafetyVideoController.page.value = 1;
    adminSafetyVideoController.getHarassmentVideoStatusList.clear();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      adminSafetyVideoController.hitGetHarassmentVideoStatusApi(
          contractrId: adminSafetyVideoController.contractorId.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
      
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(height: 1.5.h),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Center(
                child: CustomText(
                  text: "Safety and non harassment video status",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 1.h),
            Expanded(
              child: RefreshIndicator(
                backgroundColor: pinkColor,
                color: whiteColor,
                onRefresh: () async {
                  adminSafetyVideoController.page.value = 1;
                  adminSafetyVideoController.getHarassmentVideoStatusList
                      .clear();
                  adminSafetyVideoController.hitGetHarassmentVideoStatusApi(
                      contractrId:
                          adminSafetyVideoController.contractorId.value);
                },
                child: Obx(
                  () => ListView.builder(
                    controller:
                        adminSafetyVideoController.videoStatusContractorsScroll,
                    padding:
                        EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
                    itemCount: adminSafetyVideoController
                        .getHarassmentVideoStatusList.length,
                    itemBuilder: (context, index) {
                      final video = adminSafetyVideoController
                          .getHarassmentVideoStatusList[index];
                      final isCompleted = video.videoStatus?.firstOrNull?.status
                              ?.toLowerCase() ==
                          'completed'.toLowerCase();
                      final uploadedDate =
                          CustomWidgets.formattedStringDateAndTime(
                              video.updatedAt ?? "", true);
                      final watchedDate =
                          video.videoStatus?.firstOrNull?.videoWatched != null
                              ? CustomWidgets.formattedStringDateAndTime(
                                  video.videoStatus!.first.videoWatched!, true)
                              : null;

                      return Container(
                        margin: EdgeInsets.only(bottom: 2.h),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                            color: index.isEven
                                ? whiteColor.withAlpha(30)
                                : Colors.transparent,
                            border: Border.all(
                                color: whiteColor.withAlpha(30), width: 1.5),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Title
                                      CustomText(
                                        text: video.name ?? "",
                                        textColor: whiteColor,
                                        textSize: 11,
                                      ),
                                      SizedBox(height: 0.5.h),

                                      CustomText(
                                        text: video.description ?? "",
                                        textColor: whiteColor.withOpacity(0.8),
                                        textSize: 10,
                                      ),
                                      SizedBox(height: 1.h),
                                    ],
                                  ),
                                ),
                                isCompleted
                                    ? Chip(
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: dimGray,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(60)),
                                        padding: EdgeInsets.zero,
                                        label: const CustomText(
                                          text: "✅ Watched",
                                          textColor: whiteColor,
                                          textSize: 11,
                                        ),
                                      )
                                    : Chip(
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: dimGray,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(60)),
                                        padding: EdgeInsets.zero,
                                        label: const CustomText(
                                          text: "⏳ Pending",
                                          textColor: whiteColor,
                                          textSize: 11,
                                        ),
                                      ),
                              ],
                            ),
                            IntrinsicHeight(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: CustomText(
                                        text: "Uploaded: $uploadedDate",
                                        textAlign: TextAlign.left,
                                        textColor: whiteColor.withOpacity(0.7),
                                        textSize: 9,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  if (watchedDate != null)
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.topRight,
                                        child: CustomText(
                                          textAlign: TextAlign.end,
                                          text: "Watched: $watchedDate",
                                          textColor:
                                              whiteColor.withOpacity(0.7),
                                          textSize: 9,
                                        ),
                                      ),
                                    ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
