import "package:flutter/material.dart";

class ScreenBackground extends StatelessWidget {
  const ScreenBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: FittedBox(child: Image.asset("assets/images/background.jpg")),
      ),
      Positioned.fill(child: child),
    ],
  );
}
