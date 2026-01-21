import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/scheduled_notification.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DialogEditScheduledNotification extends StatefulWidget {
  final ScheduledNotification notification;

  const DialogEditScheduledNotification({
    super.key,
    required this.notification,
  });

  @override
  State<DialogEditScheduledNotification> createState() =>
      _DialogEditScheduledNotificationState();
}

class _DialogEditScheduledNotificationState
    extends State<DialogEditScheduledNotification> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late String _selectedType;
  late DateTime _selectedDateTime;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.notification.title);
    _bodyController = TextEditingController(text: widget.notification.body);
    _selectedType = widget.notification.type;
    // Convert UTC from server back to local time for editing
    // Server stores 12:30 UTC, we display 13:30 local (for UTC+1)
    _selectedDateTime = widget.notification.scheduleTime.toLocal();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  bool get canEdit {
    // Compare in local time
    return widget.notification.status == 'pending' &&
        widget.notification.scheduleTime.toLocal().isAfter(DateTime.now());
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isAfter(DateTime.now())
          ? _selectedDateTime
          : DateTime.now().add(const Duration(hours: 1)),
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

  Future<void> _updateNotification() async {
    if (!canEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cette notification ne peut plus être modifiée'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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
      _isUpdating = true;
    });

    // Convert local time to UTC for server
    final scheduleTimeUtc = _selectedDateTime.toUtc();

    await context.read<ClientCubit>().updateScheduledNotification(
          environment: context.read<Environment>(),
          notificationId: widget.notification.notificationId,
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          type: _selectedType,
          scheduleTime: scheduleTimeUtc,
        );

    if (mounted) {
      setState(() {
        _isUpdating = false;
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!canEdit) {
      return AlertDialog(
        title: const Text(
          'Modification impossible',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange[300]!),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange[700], size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cette notification ne peut plus être modifiée',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.notification.status != 'pending'
                          ? 'Statut: ${widget.notification.status}'
                          : 'La date de planification est passée',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      );
    }

    return PopScope(
      canPop: !_isUpdating,
      child: AlertDialog(
        title: const Text(
          'Modifier la notification',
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
                    enabled: !_isUpdating,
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
                    enabled: !_isUpdating,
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
                    onChanged: _isUpdating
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
                    onTap: _isUpdating ? null : _pickDateTime,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(8),
                        color: _isUpdating ? Colors.grey[100] : Colors.white,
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
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isUpdating ? null : () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: _isUpdating ? null : _updateNotification,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: _isUpdating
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
                      Text('Mise à jour...'),
                    ],
                  )
                : const Text('Mettre à jour'),
          ),
        ],
      ),
    );
  }
}
