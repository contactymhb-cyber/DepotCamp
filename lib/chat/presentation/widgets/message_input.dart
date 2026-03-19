import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/chat/presentation/screens/attachment_preview_screen.dart";
import "package:depotcamp/chat/presentation/widgets/attachment_menu_bottom_sheet.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";

class MessageInput extends StatefulWidget {
  const MessageInput({required this.onSendMessage, super.key});

  final ValueChanged<String> onSendMessage;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final bool currentHasText = _controller.text.trim().isNotEmpty;
    if (currentHasText != _hasText) {
      setState(() {
        _hasText = currentHasText;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (BuildContext context, HomeState state) => Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE6E5EB),
            borderRadius: BorderRadius.circular(25.r),
            border: Border.all(color: const Color(0xFFD1D5DB), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              // Attachment icon inside input field
              Padding(
                padding: EdgeInsets.only(left: 12.w, bottom: 10.h),
                child: GestureDetector(
                  onTap: state.sendingMessage
                      ? null
                      : () {
                          AttachmentMenuBottomSheet.show(
                            context,
                            onAttachmentsSelected:
                                (List<AttachmentItem> attachments) {
                                  if (attachments.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (BuildContext context) =>
                                            AttachmentPreviewScreen(
                                              attachments: attachments,
                                            ),
                                      ),
                                    );
                                  }
                                },
                          );
                        },
                  child: Icon(
                    Icons.attach_file,
                    color: state.sendingMessage
                        ? Colors.grey.shade400
                        : const Color(0xFF6B7280),
                    size: 22.sp,
                  ),
                ),
              ),
              // Text input field
              Expanded(
                child: TextFormField(
                  enabled: !state.sendingMessage,
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: const Color(0xFF1F2937),
                  ),
                  decoration: InputDecoration(
                    hintText: "Écrire un message...",
                    hintStyle: TextStyle(
                      color: const Color(0xFF9CA3AF),
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                  ),
                ),
              ),
              // Send button inside the card
              Padding(
                padding: EdgeInsets.all(8.w),
                child: GestureDetector(
                  onTap: () {
                    if (_formKey.currentState!.validate()) {
                      if (_controller.text.trim().isNotEmpty) {
                        widget.onSendMessage(_controller.text);
                        _controller.clear();
                      }
                    }
                  },
                  child: Center(
                    child: Builder(
                      builder: (BuildContext context) {
                        if (state.sendingMessage) {
                          return const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: ColorsManager.chatBlueColor,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        }
                        return SizedBox(
                          width: 32.w,
                          height: 32.h,
                          child: Center(
                            child: SvgPicture.asset(
                              "assets/icons/up-arrow.svg",
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
