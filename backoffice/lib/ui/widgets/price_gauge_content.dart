import 'package:depotcamp_backoffice/environment.dart';
import 'package:depotcamp_backoffice/repository/price_level.dart';
import 'package:depotcamp_backoffice/state/client/client_cubit.dart';
import 'package:depotcamp_backoffice/state/client/client_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'price_level_editor_widget.dart';

class PriceGaugeContent extends StatelessWidget {
  const PriceGaugeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientCubit, ClientState>(
      listener: (context, state) {
        // Show success message
        if (state.priceGaugeSavedSuccessfully) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Configuration mise à jour avec succès!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          context.read<ClientCubit>().clearPriceGaugeAlerts();
        }

        // Show error message
        if (state.priceGaugeError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.priceGaugeError!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
          context.read<ClientCubit>().clearPriceGaugeAlerts();
        }
      },
      builder: (context, state) {
        if (state.priceGauge == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Chargement de la configuration...',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final gauge = state.priceGauge!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Gestion de la Jauge de Prix',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E88E5),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: state.savingPriceGauge
                        ? null
                        : () {
                            // Validate before saving
                            final error = _validatePriceLevels(gauge.levels);
                            if (error != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(error),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 5),
                                ),
                              );
                              return;
                            }
                            
                            // Validation passed, save
                            context.read<ClientCubit>().savePriceGauge(
                              context.read<Environment>(),
                            );
                          },
                    icon: state.savingPriceGauge
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      state.savingPriceGauge
                          ? 'Enregistrement...'
                          : 'Enregistrer',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Boost Percentage and Price Range Section
              _buildBoostAndPriceRangeSection(
                context,
                gauge.boostPercentage,
                gauge.minPrice,
                gauge.maxPrice,
              ),

              const SizedBox(height: 32),

              // Price Levels Section
              const Text(
                'Niveaux de Prix',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Configurez les 6 niveaux de prix avec leurs plages, messages et couleurs',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 16),

              // Helper info box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.amber[900], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Configuration Flexible',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '✓ Définissez les plages de prix et l\'ordre manuellement pour chaque niveau\n'
                      '✓ L\'ordre doit être unique (1-6) et sera appliqué lors de l\'enregistrement\n'
                      '✓ Vous pouvez attribuer n\'importe quel ordre à n\'importe quelle plage de prix\n'
                      '✓ Les plages de prix déterminent uniquement l\'affichage du message',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber[900],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Price Levels (displayed by order field)
              ...(() {
                // Sort levels by their order field for display
                final sortedLevels = List<PriceLevel>.from(gauge.levels)
                  ..sort((a, b) => a.order.compareTo(b.order));
                
                return sortedLevels.map((level) {
                  // Find original index in unsorted list for updates
                  final originalIndex = gauge.levels.indexWhere((l) => l.name == level.name);
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: PriceLevelEditorWidget(
                      level: level,
                      displayOrder: level.order,
                      originalIndex: originalIndex,
                      onUpdate: (updatedLevel) {
                        context.read<ClientCubit>().updatePriceLevel(
                              originalIndex,
                              updatedLevel,
                            );
                      },
                    ),
                  );
                }).toList();
              })(),

              const SizedBox(height: 32),

              // Info Section
              _buildInfoSection(gauge),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBoostAndPriceRangeSection(
    BuildContext context,
    int boostPercentage,
    int minPrice,
    int maxPrice,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Boost Percentage
          const Text(
            'Pourcentage de Boost',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pourcentage de réduction appliqué lors du "BOOST" (1-50%)',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: boostPercentage.toDouble(),
                  min: 1,
                  max: 50,
                  divisions: 49,
                  label: '$boostPercentage%',
                  onChanged: (value) {
                    context.read<ClientCubit>().updateBoostPercentage(
                          value.toInt(),
                        );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Text(
                  '$boostPercentage%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Price Range (Min/Max)
          const Text(
            'Plage de Prix de la Jauge',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Définit la plage de l\'échelle de la jauge (position de l\'aiguille)',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Min Price
              Expanded(
                child: _PriceFieldWidget(
                  key: const ValueKey('minPrice'),
                  label: 'Prix Minimum (€)',
                  value: minPrice,
                  onChanged: (value) {
                    context.read<ClientCubit>().updateGaugeMinPrice(value);
                  },
                ),
              ),
              const SizedBox(width: 24),
              // Max Price
              Expanded(
                child: _PriceFieldWidget(
                  key: const ValueKey('maxPrice'),
                  label: 'Prix Maximum (€)',
                  value: maxPrice,
                  onChanged: (value) {
                    context.read<ClientCubit>().updateGaugeMaxPrice(value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Get French name for level
  String _getLevelNameInFrench(String levelName) {
    switch (levelName) {
      case 'lowest':
        return 'Le Plus Bas';
      case 'low':
        return 'Bas';
      case 'medium':
        return 'Moyen';
      case 'average':
        return 'Moyenne';
      case 'good':
        return 'Bon';
      case 'excellent':
        return 'Excellent';
      default:
        return levelName;
    }
  }

  /// Validate price levels before saving
  /// Note: Overlap validation removed as price levels are now only used for
  /// displaying messages, not for needle positioning (which uses minPrice/maxPrice)
  String? _validatePriceLevels(List<PriceLevel> levels) {
    // Check each level individually
    for (int i = 0; i < levels.length; i++) {
      final level = levels[i];
      final levelNameFr = _getLevelNameInFrench(level.name);
      
      // Check min < max
      if (level.minPrice >= level.maxPrice) {
        return 'Erreur "$levelNameFr": Le prix minimum (${level.minPrice}€) doit être inférieur au prix maximum (${level.maxPrice}€)';
      }
      
      // Check message is not empty
      if (level.message.trim().isEmpty) {
        return 'Erreur "$levelNameFr": Le message ne peut pas être vide';
      }
      
      // Check color code
      if (!RegExp(r'^#[0-9A-F]{6}$', caseSensitive: false).hasMatch(level.colorCode)) {
        return 'Erreur "$levelNameFr": Code couleur invalide (${level.colorCode})';
      }
    }
    
    return null; // No errors
  }

  Widget _buildInfoSection(gauge) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Informations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (gauge.updatedBy != null) ...[
            Text(
              'Dernière mise à jour par: ${gauge.updatedBy}',
              style: TextStyle(fontSize: 13, color: Colors.blue[800]),
            ),
            const SizedBox(height: 4),
          ],
          if (gauge.updatedAt != null)
            Text(
              'Date: ${_formatDate(gauge.updatedAt!)}',
              style: TextStyle(fontSize: 13, color: Colors.blue[800]),
            ),
          const SizedBox(height: 12),
          Text(
            '💡 Les modifications seront immédiatement visibles dans l\'application mobile après enregistrement.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.blue[800],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '📊 Ordre d\'affichage: Les niveaux sont affichés dans la jauge de gauche à droite, commençant par le Niveau 1 à gauche jusqu\'au Niveau 6 à droite.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.blue[800],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// A StatefulWidget that properly manages the TextEditingController lifecycle
/// to prevent input issues when the parent rebuilds.
class _PriceFieldWidget extends StatefulWidget {
  final String label;
  final int value;
  final Function(int) onChanged;

  const _PriceFieldWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_PriceFieldWidget> createState() => _PriceFieldWidgetState();
}

class _PriceFieldWidgetState extends State<_PriceFieldWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _isEditing = true;
    } else {
      _isEditing = false;
      // When losing focus, sync the controller value with the widget value
      // in case the user left an invalid value
      final currentValue = int.tryParse(_controller.text);
      if (currentValue == null || currentValue < 0) {
        _controller.text = widget.value.toString();
      }
    }
  }

  @override
  void didUpdateWidget(covariant _PriceFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update the controller if:
    // 1. The widget value changed externally
    // 2. We're not currently editing (user is not typing)
    if (!_isEditing && oldWidget.value != widget.value) {
      final currentControllerValue = int.tryParse(_controller.text);
      if (currentControllerValue != widget.value) {
        _controller.text = widget.value.toString();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            suffixText: '€',
            suffixStyle: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          onChanged: (text) {
            final parsedValue = int.tryParse(text);
            if (parsedValue != null && parsedValue >= 0) {
              widget.onChanged(parsedValue);
            }
          },
        ),
      ],
    );
  }
}
