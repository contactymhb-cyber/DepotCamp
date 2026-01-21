import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'notification_history_item.dart';

class NotificationHistoryWidget extends StatelessWidget {
  const NotificationHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F8F8),
      child: Column(
        children: [
          // Header with title and search
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Historique des notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 250,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      onChanged: context
                          .read<ClientCubit>()
                          .updateNotificationSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Rechercher...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Notifications list
          Expanded(
            child: BlocBuilder<ClientCubit, ClientState>(
              builder: (context, state) {
                final filteredNotifications = state.notifications
                    .where(
                      (n) =>
                          state.notificationSearchQuery == null ||
                          state.notificationSearchQuery!.isEmpty ||
                          n.title.toLowerCase().contains(
                            state.notificationSearchQuery!.toLowerCase(),
                          ) ||
                          n.message.toLowerCase().contains(
                            state.notificationSearchQuery!.toLowerCase(),
                          ),
                    )
                    .toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: filteredNotifications.length,
                  itemBuilder: (context, index) {
                    return NotificationHistoryItem(
                      notification: filteredNotifications[index],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
