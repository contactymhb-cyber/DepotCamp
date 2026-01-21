import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:depotcamp_backoffice/ui/widgets/info_row_editable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'info_row.dart';

class ContactInfoSection extends StatelessWidget {
  final Client client;

  const ContactInfoSection({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.person_outline, size: 20, color: Colors.black54),
            SizedBox(width: 8),
            Text(
              'Coordonnées',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InfoRowEditable(
                label: 'Nom',
                value: client.lastName,
                validator: InputValidators.validateLastName,
                onUpdateField: (String newLastName) async {
                  await context.read<ClientCubit>().updateClient(
                    environment: context.read(),
                    lastName: newLastName,
                  );
                  return true;
                },
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: InfoRowEditable(
                label: 'Prénom',
                value: client.firstName,
                validator: InputValidators.validateFirstName,
                onUpdateField: (String newFirstName) async {
                  await context.read<ClientCubit>().updateClient(
                    environment: context.read(),
                    firstName: newFirstName,
                  );
                  return true;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InfoRow(label: 'E-mail', value: client.email),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InfoRowEditable(
                label: 'Téléphone',
                value: client.phone,
                validator: InputValidators.validatePhoneFrance,
                onUpdateField: (String newPhone) async {
                  await context.read<ClientCubit>().updateClient(
                    environment: context.read(),
                    phone: newPhone,
                  );
                  return true;
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),
        InfoRow(label: 'Mot de passe', value: client.password),
        const SizedBox(height: 20),
      ],
    );
  }
}
