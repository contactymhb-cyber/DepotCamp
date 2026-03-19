import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class VerticalSpace extends StatelessWidget {
  const VerticalSpace(this.height, {super.key});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height.h);
}
