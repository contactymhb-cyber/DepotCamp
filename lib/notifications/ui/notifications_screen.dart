import 'package:auto_route/auto_route.dart';
import 'package:depotcamp/app/repository/notification.dart';
import 'package:depotcamp/app/ui/theme/colors_manager.dart';
import 'package:depotcamp/app/ui/theme/custom_text_styles.dart';
import 'package:depotcamp/core/ui/helpers/snackbars.dart';
import 'package:depotcamp/core/ui/helpers/spacing.dart';
import 'package:depotcamp/home/ui/state/cubit/home_cubit.dart';
import 'package:depotcamp/home/ui/state/cubit/home_state.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:readmore/readmore.dart';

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
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      listener: (context, state) {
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
            'Notifications',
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
          builder: (context, state) {
            return _buildNotificationsList(state);
          },
        ),
      ),
    );
  }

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
      strokeWidth: 2.5,
      onRefresh: () async {
        context.read<HomeCubit>().getClientNotifications();
      },
      child: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: state.notifications.length,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (context, index) => verticalSpace(12),
        itemBuilder: (context, index) {
          return _buildNotificationItem(state.notifications[index]);
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: 5,
      separatorBuilder: (_, __) => verticalSpace(12),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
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
                  children: [
                    Container(height: 14.h, color: Colors.grey.shade300),
                    verticalSpace(8),
                    Container(height: 12.h, color: Colors.grey.shade300),
                    verticalSpace(4),
                    Container(width: 80.w, height: 10.h, color: Colors.grey.shade300),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 72.sp,
              color: ColorsManager.greyColor.withOpacity(0.4),
            ),
            verticalSpace(16),
            Text(
              'Aucune notification',
              style: CustomTextStyles.font18MainBlueBold.copyWith(
                color: ColorsManager.darkGreyColor,
              ),
            ),
            verticalSpace(8),
            Text(
              'Vous serez notifié dès qu\'il y aura de nouvelles informations importantes.',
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
  }

  Widget _buildNotificationItem(Notification notification) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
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
            children: [
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: ColorsManager.mainBlueColor.withOpacity(0.1),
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
                  children: [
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
                      trimCollapsedText: 'Voir plus',
                      trimExpandedText: 'Voir moins',
                      moreStyle: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.mainBlueColor,
                        fontWeight: FontWeight.w600,
                      ),
                      lessStyle: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.mainBlueColor,
                        fontWeight: FontWeight.w600,
                      ),
                      style: CustomTextStyles.font14GreyRegular.copyWith(
                        color: ColorsManager.darkGreyColor.withOpacity(0.85),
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
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) return 'À l\'instant';
    if (difference.inMinutes < 60) return 'Il y a ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Il y a ${difference.inHours} h';
    if (difference.inDays < 30) return 'Il y a ${difference.inDays} j';
    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'Il y a $months mois';
    }
    final years = (difference.inDays / 365).floor();
    return 'Il y a $years ans';
  }
}
