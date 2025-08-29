import 'package:auto_route/annotations.dart';
import 'package:depotcamp/chat/ui/widgets/chat_message_widget.dart';
import 'package:depotcamp/chat/ui/widgets/message_input.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (context, state) async {
        if (state.chatMessages.isNotEmpty) {
          await context.read<HomeCubit>().markChatAsRead();
        }
        await _scrollToBottom();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          persistentFooterButtons: [
            MessageInput(onSendMessage: context.read<HomeCubit>().sendMessage),
          ],
          body: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Stack(
              children: [
                // ==== Background pattern ====
                // Positioned.fill(
                //   child: Image.asset(
                //     'assets/images/bg_vehicles.png', // repeated vehicles image
                //     fit: BoxFit.cover,
                //   ),
                // ),
                CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: SizedBox(
                        width: 100.w,
                        height: 100.w,
                        child: FittedBox(
                          child: Image.asset(
                            'assets/icons/logo.png',
                            fit: BoxFit.contain,
                            height: 150.h,
                          ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(child: verticalSpace(10)),

                    // ==== Live Chat banner ====
                    SliverToBoxAdapter(child: horizontalSpace(6)),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        width: 72.w,
                        height: 72.w,
                        child: FittedBox(
                          child: Image.asset(
                            'assets/icons/live-chat.png',
                            fit: BoxFit.contain,
                            width: 100.w,
                          ),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(child: verticalSpace(20)),

                    // ==== Chat bubbles ====
                    if (state.chatMessages.isEmpty)
                      SliverToBoxAdapter(
                        child: const Center(
                          child: Text(
                            'No messages yet.\nStart a conversation!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        sliver: SliverList.builder(
                          // padding: EdgeInsets.symmetric(horizontal: 16.w),
                          // controller: _scrollController,
                          // reverse: true,
                          itemCount: state.chatMessages.length,
                          itemBuilder: (context, index) {
                            final reversedIndex =
                                state.chatMessages.length - 1 - index;
                            return MessageWidget(
                              message: state.chatMessages[reversedIndex],
                            );
                          },
                        ),
                      ),
                    SliverToBoxAdapter(child: verticalSpace(10)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
