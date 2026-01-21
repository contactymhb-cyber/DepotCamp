import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../state/client/client_cubit.dart';
import '../dialogs/dialog_confirm_mode_update.dart';

class ClientModeSettings extends StatefulWidget {
  final Client client;

  const ClientModeSettings({required this.client, super.key});

  @override
  State<ClientModeSettings> createState() => _ClientModeSettingsState();
}

class _ClientModeSettingsState extends State<ClientModeSettings> {
  late bool _isModeHivernage;
  late bool _isModeChargeComplete;
  late bool _isModeTestEtancheite;
  late bool _lockNonScheduledVisitors;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _updateLocalStates();
  }

  @override
  void didUpdateWidget(ClientModeSettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.client.id != oldWidget.client.id) {
      _updateLocalStates();
    }
  }

  void _updateLocalStates() {
    _isModeHivernage = widget.client.isModeHivernage;
    _isModeChargeComplete = widget.client.isModeChargeComplete;
    _isModeTestEtancheite = widget.client.isModeTestEtancheite;
    _lockNonScheduledVisitors = widget.client.lockNonScheduledVisitors;
  }

  Future<void> _handleModeChange(
    String modeName,
    bool currentValue,
    bool newValue,
    String modeField,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DialogConfirmModeUpdate(
        modeName: modeName,
        currentValue: currentValue,
        newValue: newValue,
        clientInfo:
            '${widget.client.firstName} ${widget.client.lastName} - ${widget.client.vehicleBrand} ${widget.client.vehicleModel}',
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _isUpdating = true;
        switch (modeField) {
          case 'hivernage':
            _isModeHivernage = newValue;
            break;
          case 'charge':
            _isModeChargeComplete = newValue;
            break;
          case 'etancheite':
            _isModeTestEtancheite = newValue;
            break;
          case 'lockVisitors':
            _lockNonScheduledVisitors = newValue;
            break;
        }
      });

      try {
        await context.read<ClientCubit>().updateClient(
          environment: context.read(),
          isModeHivernage: modeField == 'hivernage' ? newValue : null,
          isModeChargeComplete: modeField == 'charge' ? newValue : null,
          isModeTestEtancheite: modeField == 'etancheite' ? newValue : null,
          lockNonScheduledVisitors: modeField == 'lockVisitors' ? newValue : null,
        );
      } finally {
        if (mounted) {
          setState(() {
            _isUpdating = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.settings,
                    size: 18,
                    color: Color(0xFF3F67BD),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Mode',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isUpdating) ...[
                    const SizedBox(width: 12),
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF3F67BD),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _buildModeCheckbox(
                    label: 'Mode hivernage',
                    value: _isModeHivernage,
                    icon: Icons.ac_unit,
                    onChanged: (value) => _handleModeChange(
                      'Mode hivernage',
                      _isModeHivernage,
                      value!,
                      'hivernage',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildModeCheckbox(
                    label: 'Mode charge complète',
                    value: _isModeChargeComplete,
                    icon: Icons.battery_charging_full,
                    onChanged: (value) => _handleModeChange(
                      'Mode charge complète',
                      _isModeChargeComplete,
                      value!,
                      'charge',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildModeCheckbox(
                    label: 'Mode test étanchéité',
                    value: _isModeTestEtancheite,
                    icon: Icons.water_drop,
                    onChanged: (value) => _handleModeChange(
                      'Mode test étanchéité',
                      _isModeTestEtancheite,
                      value!,
                      'etancheite',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildModeCheckbox(
                    label: 'Vérrouiller visiteurs sans rendez-vous',
                    value: _lockNonScheduledVisitors,
                    imagePath: 'assets/images/padlock.png',
                    onChanged: (value) => _handleModeChange(
                      'Vérrouillage visiteurs',
                      _lockNonScheduledVisitors,
                      value!,
                      'lockVisitors',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildModeCheckbox({
    required String label,
    required bool value,
    IconData? icon,
    String? imagePath,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: _isUpdating ? null : () => onChanged(!value),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged: _isUpdating ? null : onChanged,
                activeColor: const Color(0xFF3F67BD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (imagePath != null)
              Image.asset(
                imagePath,
                width: 18,
                height: 18,
                color: value ? const Color(0xFF3F67BD) : Colors.grey,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 18,
                color: value ? const Color(0xFF3F67BD) : Colors.grey,
              ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: value ? const Color(0xFF2C3E50) : Colors.grey[600],
                fontWeight: value ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            if (value) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: Colors.green.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'Activé',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
