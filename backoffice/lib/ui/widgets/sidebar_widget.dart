import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'client_list_item.dart';
import 'search_bar_widget.dart';

class SidebarWidget extends StatelessWidget {
  const SidebarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Comptes clients',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          const SearchBarWidget(),
          const SizedBox(height: 12),
          Expanded(
            child: BlocBuilder<ClientCubit, ClientState>(
              builder: (context, state) {
                // Filter clients based on search query
                final filteredClients = state.searchQuery == null || 
                    state.searchQuery!.isEmpty
                    ? state.clients
                    : state.clients.where((client) {
                        final query = state.searchQuery!.toLowerCase();
                        final firstName = client.firstName.toLowerCase();
                        final lastName = client.lastName.toLowerCase();
                        final email = client.email.toLowerCase();
                        final phone = client.phone.toLowerCase();
                        final vehiclePlate = client.vehiclePlate.toLowerCase();
                        
                        return firstName.contains(query) ||
                            lastName.contains(query) ||
                            email.contains(query) ||
                            phone.contains(query) ||
                            vehiclePlate.contains(query);
                      }).toList();

                if (filteredClients.isEmpty) {
                  return const Center(child: Text('Aucun client trouvé'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filteredClients.length,
                  itemBuilder: (context, index) {
                    final client = filteredClients[index];
                    return ClientListItem(
                      client: client,
                      clientChat: context
                          .read<ClientCubit>()
                          .getClientConversation(client),
                      selected: client.id == state.selectedClient?.id,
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
