// OPTIONAL ENHANCEMENT: thumbnail_preloader.dart
// Add this file to preload thumbnails in batches for even better performance

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class ThumbnailPreloader {
  static final Map<String, String> _cache = {};
  static final Set<String> _processing = {};

  /// Preload thumbnails for a batch of videos
  static Future<void> preloadBatch(List<String> videoUrls, {int batchSize = 3}) async {
    for (int i = 0; i < videoUrls.length; i += batchSize) {
      final batch = videoUrls.skip(i).take(batchSize).toList();
      await Future.wait(
        batch.map((url) => _generateSingle(url)),
        eagerError: false,
      );
    }
  }

  /// Generate thumbnail for a single video
  static Future<String?> _generateSingle(String videoUrl) async {
    if (_cache.containsKey(videoUrl) || _processing.contains(videoUrl)) {
      return _cache[videoUrl];
    }

    _processing.add(videoUrl);

    try {
      final thumbnail = await VideoThumbnail.thumbnailFile(
        video: videoUrl,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 200,
        maxWidth: 200,
        quality: 60,
      );

      if (thumbnail != null) {
        _cache[videoUrl] = thumbnail;
      }

      return thumbnail;
    } catch (e) {
      print("Preload error for $videoUrl: $e");
      return null;
    } finally {
      _processing.remove(videoUrl);
    }
  }

  /// Get cached thumbnail if available
  static String? getCached(String videoUrl) {
    return _cache[videoUrl];
  }

  /// Clear cache
  static void clearCache() {
    _cache.clear();
    _processing.clear();
  }

  /// Get cache statistics
  static Map<String, int> getStats() {
    return {
      'cached': _cache.length,
      'processing': _processing.length,
    };
  }
}