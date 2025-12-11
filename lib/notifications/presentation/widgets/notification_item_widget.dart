import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class NotificationItemWidget extends StatefulWidget {
  const NotificationItemWidget({
    required this.notification,
    super.key,
  });

  final NotificationEntity notification;

  @override
  State<NotificationItemWidget> createState() => _NotificationItemWidgetState();
}

class _NotificationItemWidgetState extends State<NotificationItemWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 48.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      color: ColorsManager.mainBlueColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 24.sp,
                      color: ColorsManager.mainBlueColor,
                    ),
                  ),
                  horizontalSpace(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.notification.title,
                          style: CustomTextStyles.font16MainBlueBold.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ColorsManager.darkGreyColor,
                          ),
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

  Widget _buildMessageContent() {
    final TextStyle messageStyle = CustomTextStyles.font14GreyRegular.copyWith(
      color: ColorsManager.darkGreyColor.withValues(alpha: 0.85),
      height: 1.5,
    );

    if (_isExpanded) {
      return Text(
        widget.notification.message,
        style: messageStyle,
      );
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
