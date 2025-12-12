import "dart:io";

import "package:cached_network_image/cached_network_image.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/data/datasources/media_cache_manager.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:photo_view/photo_view.dart";
import "package:url_launcher/url_launcher.dart";
import "package:video_player/video_player.dart";

class FullScreenMediaViewer extends StatefulWidget {
  final ChatMessage message;

  const FullScreenMediaViewer({
    required this.message,
    super.key,
  });

  @override
  State<FullScreenMediaViewer> createState() => _FullScreenMediaViewerState();
}

class _FullScreenMediaViewerState extends State<FullScreenMediaViewer> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isVideoPlaying = false;
  final MediaCacheManager _cacheManager = MediaCacheManager();

  @override
  void initState() {
    super.initState();
    if (widget.message.type == "video") {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    if (widget.message.attachmentUrl == null) return;

    try {
      // Check if video is cached
      final File? cachedFile = await _cacheManager.getCachedFile(
        widget.message.id,
        widget.message.attachmentFileName ?? "video.mp4",
      );

      if (cachedFile != null) {
        // Use cached file
        _videoController = VideoPlayerController.file(cachedFile);
      } else {
        // Stream from network
        _videoController = VideoPlayerController.networkUrl(
          Uri.parse(widget.message.attachmentUrl!),
        );
      }

      await _videoController!.initialize();
      setState(() {
        _isVideoInitialized = true;
      });

      // Auto-play
      _videoController!.play();
      setState(() {
        _isVideoPlaying = true;
      });

      // Listen to playback state
      _videoController!.addListener(() {
        if (_videoController!.value.isPlaying != _isVideoPlaying) {
          setState(() {
            _isVideoPlaying = _videoController!.value.isPlaying;
          });
        }
      });
    } catch (e) {
      debugPrint("Error initializing video: $e");
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _openFile() async {
    if (widget.message.attachmentUrl == null) return;

    try {
      final Uri uri = Uri.parse(widget.message.attachmentUrl!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Impossible d'ouvrir le fichier"),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur: $e"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String messageType = widget.message.type;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.message.attachmentFileName ?? "Fichier",
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: messageType == "image"
            ? _buildImageViewer()
            : messageType == "video"
                ? _buildVideoViewer()
                : _buildFileViewer(),
      ),
    );
  }

  Widget _buildImageViewer() {
    if (widget.message.attachmentUrl == null) {
      return const Center(
        child: Text(
          "Image non disponible",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return PhotoView(
      imageProvider: CachedNetworkImageProvider(
        widget.message.attachmentUrl!,
      ),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 2,
      loadingBuilder: (BuildContext context, ImageChunkEvent? event) => Center(
        child: CircularProgressIndicator(
          value: event == null
              ? null
              : event.cumulativeBytesLoaded / event.expectedTotalBytes!,
          color: ColorsManager.mainGreenColor,
        ),
      ),
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) =>
          const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 60,
            ),
            SizedBox(height: 16),
            Text(
              "Erreur de chargement de l'image",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoViewer() {
    if (!_isVideoInitialized || _videoController == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: ColorsManager.mainGreenColor,
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_isVideoPlaying) {
            _videoController!.pause();
          } else {
            _videoController!.play();
          }
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          ),
          if (!_isVideoPlaying)
            Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                size: 50,
                color: Colors.white,
              ),
            ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: VideoProgressIndicator(
              _videoController!,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: ColorsManager.mainGreenColor,
                bufferedColor: Colors.white24,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileViewer() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                color: ColorsManager.mainBlueColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(
                Icons.insert_drive_file,
                size: 70.sp,
                color: ColorsManager.mainBlueColor,
              ),
            ),
            verticalSpace(24),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                widget.message.attachmentFileName ?? "Fichier",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            verticalSpace(40),
            ElevatedButton.icon(
              onPressed: _openFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsManager.mainGreenColor,
                padding: EdgeInsets.symmetric(
                  horizontal: 32.w,
                  vertical: 16.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              icon: const Icon(Icons.open_in_new, color: Colors.white),
              label: const Text(
                "Ouvrir le fichier",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
}
