import 'package:flutter/material.dart';
import 'dart:async';
import '../dialogs/user_menu_dialog.dart';

class UserMenuButton extends StatefulWidget {
  const UserMenuButton({super.key});

  @override
  State<UserMenuButton> createState() => _UserMenuButtonState();
}

class _UserMenuButtonState extends State<UserMenuButton> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  Timer? _hideTimer;
  bool _isHoveringButton = false;
  bool _isHoveringMenu = false;

  void _showMenu() {
    _hideTimer?.cancel();
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: 230,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(-180, 40),
          child: Material(
            color: Colors.transparent,
            child: MouseRegion(
              onEnter: (_) {
                _isHoveringMenu = true;
                _hideTimer?.cancel();
              },
              onExit: (_) {
                _isHoveringMenu = false;
                _startHideTimer();
              },
              child: const UserMenuDialog(),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 100), () {
      if (!_isHoveringButton && !_isHoveringMenu) {
        _hideMenu();
      }
    });
  }

  void _hideMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _hideMenu();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: MouseRegion(
        onEnter: (_) {
          _isHoveringButton = true;
          _showMenu();
        },
        onExit: (_) {
          _isHoveringButton = false;
          _startHideTimer();
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.person,
              color: Colors.grey,
              size: 24,
            ),
            onPressed: () {
              if (_overlayEntry == null) {
                _showMenu();
              } else {
                _hideMenu();
              }
            },
          ),
        ),
      ),
    );
  }
}