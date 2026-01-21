import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/chat_message_widget.dart';
import 'package:depotcamp_backoffice/ui/widgets/message_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  String? _lastMarkedChatId; // Track last chat marked as read
  DateTime? _lastMarkTime; // Track when we last marked a chat

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((Duration time) async {
      await _markChatAsReadIfNeeded();
      await _scrollToBottom();
    });
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && mounted) {
      await _markChatAsReadIfNeeded();
    }
  }

  /// Centralized method to mark chat as read with sophisticated debouncing
  /// Only calls API if:
  /// 1. Chat has changed (different client selected) OR
  /// 2. More than 3 seconds have passed AND there are unread messages
  Future<void> _markChatAsReadIfNeeded() async {
    if (!mounted) return;

    final cubit = context.read<ClientCubit>();
    final state = cubit.state;
    final currentChatId = state.selectedChat?.metadata.uid;
    final unreadCount = state.selectedChat?.metadata.unreadCountForSupport ?? 0;

    // Early exit if no chat or no messages
    if (state.selectedChat == null || 
        state.selectedChat!.messages.isEmpty ||
        currentChatId == null) {
      return;
    }

    // Early exit if no unread messages (already marked as read)
    if (unreadCount == 0) {
      // Update tracking even if we don't call API
      _lastMarkedChatId = currentChatId;
      _lastMarkTime = DateTime.now();
      return;
    }

    final now = DateTime.now();
    final chatChanged = _lastMarkedChatId != currentChatId;
    final timePassed = _lastMarkTime == null || 
        now.difference(_lastMarkTime!).inSeconds > 3;

    // Call API if:
    // - Chat changed (different client) OR
    // - Same chat but enough time passed and still has unread messages
    final shouldMark = chatChanged || (timePassed && unreadCount > 0);

    if (shouldMark) {
      _lastMarkedChatId = currentChatId;
      _lastMarkTime = now;
      
      debugPrint('ChatScreen: Marking chat as read (unread: $unreadCount, chat changed: $chatChanged)');
      
      await cubit.markChatAsReadBySupport(
        context.read(),
      );
    }
  }

  Future<void> _scrollToBottom() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) async {
        // Use centralized method to mark as read (with debouncing)
        await _markChatAsReadIfNeeded();
        await _scrollToBottom();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          persistentFooterButtons: [
            MessageInput(
              onSendMessage: (String message) async =>
                  context.read<ClientCubit>().sendChatMessage(
                    message: message,
                    environment: context.read(),
                  ),
            ),
          ],
          body: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: CustomScrollView(
              reverse: true,
              controller: _scrollController,
              slivers: [
                if (state.selectedChat == null ||
                    state.selectedChat!.messages.isEmpty)
                  SliverToBoxAdapter(
                    child: const Center(
                      child: Text(
                        "« Aucun message pour le moment.\n Lancez une conversation ! »",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          // Show uploading attachments first (at top since reverse: true)
                          if (index < state.attachmentsBeingUploaded.length) {
                            final attachment = state.attachmentsBeingUploaded[index];
                            return PendingMessageWidget(attachment: attachment);
                          }
                          
                          // Then show actual messages
                          final messageIndex = index - state.attachmentsBeingUploaded.length;
                          return MessageWidget(
                            message: state.selectedChat!.messages[messageIndex],
                          );
                        },
                        childCount: state.selectedChat!.messages.length + 
                                    state.attachmentsBeingUploaded.length,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(child: const SizedBox(height: 10)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PendingMessageWidget extends StatelessWidget {
  final AttachmentItem attachment;
  
  const PendingMessageWidget({super.key, required this.attachment});
  
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.7),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: const Radius.circular(12),
            bottomRight: Radius.zero,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Compact upload indicator
            IntrinsicWidth(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // File type icon
                    Icon(
                      attachment.type == AttachmentType.image
                          ? Icons.image
                          : attachment.type == AttachmentType.video
                              ? Icons.videocam
                              : Icons.insert_drive_file,
                      size: 32,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    // Progress and info
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            attachment.fileName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Progress bar
                        SizedBox(
                          width: 180,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: attachment.uploadProgress,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          attachment.errorMessage ?? 
                              '${(attachment.uploadProgress * 100).toInt()}% • ${attachment.formattedSize}',
                          style: TextStyle(
                            color: attachment.errorMessage != null 
                                ? Colors.red[200]
                                : Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    // Progress percentage in circle with cancel button
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: attachment.uploadProgress,
                                strokeWidth: 3,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                              Text(
                                '${(attachment.uploadProgress * 100).toInt()}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Cancel button
                        InkWell(
                          onTap: () {
                            context.read<ClientCubit>().cancelAttachmentUpload(attachment.id);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Caption if present
            if (attachment.caption != null && attachment.caption!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                attachment.caption!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule, size: 12, color: Colors.white70),
                const SizedBox(width: 4),
                const Text(
                  'En cours d\'envoi',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
