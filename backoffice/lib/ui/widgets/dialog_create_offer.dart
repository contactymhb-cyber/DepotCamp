import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DialogCreateOffer extends StatefulWidget {
  final Client client;

  const DialogCreateOffer({super.key, required this.client});

  @override
  State<DialogCreateOffer> createState() => _DialogCreateOfferState();
}

class _DialogCreateOfferState extends State<DialogCreateOffer> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isCreating = false;
  bool _scheduleActivation = false;
  DateTime? _selectedDateTime;

  @override
  void dispose() {
    _priceController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date == null) return;

    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _selectedDateTime != null
          ? TimeOfDay.fromDateTime(_selectedDateTime!)
          : TimeOfDay.now(),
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

  Future<void> _createOffer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix doit être un nombre positif'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate schedule time if scheduling is enabled
    if (_scheduleActivation) {
      if (_selectedDateTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner une date et heure de planification'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      final now = DateTime.now();
      final oneMinuteFromNow = now.add(const Duration(minutes: 1));
      
      if (_selectedDateTime!.isBefore(oneMinuteFromNow)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La date de planification doit être au moins 1 minute dans le futur'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() {
      _isCreating = true;
    });

    // Convert to UTC if scheduling
    final scheduleTimeUtc = _scheduleActivation && _selectedDateTime != null
        ? _selectedDateTime!.toUtc()
        : null;

    await context.read<ClientCubit>().createOffer(
          environment: context.read<Environment>(),
          price: price,
          notificationTitle: _titleController.text.trim(),
          notificationBody: _bodyController.text.trim(),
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
          'Créer une offre',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  // Price field
                  const Text(
                    'Prix de l\'offre (€)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    enabled: !_isCreating,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Ex: 35000',
                      prefixText: '€ ',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.all(12),
                    ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer un prix';
                    }
                    final price = double.tryParse(value.trim());
                    if (price == null || price <= 0) {
                      return 'Le prix doit être un nombre positif';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                  // Notification title field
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
                      hintText: 'Ex: Nouvelle offre !',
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

                  // Notification body field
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
                      hintText: 'Ex: 35 000€',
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
                const SizedBox(height: 8),

                // Schedule activation toggle
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _scheduleActivation,
                  onChanged: _isCreating
                      ? null
                      : (value) {
                          setState(() {
                            _scheduleActivation = value ?? false;
                            if (!_scheduleActivation) {
                              _selectedDateTime = null;
                            }
                          });
                        },
                  title: const Text(
                    'Planifier l\'activation',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'L\'offre sera activée automatiquement à la date choisie',
                    style: TextStyle(fontSize: 12),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),

                // Schedule DateTime picker (shown when scheduling enabled)
                if (_scheduleActivation) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Date et heure d\'activation',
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
                              _selectedDateTime != null
                                  ? DateFormat('dd/MM/yyyy à HH:mm')
                                      .format(_selectedDateTime!)
                                  : 'Sélectionner date et heure',
                              style: TextStyle(
                                fontSize: 14,
                                color: _selectedDateTime != null
                                    ? Colors.black87
                                    : Colors.grey[600],
                              ),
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
                  const SizedBox(height: 16),
                ],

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
                          _scheduleActivation
                              ? 'L\'offre sera activée automatiquement à la date choisie. Vous pourrez toujours l\'activer manuellement avant.'
                              : 'L\'offre sera créée avec le statut "En attente". Vous devrez l\'activer manuellement pour envoyer la notification au client.',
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
            onPressed: _isCreating ? null : _createOffer,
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
