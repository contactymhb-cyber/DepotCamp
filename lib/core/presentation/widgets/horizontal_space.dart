import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class HorizontalSpace extends StatelessWidget {
  const HorizontalSpace(this.width, {super.key});

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(width: width.w);
}
