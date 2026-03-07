import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_create_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_settings_content.dart';
import 'client_details_content.dart';
import 'empty_client_widget.dart';
import 'group_notifications_content.dart';

class MainContentWidget extends StatefulWidget {
  const MainContentWidget({super.key});

  @override
  State<MainContentWidget> createState() => _MainContentWidgetState();
}

class _MainContentWidgetState extends State<MainContentWidget> {
  @override
  void initState() {
    super.initState();
    context.read<ClientCubit>().watchClients();
    context.read<ClientCubit>().watchNotifications();
    context.read<ClientCubit>().watchChats();
    context.read<ClientCubit>().watchAppConfig();
  }

  @override
  void dispose() {
    context.read<ClientCubit>().close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (context, state) {
        // Tab 0: Comptes clients
        if (state.selectedTabIndex == 0) {
          if (state.selectedClient == null) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: EmptyClientsWidget(
                    hasClients: state.clients.isNotEmpty,
                    onAddClient: () => showDialog(
                      context: context,
                      builder: (context) => DialogCreateClient(),
                    ),
                  ),
                ),
              ],
            );
          }
          return ClientDetailsContent(client: state.selectedClient!);
        }
        // Tab 1: Notifications groupées
        else if (state.selectedTabIndex == 1) {
          return const GroupNotificationsContent();
        }
        // Tab 2: Paramètres
        else if (state.selectedTabIndex == 2) {
          return const AppSettingsContent();
        }
        // Default
        else {
          return const Center(
            child: Text('Onglet non trouvé'),
          );
        }
      },
    );
  }
}
