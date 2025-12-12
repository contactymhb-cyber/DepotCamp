import "package:auto_route/annotations.dart";
import "package:depotcamp/chat/presentation/widgets/chat_message_widget.dart";
import "package:depotcamp/chat/presentation/widgets/message_input.dart";
import "package:depotcamp/chat/presentation/widgets/uploading_attachment_widget.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((Duration time) async {
      if (time.inSeconds > 2) {
        await context.read<HomeCubit>().markChatAsRead();
      }
      await _scrollToBottom();
    });
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await context.read<HomeCubit>().markChatAsRead();
    }
  }

  Future<void> _scrollToBottom() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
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
  Widget build(BuildContext context) => BlocConsumer<HomeCubit, HomeState>(
      listener: (BuildContext context, HomeState state) async {
        if (state.chatMessages.isNotEmpty) {
          await context.read<HomeCubit>().markChatAsRead();
        }
        await _scrollToBottom();
      },
      builder: (BuildContext context, HomeState state) => Scaffold(
          backgroundColor: Colors.white,
          persistentFooterButtons: <Widget>[
            MessageInput(onSendMessage: context.read<HomeCubit>().sendMessage),
          ],
          body: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Stack(
              children: <Widget>[
                // ==== Background pattern ====
                Positioned.fill(
                  child: Image.asset(
                    "assets/images/chat_background.png",
                    fit: BoxFit.cover,
                    repeat: ImageRepeat.repeat,
                  ),
                ),
                CustomScrollView(
                  controller: _scrollController,
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Image.asset(
                        "assets/icons/logo-nobg.png",
                        fit: BoxFit.contain,
                        height: 150.h,
                      ),
                    ),

                    // ==== Live Chat banner ====
                    SliverToBoxAdapter(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Image.asset(
                            "assets/icons/live-chat.png",
                            width: 150.w,
                            height: 150.w,
                          ),
                        ],
                      ),
                    ),

                    // ==== Chat bubbles ====
                    if (state.chatMessages.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                          child: Center(
                            child: Text(
                              "Bonjour ${state.client?.firstName ?? "client"}, nous sommes là pour vous aider. Écrivez-nous ici tout ce que vous voulez 😀",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        sliver: SliverList.builder(
                          itemCount: state.chatMessages.length +
                              state.attachmentsBeingUploaded.length,
                          itemBuilder: (BuildContext context, int index) {
                            // Show completed messages first (reversed order)
                            // Firestore returns descending (newest first), we reverse to ascending
                            // so when scrolled to bottom, newest messages are visible
                            if (index < state.chatMessages.length) {
                              final int reversedIndex =
                                  state.chatMessages.length - 1 - index;
                              return MessageWidget(
                                message: state.chatMessages[reversedIndex],
                              );
                            } else {
                              // Show uploading attachments AFTER messages (at bottom)
                              // They're already in chronological order (oldest first)
                              // so newest upload appears at the very bottom
                              final int uploadingIndex =
                                  index - state.chatMessages.length;
                              return UploadingAttachmentWidget(
                                attachment:
                                    state.attachmentsBeingUploaded[uploadingIndex],
                              );
                            }
                          },
                        ),
                      ),
                    SliverToBoxAdapter(child: verticalSpace(10)),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
}
