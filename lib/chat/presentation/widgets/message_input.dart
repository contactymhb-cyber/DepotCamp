import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/chat/domain/entities/attachment_item.dart";
import "package:depotcamp/chat/presentation/screens/attachment_preview_screen.dart";
import "package:depotcamp/chat/presentation/widgets/attachment_menu_bottom_sheet.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class MessageInput extends StatefulWidget {
  const MessageInput({required this.onSendMessage, super.key});

  final ValueChanged<String> onSendMessage;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (BuildContext context, HomeState state) => Container(
        padding: EdgeInsets.all(12.w),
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
          child: IntrinsicHeight(
            child: Row(
              children: <Widget>[
                // Attachment button
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    GestureDetector(
                      onTap: state.sendingMessage
                          ? null
                          : () {
                              AttachmentMenuBottomSheet.show(
                                context,
                                onAttachmentsSelected: (List<AttachmentItem> attachments) {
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
                      child: Container(
                        width: 45.w,
                        height: 45.w,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: state.sendingMessage
                              ? Colors.grey.shade300
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.attach_file,
                          color: state.sendingMessage
                              ? Colors.grey.shade400
                              : ColorsManager.darkGreyColor,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                horizontalSpace(10),
                Expanded(
                  child: TextFormField(
                    enabled: !state.sendingMessage,
                    controller: _controller,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Écrire un message...",
                      hintStyle: CustomTextStyles.font14GreyRegular,
                      filled: true,
                      fillColor: const Color(0xFFE8F5E9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.4),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.5),
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.r),
                        borderSide: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.w,
                      ),
                    ),
                  ),
                ),
                horizontalSpace(10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          if (_controller.text.isNotEmpty) {
                            widget.onSendMessage(_controller.text);
                            _controller.clear();
                          }
                        }
                      },
                      child: Container(
                        width: 45.w,
                        height: 45.w,
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: ColorsManager.mainGreenColor,
                          shape: BoxShape.circle,
                        ),
                        child: Builder(
                          builder: (BuildContext context) {
                            if (state.sendingMessage) {
                              return const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                                constraints: BoxConstraints.tightFor(
                                  width: 16,
                                  height: 16,
                                ),
                              );
                            }
                            return const Icon(Icons.send, color: Colors.white);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
  );
}
