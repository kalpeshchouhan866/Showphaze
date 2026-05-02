// Create new file: media_viewer_helper.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/colors.dart';

import '../widgets/video_player_dialog.dart';

class MediaViewerHelper {
  static void showImageViewer(String imageUrl) {
    showDialog(
      context: Get.context!,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            PhotoView(
              imageProvider: NetworkImage(imageUrl),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
              backgroundDecoration: const BoxDecoration(
                color: Colors.black,
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: InkWell(
                onTap: () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: whiteColor,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showVideoPlayerScreen(String videoUrl, {bool isFromContractor = false, String? videoId}) {
    Get.toNamed(
      Routes.videoPlayerScreen,
      arguments: {
        'videoUrl': videoUrl,
        'isFromContractor': isFromContractor,
        if (videoId != null) 'videoId': videoId,
      },
    );
  }

  static void showVideoPlayerDialog(String videoUrl, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => VideoPlayerDialog(videoUrl: videoUrl),
    );
  }
}