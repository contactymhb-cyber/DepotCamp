import "dart:async";

import "package:auto_route/annotations.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/chat/presentation/widgets/chat_message_widget.dart";
import "package:depotcamp/chat/presentation/widgets/date_header_widget.dart";
import "package:depotcamp/chat/presentation/widgets/message_input.dart";
// import "package:depotcamp/chat/presentation/widgets/sticky_date_header_widget.dart"; // TODO: Re-enable later
import "package:depotcamp/chat/presentation/widgets/uploading_attachment_widget.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/domain/entities/chat_message.dart";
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
  // TODO: Add SingleTickerProviderStateMixin when re-enabling sticky header
  final ScrollController _scrollController = ScrollController();
  bool _hasMarkedAsReadOnInit = false;
  double _lastMaxScrollExtent = 0;
  bool _shouldAutoScroll = true;
  Timer? _autoScrollDebounce;

  // Sticky header state - TODO: Re-enable in the future
  // DateTime? _currentVisibleDate;
  // bool _showStickyHeader = false;
  // Timer? _hideHeaderTimer;
  // late AnimationController _headerAnimationController;
  // late Animation<double> _headerAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // TODO: Re-enable sticky header initialization in the future
    // Initialize animation controller for sticky header
    // _headerAnimationController = AnimationController(
    //   duration: const Duration(milliseconds: 200),
    //   vsync: this,
    // );
    // _headerAnimation = CurvedAnimation(
    //   parent: _headerAnimationController,
    //   curve: Curves.easeInOut,
    // );

    // Add scroll listener to detect content expansion (images loading)
    _scrollController.addListener(_onScrollExtentChange);

    // Mark messages as read immediately when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasMarkedAsReadOnInit) {
        _hasMarkedAsReadOnInit = true;
        _markMessagesAsRead();
        // Use animated scroll on initial load for smooth user experience
        _scrollToBottom(animate: true);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Mark as read when app returns from background while viewing chat
    if (state == AppLifecycleState.resumed && mounted) {
      _markMessagesAsRead();
    }
  }

  /// Marks all chat messages as read
  Future<void> _markMessagesAsRead() async {
    if (!mounted) return;

    try {
      await context.read<HomeCubit>().markChatAsRead();
      debugPrint("✅ Chat messages marked as read");
    } catch (error) {
      debugPrint("❌ Failed to mark messages as read: $error");
    }
  }

  /// Detects when content expands (e.g., images loading) and auto-scrolls
  void _onScrollExtentChange() {
    if (!mounted || !_scrollController.hasClients || !_shouldAutoScroll) return;

    final double currentMaxExtent = _scrollController.position.maxScrollExtent;
    final double currentOffset = _scrollController.offset;

    // Check if we're near the bottom (within 100 pixels)
    final bool isNearBottom = currentOffset >= currentMaxExtent - 100;

    // If content expanded (e.g., image loaded) and we're near bottom
    if (currentMaxExtent > _lastMaxScrollExtent && isNearBottom) {
      debugPrint(
        "📏 Content expanded from $_lastMaxScrollExtent to $currentMaxExtent - auto-scrolling",
      );

      // Debounce to avoid too many scroll attempts
      _autoScrollDebounce?.cancel();
      _autoScrollDebounce = Timer(const Duration(milliseconds: 100), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 50,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }

    _lastMaxScrollExtent = currentMaxExtent;
  }

  Future<void> _scrollToBottom({bool animate = true}) async {
    if (!mounted || !_scrollController.hasClients) return;

    // Enable auto-scroll for content expansion
    _shouldAutoScroll = true;

    // Use scheduler to ensure all frames are rendered
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scrollController.hasClients) return;

      // Additional delay to ensure images and complex widgets are laid out
      await Future<void>.delayed(const Duration(milliseconds: 200));

      if (!mounted || !_scrollController.hasClients) return;

      // Get the max scroll extent
      final double targetScroll = _scrollController.position.maxScrollExtent;

      // Add a small buffer to ensure we're really at the bottom
      final double scrollTarget = targetScroll + 50;

      try {
        if (animate) {
          // Smooth animation for better UX
          await _scrollController.animateTo(
            scrollTarget,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
          );
        } else {
          // Jump immediately (for initial load)
          _scrollController.jumpTo(scrollTarget);
        }

        // Update last max extent after scrolling
        if (_scrollController.hasClients) {
          _lastMaxScrollExtent = _scrollController.position.maxScrollExtent;
        }

        // Keep monitoring for content expansion (images loading)
        // for a few more seconds
        await Future<void>.delayed(const Duration(seconds: 2));
        if (mounted && _scrollController.hasClients) {
          final double currentScroll = _scrollController.offset;
          final double newMaxScroll =
              _scrollController.position.maxScrollExtent;

          // If we're not at the bottom, scroll again
          if (currentScroll < newMaxScroll - 20) {
            debugPrint(
              "🔄 Final adjustment scroll - content expanded after initial scroll",
            );
            await _scrollController.animateTo(
              newMaxScroll + 50,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
            _lastMaxScrollExtent = newMaxScroll;
          }
        }
      } catch (e) {
        debugPrint("Error scrolling to bottom: $e");
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScrollExtentChange);
    _scrollController.dispose();
    _autoScrollDebounce?.cancel();
    // _hideHeaderTimer?.cancel(); // TODO: Re-enable later
    // _headerAnimationController.dispose(); // TODO: Re-enable later
    super.dispose();
  }

  // TODO: Re-enable sticky header functionality in the future
  /// Scroll listener to update sticky header
  // void _onScroll() {
  //   if (!mounted) return;

  //   // Cancel previous hide timer
  //   _hideHeaderTimer?.cancel();

  //   // Determine current visible date based on scroll position
  //   final DateTime? visibleDate = _getCurrentVisibleDate();

  //   if (visibleDate != null) {
  //     if (_currentVisibleDate != visibleDate) {
  //       // Date changed, update and show header
  //       setState(() {
  //         _currentVisibleDate = visibleDate;
  //         _showStickyHeader = true;
  //       });
  //       _headerAnimationController.forward();
  //     } else if (!_showStickyHeader) {
  //       // Same date but header was hidden, show it
  //       setState(() {
  //         _showStickyHeader = true;
  //       });
  //       _headerAnimationController.forward();
  //     }

  //     // Set timer to hide header after 2 seconds of no scrolling
  //     _hideHeaderTimer = Timer(const Duration(seconds: 2), () {
  //       if (mounted) {
  //         _headerAnimationController.reverse().then((_) {
  //           if (mounted) {
  //             setState(() {
  //               _showStickyHeader = false;
  //             });
  //           }
  //         });
  //       }
  //     });
  //   }
  // }

  // /// Determines which date is currently visible based on scroll position
  // DateTime? _getCurrentVisibleDate() {
  //   if (!_scrollController.hasClients) return null;

  //   final double scrollOffset = _scrollController.offset;
  //   final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
  //   if (renderBox == null) return null;

  //   // Calculate viewport center position
  //   final double viewportHeight = renderBox.size.height;
  //   final double viewportCenter = scrollOffset + (viewportHeight / 2);

  //   // Get messages from state
  //   final HomeState state = context.read<HomeCubit>().state;
  //   if (state.chatMessages.isEmpty) return null;

  //   final List<ChatMessage> chronologicalMessages = state.chatMessages.reversed.toList();
  //   final List<dynamic> items = _buildMessageItemsWithDateHeaders(chronologicalMessages);

  //   if (items.isEmpty) return null;

  //   // Estimate average item height (rough approximation)
  //   const double estimatedHeaderHeight = 50.0;
  //   const double estimatedMessageHeight = 80.0;
  //   const double logoHeight = 150.0; // Logo at top
  //   const double chatBannerHeight = 150.0; // Live chat banner

  //   // Start after the static header content
  //   double currentOffset = logoHeight + chatBannerHeight;
  //   DateTime? currentDate;
  //   double dateStartOffset = currentOffset;

  //   // Traverse items and estimate positions
  //   for (final dynamic item in items) {
  //     if (item is DateTime) {
  //       // If we were tracking a previous date and viewport center is before current position,
  //       // it means the center is in the previous date section
  //       if (currentDate != null && viewportCenter < currentOffset) {
  //         return currentDate;
  //       }

  //       // Start new date section
  //       currentDate = item;
  //       dateStartOffset = currentOffset;
  //       currentOffset += estimatedHeaderHeight;
  //     } else if (item is ChatMessage) {
  //       currentOffset += estimatedMessageHeight;

  //       // Check if viewport center is within this message's range
  //       if (currentDate != null &&
  //           viewportCenter >= dateStartOffset &&
  //           viewportCenter < currentOffset) {
  //         return currentDate;
  //       }
  //     }
  //   }

  //   // If we're at the end and still have a current date, return it
  //   return currentDate;
  // }

  /// Groups messages by date and returns a list of items (messages or date headers)
  List<dynamic> _buildMessageItemsWithDateHeaders(List<ChatMessage> messages) {
    if (messages.isEmpty) return <dynamic>[];

    final List<dynamic> items = <dynamic>[];
    DateTime? lastDate;

    // Messages are already in chronological order (oldest first)
    for (final ChatMessage message in messages) {
      final DateTime messageDate = DateTime(
        message.timestamp.year,
        message.timestamp.month,
        message.timestamp.day,
      );

      // Add date header if it's a new day
      if (lastDate == null || messageDate != lastDate) {
        items.add(messageDate); // Add date as marker
        lastDate = messageDate;
      }

      items.add(message); // Add message
    }

    return items;
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<HomeCubit, HomeState>(
    listener: (BuildContext context, HomeState state) async {
      // Mark as read when new messages arrive while viewing chat
      if (state.chatMessages.isNotEmpty && mounted) {
        await _markMessagesAsRead();
      }
      // Auto-scroll to bottom when messages update (with smooth animation)
      _scrollToBottom(animate: true);
    },
    builder: (BuildContext context, HomeState state) => Scaffold(
      backgroundColor: Colors.white,
      persistentFooterDecoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: const <BoxShadow>[],
        border: Border.all(color: Colors.transparent),
      ),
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
            // Positioned.fill(
            //   child: Image.asset(
            //     "assets/images/chat_background.png",
            //     fit: BoxFit.cover,
            //     repeat: ImageRepeat.repeat,
            //   ),
            // ),
            CustomScrollView(
              controller: _scrollController,
              slivers: <Widget>[
                const SliverToBoxAdapter(child: SizedBox(height: 50)),
                SliverToBoxAdapter(
                  child: Image.asset(
                    "assets/icons/logo-chat.png",
                    fit: BoxFit.contain,
                    height: 150.h,
                  ),
                ),

                // ==== Talk Together banner ====
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              "Papotons un peu :)",
                              style: CustomTextStyles.font28MainBlueBold
                                  .copyWith(
                                    color: const Color(0xFF596B96),
                                    fontWeight: FontWeight.w900,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                "(du lundi au samedi de 9h00 à 16h00, hors jours fériés)",
                                style: TextStyle(
                                  color: Color(0xFF737272),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                        const Divider(thickness: 2),
                      ],
                    ),
                  ),
                ),

                // ==== Chat bubbles ====
                if (state.chatMessages.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 16.h,
                      ),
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
                  Builder(
                    builder: (BuildContext context) {
                      // Build items list once per state update
                      final List<ChatMessage> chronologicalMessages = state
                          .chatMessages
                          .reversed
                          .toList();
                      final List<dynamic> messageItems =
                          _buildMessageItemsWithDateHeaders(
                            chronologicalMessages,
                          );

                      return SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        sliver: SliverList.builder(
                          itemCount:
                              messageItems.length +
                              state.attachmentsBeingUploaded.length,
                          itemBuilder: (BuildContext context, int index) {
                            // Show messages and date headers first
                            if (index < messageItems.length) {
                              final dynamic item = messageItems[index];
                              if (item is DateTime) {
                                // Date header
                                return DateHeaderWidget(date: item);
                              } else if (item is ChatMessage) {
                                // Message
                                return MessageWidget(message: item);
                              }
                              return const SizedBox.shrink();
                            } else {
                              // Show uploading attachments AFTER messages (at bottom)
                              final int uploadingIndex =
                                  index - messageItems.length;
                              return UploadingAttachmentWidget(
                                attachment: state
                                    .attachmentsBeingUploaded[uploadingIndex],
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                SliverToBoxAdapter(child: verticalSpace(10)),
              ],
            ),

            // ==== Sticky Date Header ====
            // TODO: Re-enable sticky header in the future
            // Hidden for now - will be worked on later
            // if (_showStickyHeader && _currentVisibleDate != null)
            //   Positioned(
            //     top: 0,
            //     left: 0,
            //     right: 0,
            //     child: SafeArea(
            //       child: StickyDateHeaderWidget(
            //         date: _currentVisibleDate!,
            //         animation: _headerAnimation,
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    ),
  );
}
