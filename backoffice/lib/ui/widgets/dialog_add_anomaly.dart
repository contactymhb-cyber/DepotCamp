import 'dart:typed_data';
import 'dart:html' as html;

import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/attachment_item.dart';
import 'package:depotcamp_backoffice/repository/client.dart';
import 'package:depotcamp_backoffice/services/file_picker_service.dart';
import 'package:depotcamp_backoffice/services/storage_service.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class DialogAddAnomaly extends StatefulWidget {
  final Client client;

  const DialogAddAnomaly({super.key, required this.client});

  @override
  State<DialogAddAnomaly> createState() => _DialogAddAnomalyState();
}

class _DialogAddAnomalyState extends State<DialogAddAnomaly> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _storageService = StorageService();
  
  Uint8List? _imageBytes;
  String? _imageName;
  String _selectedSeverity = 'mineur'; // Default to minor
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _setupDragAndDrop();
  }

  void _setupDragAndDrop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      html.document.body?.onDragOver.listen((event) {
        event.preventDefault();
        event.stopPropagation();
        if (!_isUploading && mounted) {
          setState(() => _isDragging = true);
        }
      });

      html.document.body?.onDragLeave.listen((event) {
        event.preventDefault();
        if (mounted) {
          setState(() => _isDragging = false);
        }
      });

      html.document.body?.onDrop.listen((event) {
        event.preventDefault();
        event.stopPropagation();
        
        if (!_isUploading) {
          final files = event.dataTransfer.files;
          if (files != null && files.isNotEmpty) {
            _handleDroppedFiles(files);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final filePickerService = FilePickerService();
      final result = await filePickerService.pickFiles(allowMultiple: false);
      if (result != null && result.isNotEmpty) {
        final file = result.first;
        // Only accept images
        if (file.type != AttachmentType.image) {
          setState(() {
            _errorMessage = 'Veuillez sélectionner une image (JPG, PNG, GIF)';
          });
          return;
        }
        setState(() {
          _imageBytes = file.bytes;
          _imageName = file.fileName;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors de la sélection de l\'image: $e';
      });
    }
  }

  void _handleDroppedFiles(List<html.File> files) {
    if (files.isEmpty) return;

    final file = files.first;
    final fileName = file.name.toLowerCase();
    
    // Check if it's an image
    if (!fileName.endsWith('.jpg') && 
        !fileName.endsWith('.jpeg') && 
        !fileName.endsWith('.png') && 
        !fileName.endsWith('.gif')) {
      setState(() {
        _errorMessage = 'Veuillez sélectionner une image (JPG, PNG, GIF)';
        _isDragging = false;
      });
      return;
    }

    final reader = html.FileReader();
    reader.onLoadEnd.listen((e) {
      if (mounted) {
        setState(() {
          _imageBytes = reader.result as Uint8List;
          _imageName = file.name;
          _errorMessage = null;
          _isDragging = false;
        });
      }
    });
    reader.readAsArrayBuffer(file);
  }

  Future<void> _uploadAndAddAnomaly() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if image is selected
    if (_imageBytes == null || _imageName == null) {
      setState(() {
        _errorMessage = 'Veuillez sélectionner une image';
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _errorMessage = null;
    });

    try {
      // Generate unique ID for the anomaly
      final anomalyId = const Uuid().v4();
      
      // Upload image to Firebase Storage
      final remotePath = 'anomalies/${widget.client.id}/$anomalyId.jpg';
      
      final imageUrl = await _storageService.uploadBytes(
        bytes: _imageBytes!,
        remotePath: remotePath,
        fileName: _imageName!,
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _uploadProgress = progress;
            });
          }
        },
      );

      // Add anomaly via API
      if (mounted) {
        await context.read<ClientCubit>().addAnomaly(
              environment: context.read<Environment>(),
              title: _titleController.text.trim(),
              imageUrl: imageUrl,
              severityLevel: _selectedSeverity,
            );

        // Close dialog
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _errorMessage = 'Erreur lors de l\'ajout: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Ajouter une anomalie',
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
                // Title field
                const Text(
                  'Titre de l\'anomalie',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isUploading,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    hintText: 'Ex: Pneu avant gauche dégonflé',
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

                // Severity level dropdown
                const Text(
                  'Niveau de sévérité *',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedSeverity,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    filled: true,
                    fillColor: _getSeverityColor(_selectedSeverity).withOpacity(0.1),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'majeur',
                      child: Row(
                        children: [
                          Icon(Icons.warning_rounded, color: Color(0xFFDE6868), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'MAJEUR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDE6868),
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'moyen',
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Color(0xFFEFC552), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'MOYEN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEFC552),
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'mineur',
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Color(0xFF90C072), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'MINEUR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF90C072),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onChanged: _isUploading
                      ? null
                      : (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedSeverity = newValue;
                            });
                          }
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez sélectionner un niveau de sévérité';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Image picker
                const Text(
                  'Photo de l\'anomalie',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                
                if (_imageBytes == null)
                  InkWell(
                    onTap: _isUploading ? null : _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _isDragging ? Colors.blue : Colors.grey[400]!,
                          width: _isDragging ? 3 : 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: _isDragging ? Colors.blue.withOpacity(0.05) : Colors.grey[100],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isDragging ? Icons.file_download : Icons.add_photo_alternate,
                            size: 64,
                            color: _isDragging ? Colors.blue : Colors.grey[600],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _isDragging
                                ? 'Déposez l\'image ici'
                                : 'Glissez-déposez une image ici',
                            style: TextStyle(
                              fontSize: 14,
                              color: _isDragging ? Colors.blue : Colors.grey[600],
                              fontWeight: _isDragging ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ou cliquez pour sélectionner',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Formats: JPG, PNG, GIF (Max 5MB)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _imageBytes!,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (!_isUploading)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            onPressed: () {
                              setState(() {
                                _imageBytes = null;
                                _imageName = null;
                              });
                            },
                            icon: const Icon(Icons.close, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                            ),
                          ),
                        ),
                    ],
                  ),

                // Upload progress
                if (_isUploading) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: _uploadProgress),
                  const SizedBox(height: 8),
                  Text(
                    'Envoi en cours... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],

                // Error message
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[700], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red[700],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isUploading ? null : _uploadAndAddAnomaly,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: _isUploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text('Ajouter'),
        ),
      ],
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'majeur':
        return const Color(0xFFDE6868);
      case 'moyen':
        return const Color(0xFFEFC552);
      case 'mineur':
        return const Color(0xFF90C072);
      default:
        return Colors.grey;
    }
  }
}

