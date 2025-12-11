import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/domain/entities/notification_entity.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:readmore/readmore.dart";

@RoutePage()
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeCubit>().getClientNotifications();
    });
  }

  @override
  Widget build(BuildContext context) => BlocListener<HomeCubit, HomeState>(
      listener: (BuildContext context, HomeState state) {
        if (state.alertSuccess != null) {
          showSuccessSnackbar(context, state.alertSuccess!);
          context.read<HomeCubit>().clearAlerts();
        }
        if (state.alertFailure != null) {
          showErrorSnackbar(context, state.alertFailure!);
          context.read<HomeCubit>().clearAlerts();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: Text(
            "Notifications",
            style: CustomTextStyles.font18MainBlueBold.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: ColorsManager.mainBlueColor,
          elevation: 0.5,
          centerTitle: true,
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (BuildContext context, HomeState state) => _buildNotificationsList(state),
        ),
      ),
    );

  Widget _buildNotificationsList(HomeState state) {
    if (state.loadingNotifications && state.notifications.isEmpty) {
      return _buildLoadingState();
    }

    if (state.notifications.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: ColorsManager.mainBlueColor,
      backgroundColor: Colors.white,
      onRefresh: () async {
        context.read<HomeCubit>().getClientNotifications();
      },
      child: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: state.notifications.length,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (BuildContext context, int index) => verticalSpace(12),
        itemBuilder: (BuildContext context, int index) => _buildNotificationItem(state.notifications[index]),
      ),
    );
  }

  Widget _buildLoadingState() => ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: 5,
      separatorBuilder: (_, __) => verticalSpace(12),
      itemBuilder: (BuildContext context, int index) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: <Widget>[
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(height: 14.h, color: Colors.grey.shade300),
                    verticalSpace(8),
                    Container(height: 12.h, color: Colors.grey.shade300),
                    verticalSpace(4),
                    Container(
                      width: 80.w,
                      height: 10.h,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );

  Widget _buildEmptyState() => Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.notifications_off_outlined,
              size: 72.sp,
              color: ColorsManager.greyColor.withValues(alpha: 0.4),
            ),
            verticalSpace(16),
            Text(
              "Aucune notification",
              style: CustomTextStyles.font18MainBlueBold.copyWith(
                color: ColorsManager.darkGreyColor,
              ),
            ),
            verticalSpace(8),
            Text(
              "Vous serez notifié dès qu'il y aura de nouvelles informations importantes.",
              style: CustomTextStyles.font14GreyRegular.copyWith(
                color: ColorsManager.greyColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

  Widget _buildNotificationItem(NotificationEntity notification) => Container(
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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Handle notification tap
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
                  Icons.notifications,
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
                      notification.title,
                      style: CustomTextStyles.font16MainBlueBold.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ColorsManager.darkGreyColor,
                      ),
                    ),
                    verticalSpace(6),
                    ReadMoreText(
                      notification.message,
                      trimLines: 3,
                      trimMode: TrimMode.Line,
                      trimCollapsedText: "Voir plus",
                      trimExpandedText: "Voir moins",
                      moreStyle: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.mainBlueColor,
                        fontWeight: FontWeight.w600,
                      ),
                      lessStyle: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.mainBlueColor,
                        fontWeight: FontWeight.w600,
                      ),
                      style: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.darkGreyColor.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                    verticalSpace(6),
                    Text(
                      _formatTimeAgo(notification.timestamp),
                      style: CustomTextStyles.font12GreyRegular.copyWith(
                        fontSize: 12.sp,
                        color: ColorsManager.greyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

  String _formatTimeAgo(DateTime date) {
    final DateTime now = DateTime.now();
    final Duration difference = now.difference(date);

    if (difference.inSeconds < 60) return "À l'instant";
    if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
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
