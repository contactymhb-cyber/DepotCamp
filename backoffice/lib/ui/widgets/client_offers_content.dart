import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/widgets/dialog_create_offer.dart';
import 'package:depotcamp_backoffice/ui/widgets/offer_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClientOffersContent extends StatefulWidget {
  final Client client;

  const ClientOffersContent({super.key, required this.client});

  @override
  State<ClientOffersContent> createState() => _ClientOffersContentState();
}

class _ClientOffersContentState extends State<ClientOffersContent> {
  @override
  void initState() {
    super.initState();
    // Fetch offers when tab is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientCubit>().fetchOffers(context.read<Environment>());
    });
  }

  void _refreshOffers() {
    context.read<ClientCubit>().fetchOffers(context.read<Environment>());
  }

  void _showCreateOfferDialog() {
    showDialog(
      context: context,
      builder: (context) => DialogCreateOffer(client: widget.client),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        // Show success message
        if (state.offerOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opération réussie'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          context.read<ClientCubit>().clearOfferOperationFlags();
        }

        // Show error message
        if (state.offerError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.offerError!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
          context.read<ClientCubit>().clearOfferOperationFlags();
        }
      },
      builder: (context, state) {
        final activePendingCount = state.offers
            .where((offer) =>
                offer.status == 'pending' || offer.status == 'active')
            .length;
        final canCreateMore = activePendingCount < 6;
        
        // Count by status
        final totalCount = state.offers.length;
        final pendingCount = state.offers.where((o) => o.status == 'pending').length;
        final activeCount = state.offers.where((o) => o.status == 'active').length;
        final acceptedCount = state.offers.where((o) => o.status == 'accepted').length;
        final rejectedCount = state.offers.where((o) => o.status == 'rejected').length;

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
                          'Offres de rachat',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Active/Pending count
                        Text(
                          '$activePendingCount/6 offres actives ou en attente',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Total count
                        Text(
                          'Total: $totalCount offre${totalCount > 1 ? 's' : ''}',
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
                              'Active',
                              activeCount,
                              Colors.blue,
                            ),
                            _buildStatusCount(
                              'Acceptée',
                              acceptedCount,
                              Colors.green,
                            ),
                            _buildStatusCount(
                              'Rejetée',
                              rejectedCount,
                              Colors.red,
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
                        onPressed: state.loadingOffers ? null : _refreshOffers,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Actualiser',
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      // Create offer button
                      ElevatedButton.icon(
                        onPressed: canCreateMore && !state.creatingOffer
                            ? _showCreateOfferDialog
                            : null,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Créer une offre'),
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
                          'Le client a atteint la limite maximale de 6 offres actives/en attente',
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

              // Offers list
              Expanded(
                child: state.loadingOffers
                    ? const Center(child: CircularProgressIndicator())
                    : state.offers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.local_offer_outlined,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune offre pour ce client',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Créez une offre pour commencer',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.offers.length,
                            itemBuilder: (context, index) {
                              final offer = state.offers[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: OfferListItem(offer: offer),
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
