import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/chat_conversation.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../dialogs/confirmation_dialogs.dart';

class ClientListItem extends StatelessWidget {
  final Client client;
  final ChatConversation? clientChat;
  final bool selected;

  const ClientListItem({
    super.key,
    required this.client,
    required this.clientChat,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF0F0F0) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: Icon(
              selected ? Icons.check_box : Icons.crop_square,
              color: selected ? Colors.green : Colors.grey,
              size: 20,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    client.fullName,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Simplified badge logic: only check unread count
                if (clientChat != null &&
                    clientChat!.metadata.unreadCountForSupport > 0)
                  Container(
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Center(
                    child: Text(
                      clientChat!.metadata.unreadCountForSupport.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () async {
                    final cubit = context.read<ClientCubit>();
                    final environment = context.read<Environment>();
                    final shouldDelete =
                        await ConfirmationDialogs.showDeleteClientDialog(
                          context,
                          client.fullName,
                        );
                    if (shouldDelete) {
                      await cubit.deleteClient(environment, client.email);
                    }
                  },
                ),
              ],
            ),
            onTap: () async {
              final cubit = context.read<ClientCubit>();
              final environment = context.read<Environment>();
              
              // Select the client first
              cubit.selectClient(client);
              
              // Fetch all tab data for the selected client
              cubit.fetchAnomalies(environment);
              cubit.fetchOffers(environment);
              cubit.fetchScheduledNotifications(environment);
              
              // If this client has unread messages, mark as read immediately
              if (clientChat != null && 
                  clientChat!.metadata.unreadCountForSupport > 0) {
                // Small delay to ensure the chat is selected
                await Future.delayed(const Duration(milliseconds: 150));
                await cubit.markChatAsReadBySupport(environment);
              }
            },
          ),
        );
      },
    );
  }
}
