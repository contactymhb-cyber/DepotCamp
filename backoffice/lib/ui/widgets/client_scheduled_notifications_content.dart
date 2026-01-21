import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_create_scheduled_notification.dart';
import 'package:depotcamp_backoffice/ui/widgets/scheduled_notification_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClientScheduledNotificationsContent extends StatefulWidget {
  final Client client;

  const ClientScheduledNotificationsContent({super.key, required this.client});

  @override
  State<ClientScheduledNotificationsContent> createState() =>
      _ClientScheduledNotificationsContentState();
}

class _ClientScheduledNotificationsContentState
    extends State<ClientScheduledNotificationsContent> {
  @override
  void initState() {
    super.initState();
    // Fetch scheduled notifications when tab is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ClientCubit>()
          .fetchScheduledNotifications(context.read<Environment>());
    });
  }

  void _refreshNotifications() {
    context
        .read<ClientCubit>()
        .fetchScheduledNotifications(context.read<Environment>());
  }

  void _showCreateNotificationDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          DialogCreateScheduledNotification(client: widget.client),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        // Show success message
        if (state.scheduledNotificationOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opération réussie'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          context.read<ClientCubit>().clearScheduledNotificationOperationFlags();
        }

        // Show error message
        if (state.scheduledNotificationError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.scheduledNotificationError!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
          context.read<ClientCubit>().clearScheduledNotificationOperationFlags();
        }
      },
      builder: (context, state) {
        final pendingCount = state.scheduledNotifications
            .where((notification) => notification.status == 'pending')
            .length;
        final canCreateMore = pendingCount < 4;

        // Count by status
        final totalCount = state.scheduledNotifications.length;
        final sentCount =
            state.scheduledNotifications.where((n) => n.status == 'sent').length;
        final cancelledCount = state.scheduledNotifications
            .where((n) => n.status == 'cancelled')
            .length;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title, count, and action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notifications planifiées',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Pending count
                        Text(
                          '$pendingCount/4 notifications en attente',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Total count
                        Text(
                          'Total: $totalCount notification${totalCount > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Status breakdown
                        Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          children: [
                            _buildStatusCount(
                              'En attente',
                              pendingCount,
                              Colors.amber,
                            ),
                            _buildStatusCount(
                              'Envoyée',
                              sentCount,
                              Colors.green,
                            ),
                            _buildStatusCount(
                              'Annulée',
                              cancelledCount,
                              Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      // Refresh button
                      IconButton(
                        onPressed: state.loadingScheduledNotifications
                            ? null
                            : _refreshNotifications,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Actualiser',
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      // Create notification button
                      ElevatedButton.icon(
                        onPressed: canCreateMore &&
                                !state.creatingScheduledNotification
                            ? _showCreateNotificationDialog
                            : null,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Créer une notification'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[300],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Info message if limit reached
              if (!canCreateMore)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Le client a atteint la limite maximale de 4 notifications en attente',
                          style: TextStyle(
                            color: Colors.orange[900],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Notifications list
              Expanded(
                child: state.loadingScheduledNotifications
                    ? const Center(child: CircularProgressIndicator())
                    : state.scheduledNotifications.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune notification planifiée pour ce client',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Créez une notification pour commencer',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.scheduledNotifications.length,
                            itemBuilder: (context, index) {
                              final notification =
                                  state.scheduledNotifications[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: ScheduledNotificationListItem(
                                  notification: notification,
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusCount(String label, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $count',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
