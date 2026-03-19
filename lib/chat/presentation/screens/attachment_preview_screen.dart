import "dart:io";

import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/chat/domain/validators/attachment_validator.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:video_player/video_player.dart";

class AttachmentPreviewScreen extends StatefulWidget {
  final List<AttachmentItem> attachments;

  const AttachmentPreviewScreen({
    required this.attachments,
    super.key,
  });

  @override
  State<AttachmentPreviewScreen> createState() =>
      _AttachmentPreviewScreenState();
}

class _AttachmentPreviewScreenState extends State<AttachmentPreviewScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  final TextEditingController _captionController = TextEditingController();
  final Map<int, VideoPlayerController> _videoControllers = <int, VideoPlayerController>{};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initializeVideoControllers();
  }

  void _initializeVideoControllers() {
    // Initialize video controllers for video attachments
    for (int i = 0; i < widget.attachments.length; i++) {
      if (widget.attachments[i].type == AttachmentType.video) {
        final VideoPlayerController controller = VideoPlayerController.file(
          File(widget.attachments[i].localPath),
        )..initialize().then((_) {
          if (mounted) {
            setState(() {}); // Refresh when video is initialized
          }
        });
        _videoControllers[i] = controller;
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _captionController.dispose();
    // Dispose all video controllers
    for (final VideoPlayerController controller in _videoControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isSingleAttachment => widget.attachments.length == 1;
  bool get _isMultipleImages => widget.attachments.length > 1;

  void _sendAttachments() {
    final String caption = _captionController.text.trim();

    // For single attachment, include caption
    if (_isSingleAttachment) {
      final AttachmentItem attachment = widget.attachments.first.copyWith(
        caption: caption.isEmpty ? null : caption,
      );
      context.read<HomeCubit>().sendAttachment(attachment);
    } else {
      // For multiple images, send each separately without caption
      for (final AttachmentItem attachment in widget.attachments) {
        context.read<HomeCubit>().sendAttachment(attachment);
      }
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: _isMultipleImages
              ? Text(
                  "${_currentPage + 1}/${widget.attachments.length}",
                  style: const TextStyle(color: Colors.white),
                )
              : Text(
                  widget.attachments.first.fileName,
                  style: const TextStyle(color: Colors.white),
                ),
          // Send button only for multiple images (at top right)
          actions: <Widget>[
            if (_isMultipleImages)
              TextButton(
                onPressed: _sendAttachments,
                child: Row(
                  children: <Widget>[
                    const Text(
                      "Envoyer",
                      style: TextStyle(
                        color: ColorsManager.mainGreenColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    horizontalSpace(4),
                    const Icon(
                      Icons.send,
                      color: ColorsManager.mainGreenColor,
                      size: 20,
                    ),
                  ],
                ),
              ),
          ],
        ),
        body: Column(
          children: <Widget>[
            // Preview area
            Expanded(
              child: _isMultipleImages
                  ? PageView.builder(
                      controller: _pageController,
                      itemCount: widget.attachments.length,
                      onPageChanged: (int page) {
                        setState(() {
                          _currentPage = page;
                        });
                      },
                      itemBuilder: (BuildContext context, int index) =>
                          _buildAttachmentPreview(widget.attachments[index]),
                    )
                  : _buildAttachmentPreview(widget.attachments.first),
            ),

            // Thumbnail carousel for multiple images (48x48px, clickable)
            if (_isMultipleImages)
              Container(
                color: Colors.black87,
                height: 68.h,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: widget.attachments.length,
                  itemBuilder: (BuildContext context, int index) =>
                      _buildThumbnail(index),
                ),
              ),

            // Caption input (only for single attachment) with send button in same row
            if (_isSingleAttachment)
              Container(
                color: Colors.black87,
                padding: EdgeInsets.all(16.w),
                child: SafeArea(
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _captionController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Ajouter une légende...",
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.r),
                              borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.r),
                              borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.r),
                              borderSide: const BorderSide(
                                color: ColorsManager.mainGreenColor,
                              ),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                          ),
                          maxLines: 3,
                          minLines: 1,
                        ),
                      ),
                      horizontalSpace(12),
                      // Send button in same row as caption input
                      GestureDetector(
                        onTap: _sendAttachments,
                        child: Container(
                          width: 48.w,
                          height: 48.w,
                          decoration: const BoxDecoration(
                            color: ColorsManager.mainGreenColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // File info
            Container(
              color: Colors.black87,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: SafeArea(
                top: false,
                child: Row(
                  children: <Widget>[
                    Icon(
                      _getFileIcon(widget.attachments[_currentPage].type),
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 16.sp,
                    ),
                    horizontalSpace(8),
                    Expanded(
                      child: Text(
                        widget.attachments[_currentPage].fileName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    horizontalSpace(8),
                    Text(
                      AttachmentValidator.getFileSizeString(
                        widget.attachments[_currentPage].fileSize,
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildThumbnail(int index) {
    final bool isSelected = index == _currentPage;
    final AttachmentItem attachment = widget.attachments[index];

    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        width: 48.w,
        height: 48.w,
        margin: EdgeInsets.only(right: 8.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? ColorsManager.mainGreenColor
                : Colors.white.withValues(alpha: 0.3),
            width: isSelected ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: Image.file(
            File(attachment.localPath),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentPreview(AttachmentItem attachment) {
    switch (attachment.type) {
      case AttachmentType.image:
        return Center(
          child: Image.file(
            File(attachment.localPath),
            fit: BoxFit.contain,
          ),
        );
      case AttachmentType.video:
        return _buildVideoPreview(attachment);
      case AttachmentType.file:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 100.w,
                height: 100.w,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: const Icon(
                  Icons.insert_drive_file,
                  size: 60,
                  color: Colors.white54,
                ),
              ),
              verticalSpace(16),
              Text(
                attachment.fileName,
                style: CustomTextStyles.font16GreyMedium.copyWith(
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              verticalSpace(8),
              Text(
                AttachmentValidator.getFileSizeString(attachment.fileSize),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildVideoPreview(AttachmentItem attachment) {
    final int videoIndex = widget.attachments.indexOf(attachment);
    final VideoPlayerController? controller = _videoControllers[videoIndex];

    if (controller == null || !controller.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const CircularProgressIndicator(
              color: ColorsManager.mainGreenColor,
            ),
            verticalSpace(16),
            Text(
              "Chargement de la vidéo...",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Video player
            VideoPlayer(controller),

            // Play/Pause button overlay
            GestureDetector(
              onTap: () {
                setState(() {
                  if (controller.value.isPlaying) {
                    controller.pause();
                  } else {
                    controller.play();
                  }
                });
              },
              child: Container(
                color: Colors.transparent,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: controller.value.isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      width: 70.w,
                      height: 70.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller.value.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        size: 40.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Video progress indicator at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: ColorsManager.mainGreenColor,
                  bufferedColor: Colors.white24,
                  backgroundColor: Colors.white12,
                ),
                padding: EdgeInsets.symmetric(vertical: 8.h),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFileIcon(AttachmentType type) {
    switch (type) {
      case AttachmentType.image:
        return Icons.image;
      case AttachmentType.video:
        return Icons.videocam;
      case AttachmentType.file:
        return Icons.insert_drive_file;
    }
  }
}
