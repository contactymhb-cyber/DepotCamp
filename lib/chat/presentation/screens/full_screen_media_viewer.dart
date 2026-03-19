import "dart:io";

import "package:cached_network_image/cached_network_image.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/data/datasources/media_cache_manager.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
import "package:dio/dio.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:open_filex/open_filex.dart";
import "package:path_provider/path_provider.dart";
import "package:photo_view/photo_view.dart";
import "package:share_plus/share_plus.dart";
import "package:video_player/video_player.dart";
import "package:path/path.dart" as path_helper;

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
  
  // For swipe-to-dismiss gesture
  double _dragDistance = 0.0;
  double _dragVelocity = 0.0;
  
  // For file download
  bool _isDownloading = false;
  double _downloadProgress = 0.0;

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
    if (widget.message.attachmentUrl == null || _isDownloading) return;

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      // Get downloads directory
      final Directory? downloadsDir = Platform.isAndroid
          ? Directory('/storage/emulated/0/Download')
          : await getApplicationDocumentsDirectory();
      
      if (downloadsDir == null) {
        throw Exception("Impossible d'accéder au répertoire de téléchargement");
      }

      // Generate file name
      final String fileName = widget.message.attachmentFileName ?? 
          "fichier_${DateTime.now().millisecondsSinceEpoch}";
      final String filePath = path_helper.join(downloadsDir.path, fileName);

      // Download file with progress
      final Dio dio = Dio();
      await dio.download(
        widget.message.attachmentUrl!,
        filePath,
        onReceiveProgress: (int received, int total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() {
        _isDownloading = false;
      });

      // Open file with system intent
      final OpenResult result = await OpenFilex.open(filePath);
      
      if (result.type != ResultType.done) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.message == "No APP found to open this file"
                    ? "Aucune application trouvée pour ouvrir ce fichier"
                    : result.message,
              ),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors du téléchargement: $e"),
          ),
        );
      }
    }
  }

  Future<void> _shareMedia() async {
    if (widget.message.attachmentUrl == null) return;

    try {
      await Share.shareUri(
        Uri.parse(widget.message.attachmentUrl!),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors du partage: $e"),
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
        actions: <Widget>[
          // Share button
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: _shareMedia,
            tooltip: "Partager",
          ),
        ],
      ),
      body: GestureDetector(
        onVerticalDragUpdate: (DragUpdateDetails details) {
          setState(() {
            _dragDistance += details.primaryDelta ?? 0;
          });
        },
        onVerticalDragEnd: (DragEndDetails details) {
          _dragVelocity = details.primaryVelocity ?? 0;
          
          // Dismiss if dragged down more than 150 pixels or fast swipe
          if (_dragDistance > 150 || _dragVelocity > 700) {
            Navigator.pop(context);
          } else {
            // Reset drag distance
            setState(() {
              _dragDistance = 0;
            });
          }
        },
        child: Transform.translate(
          offset: Offset(0, _dragDistance > 0 ? _dragDistance : 0),
          child: Opacity(
            opacity: _dragDistance > 0 
                ? (1.0 - (_dragDistance / 400)).clamp(0.5, 1.0)
                : 1.0,
            child: Center(
              child: messageType == "image"
                  ? _buildImageViewer()
                  : messageType == "video"
                      ? _buildVideoViewer()
                      : _buildFileViewer(),
            ),
          ),
        ),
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
              child: _isDownloading
                  ? Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: 80.w,
                          height: 80.w,
                          child: CircularProgressIndicator(
                            value: _downloadProgress,
                            strokeWidth: 6,
                            color: ColorsManager.mainGreenColor,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        Text(
                          "${(_downloadProgress * 100).toInt()}%",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Icon(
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
            if (_isDownloading) ...<Widget>[
              verticalSpace(16),
              Text(
                "Téléchargement en cours...",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14.sp,
                ),
              ),
            ],
            verticalSpace(40),
            ElevatedButton.icon(
              onPressed: _isDownloading ? null : _openFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isDownloading 
                    ? Colors.grey 
                    : ColorsManager.mainGreenColor,
                disabledBackgroundColor: Colors.grey,
                padding: EdgeInsets.symmetric(
                  horizontal: 32.w,
                  vertical: 16.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              icon: Icon(
                _isDownloading ? Icons.downloading : Icons.open_in_new,
                color: Colors.white,
              ),
              label: Text(
                _isDownloading ? "Téléchargement..." : "Ouvrir le fichier",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
}
