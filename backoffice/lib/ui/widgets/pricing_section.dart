import 'package:depotcamp_backoffice/ui/input_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../state/client/client_cubit.dart';
import '../dialogs/dialog_confirm_sell_price_update.dart';
import 'price_box.dart';

class PricingSection extends StatefulWidget {
  final String sellPrice;
  final String offerPrice;
  final String? marketPrice;
  final ValueChanged<double> onUpdateOfferPrice;

  const PricingSection({
    super.key,
    required this.sellPrice,
    required this.offerPrice,
    this.marketPrice,
    required this.onUpdateOfferPrice,
  });

  @override
  State<PricingSection> createState() => _PricingSectionState();
}

class _PricingSectionState extends State<PricingSection> {
  bool isEditingOffer = false;
  bool isEditingSell = false;
  bool isEditingMarket = false;
  late TextEditingController _offerController;
  late TextEditingController _sellController;
  late TextEditingController _marketController;

  @override
  void initState() {
    super.initState();
    _offerController = TextEditingController(
      text: widget.offerPrice.replaceAll('€', '').trim(),
    );
    _sellController = TextEditingController(
      text: widget.sellPrice == "null"
          ? ""
          : widget.sellPrice.replaceAll('€', '').trim(),
    );
    _marketController = TextEditingController(
      text: widget.marketPrice == null || widget.marketPrice == "null"
          ? ""
          : widget.marketPrice!.replaceAll('€', '').trim(),
    );
  }

  @override
  void dispose() {
    _offerController.dispose();
    _sellController.dispose();
    _marketController.dispose();
    super.dispose();
  }

  Future<bool> _showOfferConfirmationDialog(String newPrice) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: Row(
                children: [
                  Icon(Icons.euro_rounded, color: Colors.green[700], size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Confirmer la vente immédiate',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Voulez-vous confirmer la mise à jour du prix de rachat immédiat ?',
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Prix actuel:',
                              style: TextStyle(fontSize: 14),
                            ),
                            Text(
                              '${widget.offerPrice} €',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Nouveau prix:',
                              style: TextStyle(fontSize: 14),
                            ),
                            Text(
                              '$newPrice €',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Cette action mettra à jour le prix de rachat immédiat pour ce client.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Confirmer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  void _handleOfferSubmit() async {
    final newPriceString = _offerController.text.trim();
    final double? newPrice = num.tryParse(newPriceString)?.toDouble();
    if (newPriceString.isEmpty || newPrice == null) return;

    final confirmed = await _showOfferConfirmationDialog(newPriceString);
    if (confirmed) {
      setState(() {
        isEditingOffer = false;
      });
      widget.onUpdateOfferPrice(newPrice);
    }
  }

  void _handleSellPriceSubmit() async {
    final newPriceString = _sellController.text.trim();
    final double? newPrice = num.tryParse(newPriceString)?.toDouble();
    if (newPriceString.isEmpty || newPrice == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DialogConfirmSellPriceUpdate(
        currentPrice: widget.sellPrice == "null" ? "" : widget.sellPrice,
        newPrice: newPriceString,
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        isEditingSell = false;
      });
      await context.read<ClientCubit>().updateClient(
        environment: context.read(),
        sellPrice: newPriceString,
      );
    }
  }

  void _handleMarketPriceSubmit() async {
    final newPriceString = _marketController.text.trim();
    final double? newPrice = num.tryParse(newPriceString)?.toDouble();
    if (newPriceString.isNotEmpty && newPrice == null) return; // Allow empty to clear

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la mise à jour'),
        content: Text(newPriceString.isEmpty 
            ? 'Voulez-vous supprimer le prix du marché ?' 
            : 'Voulez-vous mettre à jour le prix du marché à $newPriceString € ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        isEditingMarket = false;
      });
      await context.read<ClientCubit>().updateClient(
        environment: context.read(),
        marketPrice: newPriceString.isEmpty ? "null" : newPriceString, // Function updateClient allows removing by passing "null" or empty, wait, updateClient.js accepts marketPrice. We should pass empty string or null. Let's pass empty string. Actually we can just pass empty string.
      );
    }
  }

  Widget _buildEditablePrice({
    required String label,
    required String price,
    required Color backgroundColor,
    required bool isEditing,
    required TextEditingController controller,
    required VoidCallback onEdit,
    required VoidCallback onSubmit,
    required VoidCallback onCancel,
  }) {
    if (!isEditing) {
      return InkWell(
        onTap: onEdit,
        child: Stack(
          children: [
            SizedBox(
              width: 200,
              child: PriceBox(
                label: label,
                price: price == "null" || price.isEmpty
                    ? "Non défini"
                    : "$price €",
                backgroundColor: backgroundColor,
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Icon(Icons.edit, size: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    } else {
      return Container(
        width: 300,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    validator: InputValidators.validatePrice,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      suffixText: '€',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onSubmit,
                  icon: const Icon(Icons.check_circle),
                  color: Colors.green[700],
                  iconSize: 28,
                ),
                IconButton(
                  onPressed: onCancel,
                  icon: const Icon(Icons.cancel),
                  color: Colors.red[400],
                  iconSize: 28,
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.euro, size: 20, color: Colors.black54),
            SizedBox(width: 8),
            Text(
              'Tarifs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildEditablePrice(
          label: 'Prix souhaité',
          price: widget.sellPrice,
          backgroundColor: const Color(0xFFBBDEF0),
          isEditing: isEditingSell,
          controller: _sellController,
          onEdit: () => setState(() => isEditingSell = true),
          onSubmit: _handleSellPriceSubmit,
          onCancel: () => setState(() {
            isEditingSell = false;
            _sellController.text = widget.sellPrice == "null"
                ? ""
                : widget.sellPrice.replaceAll('€', '').trim();
          }),
        ),
        const SizedBox(height: 8),
        _buildEditablePrice(
          label: 'Prix rachat immédiat',
          price: widget.offerPrice,
          backgroundColor: const Color(0xFFC8E6C9),
          isEditing: isEditingOffer,
          controller: _offerController,
          onEdit: () => setState(() => isEditingOffer = true),
          onSubmit: _handleOfferSubmit,
          onCancel: () => setState(() {
            isEditingOffer = false;
            _offerController.text = widget.offerPrice
                .replaceAll('€', '')
                .trim();
          }),
        ),
        const SizedBox(height: 8),
        _buildEditablePrice(
          label: 'Prix du marché',
          price: widget.marketPrice ?? "null",
          backgroundColor: const Color(0xFFFFF9C4), // Yellowish background
          isEditing: isEditingMarket,
          controller: _marketController,
          onEdit: () => setState(() => isEditingMarket = true),
          onSubmit: _handleMarketPriceSubmit,
          onCancel: () => setState(() {
            isEditingMarket = false;
            _marketController.text = widget.marketPrice == null || widget.marketPrice == "null"
                ? ""
                : widget.marketPrice!.replaceAll('€', '').trim();
          }),
        ),
      ],
    );
  }
}
