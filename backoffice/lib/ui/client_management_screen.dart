import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/footer_widget.dart';
import 'widgets/header_widget.dart';
import 'widgets/main_content_widget.dart';
import 'widgets/sidebar_widget.dart';

class ClientManagementScreen extends StatelessWidget {
  const ClientManagementScreen({super.key});

  void _showSnackBarSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 20,
          right: 20,
          left: MediaQuery.of(context).size.width > 600
              ? MediaQuery.of(context).size.width - 400
              : 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _showSnackBarFailure(BuildContext context, String failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 20,
          right: 20,
          left: MediaQuery.of(context).size.width > 600
              ? MediaQuery.of(context).size.width - 400
              : 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: BlocListener<ClientCubit, ClientState>(
        listener: (context, state) {
          if(state.alertFailure != null){
            _showSnackBarFailure(context, state.alertFailure!);
            context.read<ClientCubit>().clearAlerts();
          }
          if(state.alertSuccess != null){
            _showSnackBarSuccess(context, state.alertSuccess!);
            context.read<ClientCubit>().clearAlerts();
          }
        },
        child: Column(
          children: const [
            HeaderWidget(),
            Expanded(
              child: Row(
                children: [
                  SidebarWidget(),
                  Expanded(child: MainContentWidget()),
                ],
              ),
            ),
            FooterWidget(),
          ],
        ),
      ),
    );
  }
}
