import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/anomaly.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_add_anomaly.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_edit_anomaly.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ClientAnomaliesContent extends StatefulWidget {
  final Client client;

  const ClientAnomaliesContent({super.key, required this.client});

  @override
  State<ClientAnomaliesContent> createState() => _ClientAnomaliesContentState();
}

class _ClientAnomaliesContentState extends State<ClientAnomaliesContent> {
  @override
  void initState() {
    super.initState();
    // Fetch anomalies when tab is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientCubit>().fetchAnomalies(context.read<Environment>());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        // Show success message
        if (state.anomalyOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opération réussie'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          context.read<ClientCubit>().clearAnomalyOperationFlags();
        }

        // Show error message
        if (state.anomalyError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.anomalyError!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
          context.read<ClientCubit>().clearAnomalyOperationFlags();
        }
      },
      builder: (context, state) {
        final anomalyCount = state.anomalies.length;
        final canAddMore = anomalyCount < 20;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title, count, and action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Anomalies du véhicule',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$anomalyCount / 20 anomalies',
                        style: TextStyle(
                          fontSize: 14,
                          color: anomalyCount >= 20 ? Colors.red : Colors.grey[600],
                          fontWeight: anomalyCount >= 20 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Refresh button
                      IconButton(
                        onPressed: state.loadingAnomalies
                            ? null
                            : () {
                                context.read<ClientCubit>().fetchAnomalies(
                                      context.read<Environment>(),
                                    );
                              },
                        icon: Icon(
                          Icons.refresh,
                          color: state.loadingAnomalies ? Colors.grey : Colors.blue,
                        ),
                        tooltip: 'Actualiser',
                      ),
                      const SizedBox(width: 8),
                      // Add button
                      ElevatedButton.icon(
                        onPressed: !canAddMore || state.addingAnomaly
                            ? null
                            : () {
                                showDialog(
                                  context: context,
                                  builder: (context) => DialogAddAnomaly(
                                    client: widget.client,
                                  ),
                                );
                              },
                        icon: state.addingAnomaly
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add),
                        label: Text(state.addingAnomaly ? 'Ajout...' : 'Ajouter une anomalie'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canAddMore ? Colors.green : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              if (!canAddMore) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red[700]),
                      const SizedBox(width: 12),
                      Text(
                        '⚠️ Limite maximale atteinte (20 anomalies)',
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Anomalies list
              Expanded(
                child: state.loadingAnomalies
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text(
                              'Chargement des anomalies...',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : state.anomalies.isEmpty
                        ? _buildEmptyState()
                        : _buildAnomalyList(state.anomalies),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune anomalie détectée',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cliquez sur "Ajouter une anomalie" pour en créer une',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnomalyList(List<Anomaly> anomalies) {
    return ListView.builder(
      itemCount: anomalies.length,
      itemBuilder: (context, index) {
        final anomaly = anomalies[index];
        return _buildAnomalyCard(anomaly);
      },
    );
  }

  Widget _buildAnomalyCard(Anomaly anomaly) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                anomaly.imageUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 120,
                    height: 120,
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 120,
                    height: 120,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            // Anomaly details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          anomaly.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      // Read status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: anomaly.readByClient ? Colors.green[100] : Colors.orange[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              anomaly.readByClient ? Icons.check_circle : Icons.mail,
                              size: 14,
                              color: anomaly.readByClient ? Colors.green[700] : Colors.orange[700],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              anomaly.readByClient ? 'Lu' : 'Non lu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: anomaly.readByClient ? Colors.green[700] : Colors.orange[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Créé le ${_formatDate(anomaly.createdAt)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (anomaly.updatedAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Modifié le ${_formatDate(anomaly.updatedAt!)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Par: ${anomaly.createdBy}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Action buttons
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => DialogEditAnomaly(
                        anomaly: anomaly,
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  tooltip: 'Modifier',
                ),
                IconButton(
                  onPressed: () => _showDeleteConfirmation(anomaly),
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Supprimer',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Anomaly anomaly) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer l\'anomalie "${anomaly.title}" ?\n\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<ClientCubit>().deleteAnomaly(
                    environment: context.read<Environment>(),
                    anomalyId: anomaly.id,
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm').format(date);
  }
}

