import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/configuration/controller/admin_safety_video_controller.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  String? videoUrl;
  String? videoId;
  bool? isFromContractor = false;
  late YoutubePlayerController _youtubeController;
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool isYouTube = false;

  final videoController = Get.put(AdminSafetyVideoController());
  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    videoUrl = arguments?['videoUrl'];
    if (arguments?['isFromContractor'] != null) {
      isFromContractor = arguments?['isFromContractor'];
    }
    if (arguments?['videoId'] != null) {
      videoId = arguments?['videoId'];
    }
    isYouTube = YoutubePlayer.convertUrlToId(videoUrl ?? "") != null;

    if (isYouTube) {
      _initializeYouTubePlayer();
    } else {
      _initializeVideoPlayer();
    }
  }

  void _initializeYouTubePlayer() {
    _youtubeController = YoutubePlayerController(
      initialVideoId: YoutubePlayer.convertUrlToId(videoUrl!)!,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    )..addListener(_checkYouTubeVideoCompletion);
  }

  void _initializeVideoPlayer() {
    _videoController = VideoPlayerController.network(videoUrl!)
      ..initialize().then((_) {
        _setupChewieController();
        _videoController.addListener(_checkRegularVideoCompletion);
      });
  }

  void _setupChewieController() {
    setState(() {
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        allowPlaybackSpeedChanging: true,
      );
    });
  }

  void _checkYouTubeVideoCompletion() {
    if (_youtubeController.value.playerState == PlayerState.ended) {
      if (isFromContractor == true) {
        videoController.hitUpdateVideoStatus(
            videoId: videoId ?? "", status: "completed");
        Get.back();
      }

      _youtubeController.removeListener(_checkYouTubeVideoCompletion);
    }
  }

  void _checkRegularVideoCompletion() {
    final duration = _videoController.value.duration;
    final position = _videoController.value.position;

    if (duration > Duration.zero && position >= duration) {
      if (isFromContractor == true) {
        videoController.hitUpdateVideoStatus(
            videoId: videoId ?? "", status: "completed");
        Get.back();
      }

      _videoController.removeListener(_checkRegularVideoCompletion);
    }
  }

  @override
  void dispose() {
    if (isYouTube) {
      _youtubeController.dispose();
    } else {
      _videoController.dispose();
      _chewieController?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: isYouTube
                  ? YoutubePlayer(controller: _youtubeController)
                  : _buildChewiePlayer(),
            ),
            Positioned(
              top: 0,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: Get.back,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChewiePlayer() {
    return _chewieController != null &&
            _chewieController!.videoPlayerController.value.isInitialized
        ? Chewie(controller: _chewieController!)
        : const CircularProgressIndicator();
  }
}
