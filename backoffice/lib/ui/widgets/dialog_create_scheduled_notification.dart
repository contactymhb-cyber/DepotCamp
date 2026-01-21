import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DialogCreateScheduledNotification extends StatefulWidget {
  final Client client;

  const DialogCreateScheduledNotification({super.key, required this.client});

  @override
  State<DialogCreateScheduledNotification> createState() =>
      _DialogCreateScheduledNotificationState();
}

class _DialogCreateScheduledNotificationState
    extends State<DialogCreateScheduledNotification> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  String _selectedType = 'lavage';
  DateTime _selectedDateTime = DateTime.now().add(const Duration(hours: 1));
  bool _isCreating = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date == null) return;

    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _createNotification() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate schedule time is in the future
    if (_selectedDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La date de planification doit être dans le futur'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    // Convert local time to UTC for server
    // If user selects 13:30 local time, this converts to 12:30 UTC (for UTC+1)
    // Server will trigger at 12:30 UTC which is 13:30 local time
    final scheduleTimeUtc = _selectedDateTime.toUtc();

    await context.read<ClientCubit>().createScheduledNotification(
          environment: context.read<Environment>(),
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          type: _selectedType,
          scheduleTime: scheduleTimeUtc,
        );

    if (mounted) {
      setState(() {
        _isCreating = false;
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isCreating,
      child: AlertDialog(
        title: const Text(
          'Créer une notification planifiée',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 550,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title field
                  const Text(
                    'Titre de la notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    enabled: !_isCreating,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      hintText: 'Ex: À la douche !',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un titre';
                      }
                      if (value.trim().length < 3) {
                        return 'Le titre doit contenir au moins 3 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Body field
                  const Text(
                    'Corps de la notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bodyController,
                    enabled: !_isCreating,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText:
                          'Ex: Votre véhicule nécessite un bon lavage !',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer le corps de la notification';
                      }
                      if (value.trim().length < 3) {
                        return 'Le corps doit contenir au moins 3 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Type dropdown
                  const Text(
                    'Type de notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'lavage',
                        child: Row(
                          children: [
                            Icon(Icons.local_car_wash, size: 20),
                            SizedBox(width: 12),
                            Text('Lavage'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'photoshoot',
                        child: Row(
                          children: [
                            Icon(Icons.photo_camera, size: 20),
                            SizedBox(width: 12),
                            Text('Shooting'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'vehicleOnline',
                        child: Row(
                          children: [
                            Icon(Icons.cloud_upload, size: 20),
                            SizedBox(width: 12),
                            Text('Véhicule en ligne'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'newVisite',
                        child: Row(
                          children: [
                            Icon(Icons.event, size: 20),
                            SizedBox(width: 12),
                            Text('Nouvelle visite'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: _isCreating
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _selectedType = value;
                              });
                            }
                          },
                  ),
                  const SizedBox(height: 16),

                  // Schedule DateTime picker
                  const Text(
                    'Date et heure de planification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _isCreating ? null : _pickDateTime,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(8),
                        color: _isCreating ? Colors.grey[100] : Colors.white,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey[700],
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat('dd/MM/yyyy à HH:mm')
                                  .format(_selectedDateTime),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.grey[700],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Info message
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.blue[700], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'La notification sera envoyée automatiquement à l\'heure planifiée. Un écran personnalisé s\'affichera sur l\'application mobile selon le type choisi.',
                            style: TextStyle(
                              color: Colors.blue[900],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isCreating ? null : () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: _isCreating ? null : _createNotification,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: _isCreating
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
                      SizedBox(width: 8),
                      Text('Création...'),
                    ],
                  )
                : const Text('Créer'),
          ),
        ],
      ),
    );
  }
}
