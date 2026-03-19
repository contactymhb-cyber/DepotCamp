import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class NotificationItemWidget extends StatefulWidget {
  const NotificationItemWidget({required this.notification, super.key});

  final NotificationEntity notification;

  @override
  State<NotificationItemWidget> createState() => _NotificationItemWidgetState();
}

class _NotificationItemWidgetState extends State<NotificationItemWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !widget.notification.readByClient;
    final bool isChat = widget.notification.chat;

    return Container(
      decoration: BoxDecoration(
        color: isUnread && !isChat
            ? ColorsManager.mainBlueColor.withValues(alpha: 0.02)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isUnread && !isChat
            ? Border.all(
                color: ColorsManager.mainBlueColor.withValues(alpha: 0.2),
                width: 1.5,
              )
            : null,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Mark as read if unread and not a chat notification
            if (isUnread && !isChat) {
              context.read<HomeCubit>().markNotificationAsRead(
                widget.notification.id,
              );
            }

            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    Container(
                      width: 48.w,
                      height: 48.h,
                      decoration: BoxDecoration(
                        color: ColorsManager.mainBlueColor.withValues(
                          alpha: 0.1,
                        ),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: FittedBox(
                        child: Image.asset(
                          "assets/icons/notification-bell.webp",
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    if (isUnread && !isChat)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 12.w,
                          height: 12.h,
                          decoration: BoxDecoration(
                            color: ColorsManager.mainBlueColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                horizontalSpace(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              widget.notification.title,
                              style: CustomTextStyles.font16MainBlueBold
                                  .copyWith(
                                    fontWeight: isUnread && !isChat
                                        ? FontWeight.w800
                                        : FontWeight.w700,
                                    color: ColorsManager.darkGreyColor,
                                  ),
                            ),
                          ),
                          if (isUnread && !isChat)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: ColorsManager.mainBlueColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Nouveau",
                                style: CustomTextStyles.font12GreyRegular
                                    .copyWith(
                                      fontSize: 10.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      verticalSpace(8),
                      _buildMessageContent(),
                      verticalSpace(8),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.access_time,
                            size: 12.sp,
                            color: ColorsManager.greyColor,
                          ),
                          horizontalSpace(4),
                          Text(
                            _formatTimeAgo(widget.notification.timestamp),
                            style: CustomTextStyles.font12GreyRegular.copyWith(
                              fontSize: 12.sp,
                              color: ColorsManager.greyColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                horizontalSpace(8),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 20.sp,
                  color: ColorsManager.greyColor.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent() {
    final TextStyle messageStyle = CustomTextStyles.font14GreyRegular.copyWith(
      color: ColorsManager.darkGreyColor.withValues(alpha: 0.85),
      height: 1.5,
    );

    if (_isExpanded) {
      return Text(widget.notification.message, style: messageStyle);
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextPainter textPainter = TextPainter(
          text: TextSpan(
            text: widget.notification.message,
            style: messageStyle,
          ),
          maxLines: 2,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(maxWidth: constraints.maxWidth);

        final bool needsEllipsis = textPainter.didExceedMaxLines;

        if (!needsEllipsis) {
          return Text(
            widget.notification.message,
            style: messageStyle,
            maxLines: 2,
          );
        }

        return Text(
          widget.notification.message,
          style: messageStyle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }

  String _formatTimeAgo(DateTime date) {
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(date);

    if (difference.inSeconds < 60) return "À l'instant";
    if (difference.inMinutes < 60) {
      return "Il y a ${difference.inMinutes} min";
    }
    if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
    if (difference.inDays < 30) return "Il y a ${difference.inDays} j";
    if (difference.inDays < 365) {
      final int months = (difference.inDays / 30).floor();
      return "Il y a $months mois";
    }
    final int years = (difference.inDays / 365).floor();
    return "Il y a $years ans";
  }
}
