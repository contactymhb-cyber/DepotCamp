import 'dart:typed_data';

import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Backoffice settings panel.
/// Currently allows admins to upload the drawer background image.
class AppSettingsContent extends StatelessWidget {
  const AppSettingsContent({super.key});

  Future<void> _uploadImageBytes(
      BuildContext context, Uint8List bytes, String filename) async {
    // Determine MIME type from extension
    final String extension = filename.split('.').last.toLowerCase();
    final String mimeType = extension == 'png'
        ? 'image/png'
        : extension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    if (!context.mounted) return;
    final Environment environment = context.read<Environment>();

    await context.read<ClientCubit>().uploadDrawerImage(
          bytes: bytes,
          mimeType: mimeType,
          environment: environment,
        );
  }

  Future<void> _pickAndUploadImage(BuildContext context) async {
    // Pick an image file
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final PlatformFile file = result.files.first;
    final Uint8List? bytes = file.bytes;

    if (bytes == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de lire le fichier'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (context.mounted) {
      await _uploadImageBytes(context, bytes, file.name);
    }
  }

  Future<void> _handleDrop(BuildContext context, DropDoneDetails details) async {
    if (details.files.isEmpty) return;
    final file = details.files.first;
    final bytes = await file.readAsBytes();
    if (context.mounted) {
      await _uploadImageBytes(context, bytes, file.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (BuildContext context, ClientState state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Paramètres de l\'application',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Gérez les ressources visuelles affichées dans l\'application mobile.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              _DrawerImageSection(
                imageUrl: state.drawerImageUrl,
                isUploading: state.uploadingDrawerImage,
                onUpload: () => _pickAndUploadImage(context),
                onDrop: (details) => _handleDrop(context, details),
                onDelete: () => _deleteImage(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteImage(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'image ?'),
        content: const Text(
            'Êtes-vous sûr de vouloir supprimer l\'image du menu latéral ? L\'application mobile affichera alors l\'image par défaut.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final Environment environment = context.read<Environment>();
    await context.read<ClientCubit>().deleteDrawerImage(environment: environment);
  }
}

class _DrawerImageSection extends StatefulWidget {
  const _DrawerImageSection({
    required this.imageUrl,
    required this.isUploading,
    required this.onUpload,
    required this.onDrop,
    required this.onDelete,
  });

  final String? imageUrl;
  final bool isUploading;
  final VoidCallback onUpload;
  final void Function(DropDoneDetails) onDrop;
  final VoidCallback onDelete;

  @override
  State<_DrawerImageSection> createState() => _DrawerImageSectionState();
}

class _DrawerImageSectionState extends State<_DrawerImageSection> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return DropTarget(
      onDragEntered: (details) => setState(() => _isDragging = true),
      onDragExited: (details) => setState(() => _isDragging = false),
      onDragDone: (details) {
        setState(() => _isDragging = false);
        if (!widget.isUploading) {
          widget.onDrop(details);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _isDragging ? Colors.blue.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: _isDragging
              ? Border.all(color: Colors.blueAccent, width: 2)
              : Border.all(color: Colors.transparent, width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.image_outlined, size: 22, color: Colors.blueAccent),
                const SizedBox(width: 10),
                const Text(
                  'Image de fond du menu latéral',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Cette image s\'affiche en haut du menu de navigation dans l\'application mobile. '
              'Glissez-déposez une image ici ou cliquez sur le bouton. Formats acceptés : JPG, PNG, WEBP. Taille max : 50 MB.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            // Image preview
            Stack(
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFDDDDDD)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                        ? Image.network(
                            widget.imageUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (
                              BuildContext context,
                              Widget child,
                              ImageChunkEvent? loadingProgress,
                            ) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (
                              BuildContext context,
                              Object error,
                              StackTrace? stackTrace,
                            ) =>
                                const _ImagePlaceholder(
                              message: 'Erreur de chargement de l\'image',
                            ),
                          )
                        : const _ImagePlaceholder(
                            message: 'Aucune image configurée',
                          ),
                  ),
                ),
                if (_isDragging)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_upload_outlined, size: 48, color: Colors.white),
                            SizedBox(height: 12),
                            Text(
                              'Relâchez pour télécharger',
                              style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.isUploading ? null : widget.onUpload,
                    icon: widget.isUploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.upload_rounded),
                    label: Text(
                      widget.isUploading
                          ? 'Téléchargement...'
                          : widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                              ? 'Changer l\'image'
                              : 'Télécharger une image',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: widget.isUploading ? null : widget.onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Supprimer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red.shade700,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.red.shade200),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.image_not_supported_outlined, size: 48, color: Colors.black26),
        const SizedBox(height: 12),
        Text(
          message,
          style: const TextStyle(fontSize: 13, color: Colors.black38),
        ),
      ],
    );
  }
}
