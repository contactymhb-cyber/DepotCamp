import 'package:depotcamp_backoffice/repository/price_level.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class PriceLevelEditorWidget extends StatefulWidget {
  final PriceLevel level;
  final int displayOrder; // Order based on price range (1-6)
  final int originalIndex; // Original index in unsorted list
  final Function(PriceLevel) onUpdate;

  const PriceLevelEditorWidget({
    super.key,
    required this.level,
    required this.displayOrder,
    required this.originalIndex,
    required this.onUpdate,
  });

  @override
  State<PriceLevelEditorWidget> createState() => _PriceLevelEditorWidgetState();
}

class _PriceLevelEditorWidgetState extends State<PriceLevelEditorWidget> {
  bool _isExpanded = false;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;
  late TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _minPriceController = TextEditingController(
      text: widget.level.minPrice.toString(),
    );
    _maxPriceController = TextEditingController(
      text: widget.level.maxPrice.toString(),
    );
    _messageController = TextEditingController(text: widget.level.message);
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PriceLevelEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update controllers if the value changed externally (not from user input)
    // Check if the controller's current value differs from the widget's value
    if (oldWidget.level != widget.level) {
      // Update min price only if different from controller
      final currentMinPrice = int.tryParse(_minPriceController.text) ?? 0;
      if (currentMinPrice != widget.level.minPrice) {
        _minPriceController.text = widget.level.minPrice.toString();
      }
      
      // Update max price only if different from controller
      final currentMaxPrice = int.tryParse(_maxPriceController.text) ?? 0;
      if (currentMaxPrice != widget.level.maxPrice) {
        _maxPriceController.text = widget.level.maxPrice.toString();
      }
      
      // Update message only if different from controller
      if (_messageController.text != widget.level.message) {
        _messageController.text = widget.level.message;
      }
    }
  }

  Color _parseColor(String colorCode) {
    try {
      return Color(
        int.parse(colorCode.substring(1), radix: 16) + 0xFF000000,
      );
    } catch (e) {
      return Colors.grey;
    }
  }

  String _getLevelTitle() {
    final nameFr = _getLevelNameInFrench(widget.level.name);
    return 'Niveau ${widget.displayOrder}: $nameFr';
  }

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

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(widget.level.colorCode);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isExpanded ? color : const Color(0xFFE0E0E0),
          width: _isExpanded ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header (always visible)
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Color indicator
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Title and price range
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getLevelTitle(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.level.minPrice}€ - ${widget.level.maxPrice}€',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Expand icon
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),

          // Expanded content
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order and Price Range
                  Row(
                    children: [
                      // Order Number
                      SizedBox(
                        width: 80,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ordre',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              initialValue: widget.level.order.toString(),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                hintText: '1-6',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                              ),
                              onChanged: (value) {
                                final order = int.tryParse(value);
                                if (order != null && order >= 1 && order <= 6) {
                                  widget.onUpdate(
                                    widget.level.copyWith(order: order),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Min Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Prix Min (€)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _minPriceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                hintText: 'Ex: 0',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: widget.level.minPrice >= widget.level.maxPrice
                                        ? Colors.red
                                        : Colors.grey,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                errorText: widget.level.minPrice >= widget.level.maxPrice
                                    ? 'Doit être < Max'
                                    : null,
                              ),
                              onChanged: (value) {
                                final price = int.tryParse(value) ?? 0;
                                widget.onUpdate(
                                  widget.level.copyWith(minPrice: price),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Max Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Prix Max (€)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _maxPriceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                hintText: 'Ex: 10000',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: widget.level.maxPrice <= widget.level.minPrice
                                        ? Colors.red
                                        : Colors.grey,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                errorText: widget.level.maxPrice <= widget.level.minPrice
                                    ? 'Doit être > Min'
                                    : null,
                              ),
                              onChanged: (value) {
                                final price = int.tryParse(value) ?? 0;
                                widget.onUpdate(
                                  widget.level.copyWith(maxPrice: price),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Show warning if overlap detected
                  if (widget.level.minPrice >= widget.level.maxPrice)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.red[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Le prix minimum doit être inférieur au prix maximum',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Message
                  const Text(
                    'Message',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: 'Message affiché aux utilisateurs...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    onChanged: (value) {
                      widget.onUpdate(
                        widget.level.copyWith(message: value),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Color Picker
                  Row(
                    children: [
                      const Text(
                        'Couleur',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => _showColorPicker(context),
                        child: Container(
                          width: 60,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.black26),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.level.colorCode.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showColorPicker(BuildContext context) {
    Color pickerColor = _parseColor(widget.level.colorCode);
    final colorCodeController = TextEditingController(
      text: widget.level.colorCode.toUpperCase(),
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Choisir une couleur'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Color Picker
                  ColorPicker(
                    pickerColor: pickerColor,
                    onColorChanged: (color) {
                      setState(() {
                        pickerColor = color;
                        colorCodeController.text = '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
                      });
                    },
                    pickerAreaHeightPercent: 0.8,
                    enableAlpha: false,
                    displayThumbColor: true,
                    labelTypes: const [],
                  ),
                  const SizedBox(height: 20),
                  // Color Code Input Field
                  TextField(
                    controller: colorCodeController,
                    decoration: InputDecoration(
                      labelText: 'Code Couleur',
                      hintText: '#RRGGBB',
                      prefixIcon: const Icon(Icons.tag),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      helperText: 'Format: #RRGGBB (ex: #FF0000)',
                    ),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 16,
                    ),
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (value) {
                      // Validate hex color format
                      if (RegExp(r'^#[0-9A-F]{6}$', caseSensitive: false).hasMatch(value)) {
                        try {
                          final newColor = Color(
                            int.parse(value.substring(1), radix: 16) + 0xFF000000,
                          );
                          setState(() {
                            pickerColor = newColor;
                          });
                        } catch (e) {
                          // Invalid color, ignore
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  colorCodeController.dispose();
                  Navigator.of(context).pop();
                },
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () {
                  final hexColor = '#${pickerColor.value.toRadixString(16).substring(2).toUpperCase()}';
                  widget.onUpdate(
                    widget.level.copyWith(colorCode: hexColor),
                  );
                  colorCodeController.dispose();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003366),
                  foregroundColor: Colors.white,
                ),
                child: const Text('OK'),
              ),
            ],
          );
        },
      ),
    );
  }
}

