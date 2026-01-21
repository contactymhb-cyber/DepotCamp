import 'package:depotcamp_backoffice/notification_service.dart';
import 'package:depotcamp_backoffice/state/auth/auth_cubit.dart';
import 'package:depotcamp_backoffice/state/auth/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dialog_change_password.dart';

class UserMenuDialog extends StatelessWidget {
  const UserMenuDialog({super.key});

  Future<void> _changePassword(BuildContext context) async => showDialog(
    context: context,
    builder: (context) => const DialogChangePassword(),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final email = state.maybeWhen(
            authenticated: (user) => user.email,
            orElse: () => '',
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Email display
              Text(
                email,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              // Divider
              Container(height: 1, width: 500, color: Colors.grey[300]),
              const SizedBox(height: 12),
              // change password button
              SizedBox(
                width: 500,
                child: TextButton(
                  onPressed: () async => _changePassword(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: Color(0xFF666666),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Modifier le mot de passe',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              /// logout button
              SizedBox(
                width: 500,
                child: TextButton(
                  onPressed: () {
                    context.read<AuthCubit>().signOut(
                      context.read<NotificationService>(),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.logout, size: 18, color: Color(0xFF666666)),
                      SizedBox(width: 8),
                      Text(
                        'Se déconnecter',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
