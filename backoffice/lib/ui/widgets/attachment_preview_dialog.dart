import 'dart:io';
import 'dart:html' as html;
import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AttachmentPreviewDialog extends StatefulWidget {
  final List<AttachmentItem> attachments;
  final Function(List<AttachmentItem> attachments, String? caption) onSend;

  const AttachmentPreviewDialog({
    super.key,
    required this.attachments,
    required this.onSend,
  });

  static Future<void> show(
    BuildContext context, {
    required List<AttachmentItem> attachments,
    required Function(List<AttachmentItem> attachments, String? caption) onSend,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AttachmentPreviewDialog(
        attachments: attachments,
        onSend: onSend,
      ),
    );
  }

  @override
  State<AttachmentPreviewDialog> createState() =>
      _AttachmentPreviewDialogState();
}

class _AttachmentPreviewDialogState extends State<AttachmentPreviewDialog> {
  late PageController _pageController;
  int _currentIndex = 0;
  final TextEditingController _captionController = TextEditingController();
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  String? _webVideoUrl; // For web video blob URL

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initializeVideo();
  }

  void _initializeVideo() async {
    if (widget.attachments[_currentIndex].type == AttachmentType.video) {
      // Dispose previous controllers
      _chewieController?.dispose();
      _videoController?.dispose();
      _chewieController = null;
      _videoController = null;
      _webVideoUrl = null;
      
      final attachment = widget.attachments[_currentIndex];
      
      if (kIsWeb && attachment.bytes != null) {
        // On web: Create a blob URL from bytes and use network controller
        try {
          final blob = html.Blob([attachment.bytes!]);
          final url = html.Url.createObjectUrlFromBlob(blob);
          _webVideoUrl = url;
          
          _videoController = VideoPlayerController.network(url);
          await _videoController!.initialize();
          
          _chewieController = ChewieController(
            videoPlayerController: _videoController!,
            autoPlay: false,
            looping: false,
            showControls: true,
            allowFullScreen: true,
            allowMuting: true,
            showControlsOnInitialize: true,
            materialProgressColors: ChewieProgressColors(
              playedColor: Colors.blue,
              handleColor: Colors.blueAccent,
              backgroundColor: Colors.grey,
              bufferedColor: Colors.lightBlue,
            ),
          );
          
          if (mounted) setState(() {});
        } catch (e) {
          debugPrint('Error creating video blob URL: $e');
        }
      } else if (!kIsWeb && attachment.localPath.isNotEmpty) {
        // On desktop: Use file path
        try {
          _videoController = VideoPlayerController.file(
            File(attachment.localPath),
          );
          await _videoController!.initialize();
          
          _chewieController = ChewieController(
            videoPlayerController: _videoController!,
            autoPlay: false,
            looping: false,
            showControls: true,
            allowFullScreen: true,
            allowMuting: true,
            showControlsOnInitialize: true,
            materialProgressColors: ChewieProgressColors(
              playedColor: Colors.blue,
              handleColor: Colors.blueAccent,
              backgroundColor: Colors.grey,
              bufferedColor: Colors.lightBlue,
            ),
          );
          
          if (mounted) setState(() {});
        } catch (e) {
          debugPrint('Error initializing video: $e');
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _captionController.dispose();
    _chewieController?.dispose();
    _videoController?.dispose();
    
    // Clean up blob URL on web
    if (kIsWeb && _webVideoUrl != null) {
      html.Url.revokeObjectUrl(_webVideoUrl!);
    }
    
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _initializeVideo();
    });
  }

  void _onThumbnailTap(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildPreview(AttachmentItem attachment) {
    switch (attachment.type) {
      case AttachmentType.image:
        // Handle both web (bytes) and desktop (file path)
        if (kIsWeb && attachment.bytes != null) {
          return Image.memory(
            attachment.bytes!,
            fit: BoxFit.contain,
          );
        } else if (attachment.localPath.isNotEmpty) {
          return Image.file(
            File(attachment.localPath),
            fit: BoxFit.contain,
          );
        } else {
          return const Center(child: Text('Image not available'));
        }
      case AttachmentType.video:
        if (_chewieController == null || _videoController == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Chargement de la vidéo...',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }
        
        // Calculate the available height for video
        // Account for header (72px), footer with caption (90px), thumbnails if multiple (90px)
        final isSingleFile = widget.attachments.length == 1;
        final availableHeight = isSingleFile ? 550.0 : 450.0;
        
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 400, // Minimum width to fit all controls
              maxWidth: 700,
              minHeight: 300, // Minimum height for comfortable viewing
              maxHeight: availableHeight,
            ),
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: Chewie(controller: _chewieController!),
            ),
          ),
        );
      case AttachmentType.file:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getFileIcon(attachment.fileName),
              size: 100,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 16),
            Text(
              attachment.fileName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              attachment.formattedSize,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        );
    }
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'zip':
      case 'rar':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  Widget _buildThumbnail(AttachmentItem attachment, int index) {
    final isSelected = index == _currentIndex;
    
    return GestureDetector(
      onTap: () => _onThumbnailTap(index),
      child: Container(
        width: 72,
        height: 72,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey[300]!,
            width: isSelected ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: attachment.type == AttachmentType.image
              ? (kIsWeb && attachment.bytes != null
                  ? Image.memory(
                      attachment.bytes!,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(attachment.localPath),
                      fit: BoxFit.cover,
                    ))
              : attachment.type == AttachmentType.video
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: Colors.black),
                        const Center(
                          child: Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: Colors.grey[200],
                      child: Icon(
                        _getFileIcon(attachment.fileName),
                        color: Colors.grey[600],
                        size: 32,
                      ),
                    ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSingleFile = widget.attachments.length == 1;
    
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.8,
        constraints: const BoxConstraints(
          maxWidth: 900,
          maxHeight: 700,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isSingleFile
                        ? 'Aperçu du fichier'
                        : 'Aperçu (${_currentIndex + 1}/${widget.attachments.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // Main Preview Area
            Expanded(
              child: Container(
                color: Colors.grey[100],
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: widget.attachments.length,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      child: _buildPreview(widget.attachments[index]),
                    );
                  },
                ),
              ),
            ),

            // Thumbnail Strip (for multiple files)
            if (!isSingleFile)
              Container(
                height: 90,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.attachments.length,
                  itemBuilder: (context, index) {
                    return _buildThumbnail(widget.attachments[index], index);
                  },
                ),
              ),

            // Footer with Send Button (for multiple files)
            if (!isSingleFile)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onSend(widget.attachments, null);
                      },
                      icon: const Icon(Icons.send),
                      label: const Text('Envoyer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

            // Caption Input (for single file only)
            if (isSingleFile)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _captionController,
                        decoration: const InputDecoration(
                          hintText: 'Ajouter une légende...',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        maxLines: 2,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onSend(
                            widget.attachments,
                            _captionController.text.trim().isEmpty
                                ? null
                                : _captionController.text.trim(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

