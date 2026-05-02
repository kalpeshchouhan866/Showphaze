// Update position_media_screen.dart - Remove the local methods and use MediaViewerHelper
import 'dart:async';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import '../../../helper/media_viewer_helper.dart';
import '../../../helper/thumbnail_preloader.dart';
import '../../../widgets/custom_widgets.dart';
import '../../../widgets/media_card_widget.dart';
// import '../../../widgets/media_viewer_helper.dart';
import '../../../widgets/upload_media_dialog.dart';
import '../../admin/controllers/admin_approved_event_resource_controller.dart';
// import 'upload_media_dialog.dart';

class PositionMediaScreen extends StatefulWidget {
  const PositionMediaScreen({super.key});

  @override
  State<PositionMediaScreen> createState() => _PositionMediaScreenState();
}

class _PositionMediaScreenState extends State<PositionMediaScreen> {
  final ScheduleController scheduleController = Get.find<ScheduleController>();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce; // ADD

  // ADD: Sort options
  final List<String> sortOptions = [
    'Newest First',
    'Oldest First',
    'Name A-Z',
  ];

  @override
  void initState() {
    super.initState();
    Get.put(AdminEventResourceController());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _debounce?.cancel(); // ADD
    super.dispose();
  }

  String _getSortFieldValue() {
    switch (scheduleController.selectedSortByFilter.value) {
      case 'Newest First':
        return 'newFirst';
      case 'Oldest First':
        return 'oldFirst';
      case 'Name A-Z':
        return 'aToz';
      default:
        return 'aToz';
    }
  }

  void _applyFilters() {
    scheduleController
        .hitGetPositionMediaApi(
      loadMore: false,
      sortField: _getSortFieldValue(),
    )
        .then((_) {
      _preloadThumbnails(); // ADD this line
    });
  }

  void _loadMoreWithFilters() {
    scheduleController
        .hitGetPositionMediaApi(
      loadMore: true,
      sortField: _getSortFieldValue(),
    )
        .then((_) {
      _preloadThumbnails(); // ADD this line
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreWithFilters(); // CHANGE from hitGetPositionMediaApi to _loadMoreWithFilters
    }
  }

  void _showUploadDialog() {
    UploadMediaDialog.show(
      context,
      onUpload: (files, caption, date, time) async {
        Get.back();
        await scheduleController.uploadPositionMedia(
          files: files,
          caption: caption,
          date: date,
          time: time,
        );
        MediaCardWidget.clearThumbnailCache();
        _preloadThumbnails(); // ADD this line
      },
    );
  }

  void _preloadThumbnails() {
    final videoUrls = scheduleController.positionMediaList
        .where((m) =>
            m.fileName?.toLowerCase().endsWith('.mp4') == true ||
            m.fileName?.toLowerCase().endsWith('.mov') == true)
        .map((m) => m.url ?? '')
        .where((url) => url.isNotEmpty)
        .toList();

    if (videoUrls.isNotEmpty) {
      ThumbnailPreloader.preloadBatch(videoUrls, batchSize: 5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: RefreshIndicator(
              backgroundColor: pinkColor,
              color: whiteColor,
              onRefresh: () async {
                MediaCardWidget.clearThumbnailCache();
                ThumbnailPreloader.clearCache(); // ADD this line
                await scheduleController.hitGetPositionMediaApi(
                    loadMore: false);
                _preloadThumbnails();
              },
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: "Position Media",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w500,
                        textSize: 16,
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: _showUploadDialog,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 3.w, vertical: 1.h),
                              decoration: BoxDecoration(
                                color: pinkColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.add,
                                      color: whiteColor, size: 18),
                                  SizedBox(width: 1.w),
                                  const CustomText(
                                    text: "Upload Media",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          // ADD: Sort button
                          InkWell(
                            onTapDown: (details) {
                              _showSortOptions(details.globalPosition);
                            },
                            child: Container(
                              height: 4.h,
                              width: 4.h,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF00FF),
                                    Color(0xFF8F00FF)
                                  ],
                                  begin: FractionalOffset(0.0, 0.0),
                                  end: FractionalOffset(1.0, 0.0),
                                  stops: [0.0, 1.0],
                                  tileMode: TileMode.clamp,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.sort,
                                  color: whiteColor,
                                  size: 25,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: Obx(() {
                      if (scheduleController.isLoadingMedia.value) {
                        return SizedBox();
                      }

                      if (scheduleController.positionMediaList.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                color: whiteColor.withAlpha(100),
                                size: 60,
                              ),
                              SizedBox(height: 2.h),
                              const CustomText(
                                text: "No media files uploaded yet",
                                textColor: whiteColor,
                                textSize: 14,
                              ),
                              SizedBox(height: 1.h),
                              const CustomText(
                                text: "Tap 'Upload Media' to add files",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              ),
                            ],
                          ),
                        );
                      }

                      return CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.8,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final media =
                                    scheduleController.positionMediaList[index];
                                final isImage = media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.jpg') ==
                                        true ||
                                    media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.jpeg') ==
                                        true ||
                                    media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.png') ==
                                        true ||
                                    media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.gif') ==
                                        true;
                                final isVideo = media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.mp4') ==
                                        true ||
                                    media.fileName
                                            ?.toLowerCase()
                                            .endsWith('.mov') ==
                                        true;

                                return MediaCardWidget(
                                  key: ValueKey(media.sId),
                                  media: media,
                                  onTap: () {
                                    if (isImage) {
                                      MediaViewerHelper.showImageViewer(
                                          media.url ?? '');
                                    } else if (isVideo) {
                                      MediaViewerHelper.showVideoPlayerScreen(
                                          media.url ?? '');
                                    }
                                  },
                                  isContractor: true,
                                );
                              },
                              childCount:
                                  scheduleController.positionMediaList.length,
                            ),
                          ),
                          if (scheduleController.isLoadingMoreMedia.value)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 2.h),
                                child: const Center(
                                  child: CupertinoActivityIndicator(
                                    color: whiteColor,
                                    radius: 15,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSortOptions(dynamic offset) {
    showMenu(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          enabled: false,
          padding: EdgeInsets.zero,
          child: Container(
            width: 60.w,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Sort By",
                  textColor: whiteColor,
                  fontWeight: FontWeight.w500,
                  textSize: 14,
                ),
                const SizedBox(height: 12),
                ...sortOptions.map((option) {
                  return Obx(() {
                    final isSelected =
                        scheduleController.selectedSortByFilter.value == option;
                    return InkWell(
                      onTap: () {
                        scheduleController.selectedSortByFilter.value = option;
                        Get.back();
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? pinkColor.withOpacity(0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? pinkColor
                                : whiteColor.withAlpha(50),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected ? pinkColor : whiteColor,
                              size: 20,
                            ),
                            SizedBox(width: 2.w),
                            CustomText(
                              text: option,
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
