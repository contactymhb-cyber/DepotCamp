import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:depotcamp_backoffice/ui/dialogs/dialog_create_client.dart';
import 'package:depotcamp_backoffice/ui/widgets/user_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'tab_button.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 50,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 40),
            Expanded(
              child: BlocBuilder<ClientCubit, ClientState>(
                builder: (context, state) {
                  return Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              TabButton(
                                label: 'Comptes clients',
                                isSelected: state.selectedTabIndex == 0,
                                onTap: () =>
                                    context.read<ClientCubit>().selectTab(0),
                              ),
                              const SizedBox(width: 24),
                              TabButton(
                                label: 'Notifications groupées',
                                isSelected: state.selectedTabIndex == 1,
                                onTap: () =>
                                    context.read<ClientCubit>().selectTab(1),
                              ),
                              const SizedBox(width: 24),
                              TabButton(
                                label: 'Paramètres',
                                isSelected: state.selectedTabIndex == 2,
                                onTap: () =>
                                    context.read<ClientCubit>().selectTab(2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (context) => DialogCreateClient(),
                        ),
                        child: const Text("Ajouter un client"),
                      ),
                      const SizedBox(width: 12),
                      const UserMenuButton(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
