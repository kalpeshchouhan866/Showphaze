// Optimized media_card_widget.dart
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/position_media_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

import '../ui/admin/controllers/admin_approved_event_resource_controller.dart';
import '../utils/timezone_constants.dart';
import 'custom_button.dart';
import 'custom_storke_btn.dart';

class MediaCardWidget extends StatefulWidget {
  final PositionMediaModel media;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isContractor;

  const MediaCardWidget({
    super.key,
    required this.media,
    required this.onTap,
    this.onDelete,
    this.isContractor = false,
  });

  @override
  State<MediaCardWidget> createState() => _MediaCardWidgetState();

  static void clearThumbnailCache() {
    _MediaCardWidgetState._thumbnailCache.clear();
  }
}

class _MediaCardWidgetState extends State<MediaCardWidget> {
  static final Map<String, String> _thumbnailCache = {};

  String? _cachedThumbnailPath;
  bool _isGeneratingThumbnail = false;

  @override
  void initState() {
    super.initState();
    // Immediately check cache and start loading if needed
    _initializeThumbnail();
  }

  // OPTIMIZED: Initialize thumbnail without blocking
  void _initializeThumbnail() {
    final videoUrl = widget.media.url ?? '';
    final isVideo =
        widget.media.fileName?.toLowerCase().endsWith('.mp4') == true ||
            widget.media.fileName?.toLowerCase().endsWith('.mov') == true;

    if (!isVideo || videoUrl.isEmpty) return;

    // Check cache first (synchronous)
    if (_thumbnailCache.containsKey(videoUrl)) {
      _cachedThumbnailPath = _thumbnailCache[videoUrl];
      if (mounted) setState(() {});
      return;
    }

    // Generate in background without blocking UI
    _generateThumbnailAsync(videoUrl);
  }

  // OPTIMIZED: Async thumbnail generation
  Future<void> _generateThumbnailAsync(String videoUrl) async {
    if (_isGeneratingThumbnail) return;

    if (mounted) {
      setState(() {
        _isGeneratingThumbnail = true;
      });
    }

    try {
      // Run thumbnail generation in background
      final thumbnailPath = await _generateThumbnail(videoUrl);

      if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
        _thumbnailCache[videoUrl] = thumbnailPath;

        if (mounted) {
          setState(() {
            _cachedThumbnailPath = thumbnailPath;
            _isGeneratingThumbnail = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isGeneratingThumbnail = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Thumbnail generation error: $e");
      if (mounted) {
        setState(() {
          _isGeneratingThumbnail = false;
        });
      }
    }
  }

  // OPTIMIZED: Faster thumbnail generation with better parameters
  Future<String?> _generateThumbnail(String videoUrl) async {
    try {
      final thumbnail = await VideoThumbnail.thumbnailFile(
        video: videoUrl,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG, // JPEG is faster than PNG
        maxHeight: 200, // Reduced from 300 for faster generation
        maxWidth: 200,
        quality: 60, // Reduced from 75 - good enough for thumbnails
      );
      return thumbnail;
    } catch (e) {
      debugPrint("Error generating thumbnail: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isImage =
        widget.media.fileName?.toLowerCase().endsWith('.jpg') == true ||
            widget.media.fileName?.toLowerCase().endsWith('.jpeg') == true ||
            widget.media.fileName?.toLowerCase().endsWith('.png') == true ||
            widget.media.fileName?.toLowerCase().endsWith('.gif') == true;
    final isVideo =
        widget.media.fileName?.toLowerCase().endsWith('.mp4') == true ||
            widget.media.fileName?.toLowerCase().endsWith('.mov') == true;

    return InkWell(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: whiteColor.withAlpha(50)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      color: whiteColor.withAlpha(20),
                    ),
                    child: isImage
                        ? ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: widget.media.url ?? '',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.black54,
                                child: const Center(
                                  child: CupertinoActivityIndicator(
                                    color: whiteColor,
                                    radius: 15,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  color: whiteColor,
                                  size: 40,
                                ),
                              ),
                            ),
                          )
                        : isVideo
                            ? ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // OPTIMIZED: Show thumbnail or loading state
                                    if (_cachedThumbnailPath != null)
                                      Image.file(
                                        File(_cachedThumbnailPath!),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        // ADDED: Error builder for corrupted files
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.black54,
                                            child: const Center(
                                              child: Icon(
                                                Icons.videocam,
                                                color: whiteColor,
                                                size: 40,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    else if (_isGeneratingThumbnail)
                                      Container(
                                        color: Colors.black54,
                                        child: const Center(
                                          child: SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: CircularProgressIndicator(
                                              color: pinkColor,
                                              strokeWidth: 2.5,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        color: Colors.black54,
                                        child: const Center(
                                          child: Icon(
                                            Icons.videocam,
                                            color: whiteColor,
                                            size: 40,
                                          ),
                                        ),
                                      ),
                                    // Play button overlay
                                    Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.black45,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(8),
                                      child: const Icon(
                                        Icons.play_arrow,
                                        color: whiteColor,
                                        size: 30,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const Center(
                                child: Icon(
                                  Icons.file_present,
                                  color: whiteColor,
                                  size: 40,
                                ),
                              ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.media.caption != null &&
                          widget.media.caption!.isNotEmpty)
                        Expanded(
                          child: CustomText(
                            text: widget.media.caption ?? '',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w400,
                            textSize: 11,
                            maxlines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      SizedBox(width: 2.w),
                      Row(
                        children: [
                          InkWell(
                            onTap: _downloadMedia,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: pinkColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.download,
                                color: whiteColor,
                                size: 18,
                              ),
                            ),
                          ),
                          if (!widget.isContractor) ...[
                            SizedBox(width: 3.w),
                            InkWell(
                              onTap: () {
                                _showDeleteDialog(context);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: redColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: whiteColor,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  if (widget.media.caption != null &&
                      widget.media.caption!.isNotEmpty)
                    SizedBox(height: 0.5.h),
                  if (!widget.isContractor)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: pinkColor,
                            shape: BoxShape.circle,
                          ),
                          child: CustomText(
                            text: widget.media.fileUploadedBy?.name
                                    ?.substring(0, 1)
                                    .toUpperCase() ??
                                'N',
                            textColor: whiteColor,
                            fontWeight: FontWeight.bold,
                            textSize: 10,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: CustomText(
                            text: widget.media.fileUploadedBy?.name ?? '',
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                            maxlines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  if (!widget.isContractor) SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: whiteColor, size: 10),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: CustomText(
                          text:
                              "${CustomWidgets.formattedStringDates(widget.media.date ?? "")} ${CustomWidgets.utcToTimezone(widget.media.time ?? '', TimezoneConstants.getCurrentTimezone())}",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 9,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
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
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to delete this media file?",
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
                      onTap: () {
                        Get.back();
                        if (widget.onDelete != null) {
                          widget.onDelete!();
                        }
                      },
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadMedia() async {
    try {
      CustomWidgets.showLoader();

      final AdminEventResourceController controller =
          Get.find<AdminEventResourceController>();

      String sanitizedFileName =
          (widget.media.fileName ?? 'media_file').replaceAll('-', '_');

      final result = await controller.downloadAndSaveFile(
        widget.media.url ?? '',
        sanitizedFileName,
        (progress) {
          if (progress >= 100) {}
        },
      );
      if (result) {
        CustomWidgets.hideLoader();
        CustomWidgets.successSnackBar(
          content: "File downloaded successfully",
        );
      } else {
        CustomWidgets.hideLoader();
        CustomWidgets.errorSnackBar(
          content: "Failed to download file",
        );
      }
    } catch (e) {
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(
        content: "Failed to download file: $e",
      );
      print("Download error: $e");
    }
  }
}
