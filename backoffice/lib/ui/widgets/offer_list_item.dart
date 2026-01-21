import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/offer.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_edit_offer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class OfferListItem extends StatelessWidget {
  final Offer offer;

  const OfferListItem({super.key, required this.offer});

  Color _getStatusColor() {
    switch (offer.status) {
      case 'pending':
        return Colors.amber;
      case 'active':
        return Colors.blue;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    switch (offer.status) {
      case 'pending':
        return 'En attente';
      case 'active':
        return 'Active';
      case 'accepted':
        return 'Acceptée';
      case 'rejected':
        return 'Rejetée';
      default:
        return offer.status;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm').format(date.toLocal());
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => DialogEditOffer(offer: offer),
    );
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return '${formatter.format(price)} €';
  }

  void _showActivateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocBuilder<ClientCubit, ClientState>(
        builder: (context, state) {
          final isActivating = state.activatingOffer;
          
          return PopScope(
            canPop: !isActivating,
            child: AlertDialog(
              title: const Text('Activer l\'offre ?'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'En activant cette offre :',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text('• Une notification sera envoyée au client'),
                  Text('• L\'application client sera bloquée'),
                  Text('• Le client aura 24h pour accepter ou rejeter'),
                  Text('• L\'offre ne pourra plus être annulée'),
                  SizedBox(height: 12),
                  Text(
                    'Êtes-vous sûr de vouloir continuer ?',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isActivating ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: isActivating
                      ? null
                      : () async {
                          await context.read<ClientCubit>().activateOffer(
                                environment: context.read<Environment>(),
                                offerId: offer.offerId,
                              );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: isActivating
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
                            Text('Activation...'),
                          ],
                        )
                      : const Text('Activer'),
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
        final isActivating = state.activatingOffer;
        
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
                // Header: Price and Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatPrice(offer.price),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor().withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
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
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Notification details
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.notifications_outlined,
                              size: 18, color: Colors.grey[700]),
                          const SizedBox(width: 8),
                          const Text(
                            'Notification',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Titre: ${offer.notificationTitle}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        'Corps: ${offer.notificationBody}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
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
                      date: offer.createdAt,
                    ),
                    if (offer.scheduleTime != null && offer.status == 'pending')
                      _buildDateInfo(
                        icon: Icons.schedule_send,
                        label: 'Planifiée pour',
                        date: offer.scheduleTime!,
                        isHighlight: true,
                      ),
                    if (offer.activatedAt != null)
                      _buildDateInfo(
                        icon: Icons.play_circle_outline,
                        label: 'Activée',
                        date: offer.activatedAt!,
                      ),
                    if (offer.expiresAt != null && offer.status == 'active')
                      _buildDateInfo(
                        icon: Icons.access_time,
                        label: 'Expire',
                        date: offer.expiresAt!,
                        isWarning: offer.expiresAt!.isBefore(
                          DateTime.now().add(const Duration(hours: 4)),
                        ),
                      ),
                    if (offer.actionTakenAt != null && offer.status == 'accepted')
                      _buildDateInfo(
                        icon: Icons.check_circle_outline,
                        label: 'Acceptée',
                        date: offer.actionTakenAt!,
                      ),
                    if (offer.actionTakenAt != null && offer.status == 'rejected')
                      _buildDateInfo(
                        icon: Icons.cancel_outlined,
                        label: 'Rejetée',
                        date: offer.actionTakenAt!,
                      ),
                  ],
                ),

                // Action buttons (only for pending offers)
                if (offer.status == 'pending') ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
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
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: isActivating ? null : () => _showActivateDialog(context),
                        icon: isActivating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send, size: 18),
                        label: Text(isActivating ? 'Activation...' : 'Activer manuellement'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                        ),
                      ),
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
    bool isWarning = false,
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isWarning
              ? Colors.orange[700]
              : isHighlight
                  ? Colors.blue[700]
                  : Colors.grey[600],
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
                color: isWarning
                    ? Colors.orange[900]
                    : isHighlight
                        ? Colors.blue[900]
                        : Colors.black87,
                fontWeight: isWarning || isHighlight
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
