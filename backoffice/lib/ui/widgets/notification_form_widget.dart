import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/notification.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:depotcamp_backoffice/ui/widgets/target_toggle_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationFormWidget extends StatefulWidget {
  const NotificationFormWidget({super.key});

  @override
  State<NotificationFormWidget> createState() => _NotificationFormWidgetState();
}

class _NotificationFormWidgetState extends State<NotificationFormWidget> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        if (state.groupNotificationSentSuccessfully) {
          _titleController.clear();
          _messageController.clear();
          context.read<ClientCubit>().clearSuccessStatuses();
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nouvelle notification groupée',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Message inputs
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        // Title input
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE0E0E0)),
                          ),
                          child: TextFormField(
                            controller: _titleController,
                            maxLines: 1,
                            maxLength: 35,
                            validator:
                                InputValidators.validateNotificationTitle,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            decoration: const InputDecoration(
                              hintText: 'Titre de la notification...',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Message input
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE0E0E0)),
                          ),
                          child: TextFormField(
                            controller: _messageController,
                            maxLines: 3,
                            minLines: 3,
                            maxLength: 150,
                            validator:
                                InputValidators.validateNotificationMessage,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            decoration: const InputDecoration(
                              hintText: 'Message...',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Target toggle
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clients ciblés',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TargetToggleChip(
                        label: 'Tous',
                        color: const Color(0xFF9C27B0),
                        isSelected:
                            state.groupNotificationTarget ==
                            NotificationTarget.all,
                        onTap: () => context
                            .read<ClientCubit>()
                            .setGroupNotificationTarget(NotificationTarget.all),
                      ),
                      const SizedBox(height: 8),
                      TargetToggleChip(
                        label: 'En vente',
                        color: const Color(0xFF4CAF50),
                        isSelected:
                            state.groupNotificationTarget ==
                            NotificationTarget.enVente,
                        onTap: () => context
                            .read<ClientCubit>()
                            .setGroupNotificationTarget(
                              NotificationTarget.enVente,
                            ),
                      ),
                      const SizedBox(height: 8),
                      TargetToggleChip(
                        label: 'Vendu',
                        color: const Color(0xFFFF5252),
                        isSelected:
                            state.groupNotificationTarget ==
                            NotificationTarget.vendu,
                        onTap: () => context
                            .read<ClientCubit>()
                            .setGroupNotificationTarget(
                              NotificationTarget.vendu,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  // Publish button (same as before)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 22),
                      SizedBox(
                        width: 120,
                        height: 100,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState?.validate() ?? false) {
                              await context
                                  .read<ClientCubit>()
                                  .sendGroupNotification(
                                    environment: context.read<Environment>(),
                                    title: _titleController.text,
                                    message: _messageController.text,
                                  );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2196F3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: Builder(
                            builder: (context) {
                              if (state.sendingGroupNotification) {
                                return CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 4,
                                  ),
                                  constraints: BoxConstraints.tightFor(
                                    width: 18,
                                    height: 18,
                                  ),
                                );
                              }
                              return const Text(
                                'Publier',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
