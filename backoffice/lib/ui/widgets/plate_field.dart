import 'package:flutter/material.dart';

class PlateField extends StatefulWidget {
  final String label;
  final String value;
  final Future<bool> Function(String) onUpdateField;
  final String? Function(String?)? validator;

  const PlateField({
    super.key,
    required this.label,
    required this.value,
    required this.onUpdateField,
    this.validator,
  });

  @override
  State<PlateField> createState() => _PlateFieldState();
}

class _PlateFieldState extends State<PlateField> {
  late TextEditingController _controller;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isEditing = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(PlateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && widget.value != oldWidget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isProcessing = true;
      });

      try {
        final success = await widget.onUpdateField(_controller.text);
        if (success) {
          setState(() {
            _isEditing = false;
          });
        }
      } finally {
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    }
  }

  void _handleCancel() {
    setState(() {
      _controller.text = widget.value;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            widget.label,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _isEditing ? Colors.blueAccent : Color( 0xFFE0E0E0),
              ),
            ),
            child: Stack(
              children: [
                if (!_isEditing)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 12,
                      top: 8,
                      right: 40,
                      bottom: 8,
                    ),
                    child: Text(
                      widget.value,
                      style: const TextStyle(fontSize: 14),
                    ),
                  )
                else
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _controller,
                      enabled: !_isProcessing,
                      validator: widget.validator,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.only(
                          left: 12,
                          top: 8,
                          right: 40,
                          bottom: 8,
                        ),
                        border: InputBorder.none,
                        errorStyle: const TextStyle(
                          fontSize: 12,
                          height: 0.8,
                        ),
                        suffixIcon: _isProcessing
                            ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        )
                            : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                size: 24,
                                color: Colors.green,
                              ),
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                              onPressed: _handleSave,
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 24,
                                color: Colors.red,
                              ),
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                              onPressed: _handleCancel,
                            ),
                          ],
                        ),
                      ),
                      onFieldSubmitted: (_) => _handleSave(),
                    ),
                  ),
                if (!_isEditing)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      icon: const Icon(
                        Icons.edit,
                        size: 24,
                        color: Colors.black54,
                      ),
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        setState(() {
                          _isEditing = true;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}