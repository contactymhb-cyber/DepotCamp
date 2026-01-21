import 'package:flutter/material.dart';

class EmptyClientsWidget extends StatelessWidget {
  final VoidCallback? onAddClient;
  final bool hasClients; // New: To differentiate between empty list and no selection

  const EmptyClientsWidget({
    super.key,
    this.onAddClient,
    required this.hasClients,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              hasClients ? Icons.touch_app_outlined : Icons.people_outline_rounded,
              size: 120,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            Text(
              hasClients 
                ? 'Veuillez sélectionner un client' 
                : 'Aucun client trouvé',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasClients
                ? 'Sélectionnez un client dans la liste à gauche pour afficher ses informations'
                : 'Vous n\'avez pas encore de clients enregistrés',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            if (!hasClients) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onAddClient,
                icon: const Icon(Icons.person_add_rounded),
                label: const Text(
                  'Ajouter un nouveau client',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}