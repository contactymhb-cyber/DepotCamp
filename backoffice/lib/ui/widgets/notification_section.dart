import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationSection extends StatefulWidget {
  const NotificationSection({super.key});

  @override
  State<NotificationSection> createState() => _NotificationSectionState();
}

class _NotificationSectionState extends State<NotificationSection> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        if (state.clientNotificationSentSuccessfully) {
          _messageController.clear();
          context.read<ClientCubit>().clearSuccessStatuses();
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.send_outlined, size: 20, color: Colors.black54),
                SizedBox(width: 8),
                Text(
                  'Envoyer une notification',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title field removed - using hardcoded title "DÉPÔT CAMP 🚐"
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: TextFormField(
                    controller: _messageController,
                    validator: InputValidators.validateNotificationMessage,
                    autovalidateMode: AutovalidateMode.disabled,
                    maxLines: 3,
                    minLines: 3,
                    maxLength: 150,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      labelText: "Message de notification",
                      errorStyle: TextStyle(height: 0),
                    ),
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                    vertical: 12,
                            ),
                ),
                onPressed: state.sendingClientNotification
                    ? null
                    : () async {
                        if (_messageController.text.trim().isEmpty) {
                          // Show error if message is empty
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Le message de la notification est requis.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        
                        await context.read<ClientCubit>().sendClientNotification(
                          environment: context.read<Environment>(),
                          title: 'DÉPÔT CAMP 🚐',
                          message: _messageController.text,
                        );
                      },
                child: state.sendingClientNotification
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
                          SizedBox(width: 12),
                          Text('Envoi en cours...'),
                        ],
                      )
                    : const Text('Envoyer'),
              ),
            ),
          ],
        );
      },
    );
  }
}
