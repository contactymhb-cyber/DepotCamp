import "package:auto_route/auto_route.dart";
import "package:depotcamp/app/presentation/theme/colors_manager.dart";
import "package:depotcamp/app/presentation/theme/custom_text_styles.dart";
import "package:depotcamp/core/presentation/helpers/snackbars.dart";
import "package:depotcamp/core/presentation/helpers/spacing.dart";
import "package:depotcamp/home/presentation/state/cubit/home_cubit.dart";
import "package:depotcamp/home/presentation/state/cubit/home_state.dart";
import "package:depotcamp/notifications/presentation/widgets/notification_item_widget.dart";
import "package:depotcamp/notifications/presentation/widgets/notifications_empty_widget.dart";
import "package:depotcamp/notifications/presentation/widgets/notifications_loading_widget.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

@RoutePage()
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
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
      return const NotificationsLoadingWidget();
    }

    if (state.notifications.isEmpty) {
      return const NotificationsEmptyWidget();
    }

    return RefreshIndicator(
      color: ColorsManager.mainBlueColor,
      backgroundColor: Colors.white,
      onRefresh: () async {
        // Notifications are already synced in real-time via Firestore listener
        // Just complete the refresh animation for better UX
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: ListView.separated(
        padding: EdgeInsets.all(16.w),
        itemCount: state.notifications.length,
        physics: const AlwaysScrollableScrollPhysics(),
        separatorBuilder: (BuildContext context, int index) =>
            verticalSpace(12),
        itemBuilder: (BuildContext context, int index) =>
            NotificationItemWidget(notification: state.notifications[index]),
      ),
    );
  }
}
