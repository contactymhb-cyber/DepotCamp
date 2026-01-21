import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/scheduled_notification.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_edit_scheduled_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ScheduledNotificationListItem extends StatelessWidget {
  final ScheduledNotification notification;

  const ScheduledNotificationListItem({
    super.key,
    required this.notification,
  });

  Color _getStatusColor() {
    switch (notification.status) {
      case 'pending':
        return Colors.amber;
      case 'sent':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    switch (notification.status) {
      case 'pending':
        return 'En attente';
      case 'sent':
        return 'Envoyée';
      case 'failed':
        return 'Échec';
      case 'cancelled':
        return 'Annulée';
      default:
        return notification.status;
    }
  }

  Color _getTypeColor() {
    switch (notification.type) {
      case 'lavage':
        return Colors.blue;
      case 'photoshoot':
        return Colors.purple;
      case 'vehicleOnline':
        return Colors.orange;
      case 'newVisite':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getTypeLabel() {
    switch (notification.type) {
      case 'lavage':
        return 'Lavage';
      case 'photoshoot':
        return 'Shooting';
      case 'vehicleOnline':
        return 'Véhicule en ligne';
      case 'newVisite':
        return 'Nouvelle visite';
      default:
        return notification.type;
    }
  }

  IconData _getTypeIcon() {
    switch (notification.type) {
      case 'lavage':
        return Icons.local_car_wash;
      case 'photoshoot':
        return Icons.photo_camera;
      case 'vehicleOnline':
        return Icons.cloud_upload;
      case 'newVisite':
        return Icons.event;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(DateTime date) {
    // Convert UTC from server to local time for display
    final localDate = date.toLocal();
    return DateFormat('dd/MM/yyyy à HH:mm').format(localDate);
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  bool _canEdit() {
    // Compare in local time
    return notification.status == 'pending' &&
        notification.scheduleTime.toLocal().isAfter(DateTime.now());
  }

  bool _canCancel() {
    return notification.status == 'pending';
  }

  bool _canDelete() {
    return notification.status == 'cancelled' || notification.status == 'sent';
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) =>
          DialogEditScheduledNotification(notification: notification),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocBuilder<ClientCubit, ClientState>(
        builder: (context, state) {
          final isCancelling = state.cancellingScheduledNotification;

          return PopScope(
            canPop: !isCancelling,
            child: AlertDialog(
              title: const Text('Annuler la notification ?'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cette action est irréversible.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text('La notification sera annulée et ne sera pas envoyée.'),
                  SizedBox(height: 12),
                  Text(
                    'Êtes-vous sûr de vouloir continuer ?',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      isCancelling ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Non, garder'),
                ),
                ElevatedButton(
                  onPressed: isCancelling
                      ? null
                      : () async {
                          await context
                              .read<ClientCubit>()
                              .cancelScheduledNotification(
                                environment: context.read<Environment>(),
                                notificationId: notification.notificationId,
                              );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: isCancelling
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Annulation...'),
                          ],
                        )
                      : const Text('Oui, annuler'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocBuilder<ClientCubit, ClientState>(
        builder: (context, state) {
          final isDeleting = state.deletingScheduledNotification;

          return PopScope(
            canPop: !isDeleting,
            child: AlertDialog(
              title: const Text('Supprimer définitivement ?'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cette action est irréversible.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                      'La notification sera supprimée définitivement de la base de données.'),
                  SizedBox(height: 12),
                  Text(
                    'Êtes-vous sûr de vouloir continuer ?',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      isDeleting ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Non, garder'),
                ),
                ElevatedButton(
                  onPressed: isDeleting
                      ? null
                      : () async {
                          await context
                              .read<ClientCubit>()
                              .deleteScheduledNotification(
                                environment: context.read<Environment>(),
                                notificationId: notification.notificationId,
                              );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: isDeleting
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Suppression...'),
                          ],
                        )
                      : const Text('Oui, supprimer'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (context, state) {
        final isDeleting = state.deletingScheduledNotification;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Title and Badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      children: [
                        // Type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getTypeColor().withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _getTypeColor(),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getTypeIcon(),
                                size: 16,
                                color: _getTypeColor(),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _getTypeLabel(),
                                style: TextStyle(
                                  color: _getTypeColor(),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _getStatusColor(),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            _getStatusText(),
                            style: TextStyle(
                              color: _getStatusColor(),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Body (truncated)
                Text(
                  _truncateText(notification.body, 100),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Dates
                Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  children: [
                    _buildDateInfo(
                      icon: Icons.calendar_today,
                      label: 'Créée',
                      date: notification.createdAt,
                    ),
                    _buildDateInfo(
                      icon: Icons.schedule,
                      label: 'Planifiée pour',
                      date: notification.scheduleTime,
                      isHighlight: notification.status == 'pending',
                    ),
                    if (notification.sentAt != null)
                      _buildDateInfo(
                        icon: Icons.check_circle_outline,
                        label: 'Envoyée le',
                        date: notification.sentAt!,
                      ),
                  ],
                ),

                // Action buttons
                if (_canEdit() || _canCancel() || _canDelete()) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_canEdit())
                        OutlinedButton.icon(
                          onPressed: () => _showEditDialog(context),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Modifier'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      if (_canEdit() && _canCancel()) const SizedBox(width: 12),
                      if (_canCancel())
                        ElevatedButton.icon(
                          onPressed: state.cancellingScheduledNotification
                              ? null
                              : () => _showCancelDialog(context),
                          icon: state.cancellingScheduledNotification
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.cancel, size: 18),
                          label: Text(state.cancellingScheduledNotification
                              ? 'Annulation...'
                              : 'Annuler'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      if (_canDelete()) ...[
                        if (_canEdit() || _canCancel())
                          const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed:
                              isDeleting ? null : () => _showDeleteDialog(context),
                          icon: isDeleting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.delete_forever, size: 18),
                          label:
                              Text(isDeleting ? 'Suppression...' : 'Supprimer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateInfo({
    required IconData icon,
    required String label,
    required DateTime date,
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isHighlight ? Colors.blue[700] : Colors.grey[600],
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              _formatDate(date),
              style: TextStyle(
                fontSize: 13,
                color: isHighlight ? Colors.blue[900] : Colors.black87,
                fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
