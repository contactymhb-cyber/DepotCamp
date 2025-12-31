import "dart:math" as math;

import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

class PriceGaugeWidget extends StatelessWidget {
  final double currentPrice;
  final PriceGauge priceGauge;

  /// Gap between the outer gauge border and the text labels baseline
  /// Adjust this value to move labels closer or further from the gauge
  static const double labelGap = 12.0;

  const PriceGaugeWidget({
    required this.currentPrice,
    required this.priceGauge,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Sort levels by order
    final List<PriceLevel> sortedLevels = List.from(priceGauge.levels)
      ..sort((PriceLevel a, PriceLevel b) => a.order.compareTo(b.order));

    return SizedBox(
      width: 300.w,
      height: 200.h,
      child: CustomPaint(
        painter: _GaugePainter(
          levels: sortedLevels,
          currentPrice: currentPrice,
          labelGap: labelGap,
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final List<PriceLevel> levels;
  final double currentPrice;
  final double labelGap;

  // Label configuration: text, startArcIndex, endArcIndex (0-based)
  static const List<_LabelConfig> _labels = <_LabelConfig>[
    _LabelConfig(text: "Express", startArc: 0, endArc: 0),
    _LabelConfig(text: "Bien placé", startArc: 1, endArc: 2),
    _LabelConfig(text: "Hors marché", startArc: 3, endArc: 4),
    _LabelConfig(text: "Miracle", startArc: 5, endArc: 5),
  ];

  _GaugePainter({
    required this.levels,
    required this.currentPrice,
    required this.labelGap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height - 30;
    final double radius = size.width / 2 - 40;

    // Draw gauge arcs (6 levels)
    const double startAngle = math.pi; // Start at left (180°)
    const double sweepAngle = math.pi; // Sweep 180° to right

    final double arcPerLevel = sweepAngle / levels.length;

    // Gray perimeter dimensions
    const double arcThickness = 33.0; // Thickness of the colored arc area
    const double borderThickness = 12.0; // Gray border around the arc
    final double innerRadius = radius - (arcThickness / 5) - borderThickness;
    final double outerRadius = radius + (arcThickness / 2) + borderThickness;

    // Bottom base dimensions
    const double baseHeight = 14.0; // Height of the flat bottom base
    final double capRadius =
        (outerRadius - innerRadius) / 2; // Radius for end caps (top corners)
    const double bottomCornerRadius = 10.0; // Radius for bottom corners (adjustable)

    // Calculate key points
    final double leftOuterX = centerX - outerRadius; // Left edge of outer arc
    final double rightOuterX = centerX + outerRadius; // Right edge of outer arc
    final double leftInnerX = centerX - innerRadius; // Left edge of inner arc
    final double rightInnerX = centerX + innerRadius; // Right edge of inner arc
    final double baseY = centerY + baseHeight; // Bottom of the base

    // Draw unified gray perimeter as a single filled Path
    final Path perimeterPath = Path();
    final Paint perimeterPaint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Start at top-left of outer arc
    perimeterPath
      ..moveTo(leftOuterX, centerY)
      // Outer arc (from left to right, 180° sweep)
      ..arcTo(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: outerRadius),
        startAngle, // Start at left (π)
        sweepAngle, // Sweep to right (π)
        false,
      )
      // Right side: line down to base, with rounded corner
      ..arcTo(
        Rect.fromCircle(
          center: Offset(rightOuterX - capRadius, centerY),
          radius: capRadius,
        ),
        -math.pi / 2, // Start from top
        math.pi / 2, // Sweep 90° to right side
        false,
      )
      ..lineTo(rightOuterX, baseY - bottomCornerRadius)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(rightOuterX - bottomCornerRadius, baseY - bottomCornerRadius),
          radius: bottomCornerRadius,
        ),
        0, // Start from right
        math.pi / 2, // Sweep 90° to bottom
        false,
      )
      // Bottom base line (from right to left)
      ..lineTo(leftOuterX + bottomCornerRadius, baseY)
      // Left side: rounded corner and line up
      ..arcTo(
        Rect.fromCircle(
          center: Offset(leftOuterX + bottomCornerRadius, baseY - bottomCornerRadius),
          radius: bottomCornerRadius,
        ),
        math.pi / 2, // Start from bottom
        math.pi / 2, // Sweep 90° to left
        false,
      )
      ..lineTo(leftOuterX, centerY)
      ..close();

    // Now cut out the inner area (create the hollow center)
    // Inner arc path (counter-clockwise to cut out)
    final Path innerCutout = Path()
      ..moveTo(leftInnerX, centerY)
      ..arcTo(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: innerRadius),
        startAngle,
        sweepAngle,
        false,
      )
      ..lineTo(rightInnerX, centerY)
      ..close();

    // Combine paths: perimeter minus inner cutout
    final Path finalPath = Path.combine(
      PathOperation.difference,
      perimeterPath,
      innerCutout,
    );

    canvas.drawPath(finalPath, perimeterPaint);

    // Draw colored arcs in order from left to right (based on order field)
    for (int i = 0; i < levels.length; i++) {
      final PriceLevel level = levels[i];
      final Color color = _hexToColor(level.colorCode);

      final Paint paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = arcThickness
        ..strokeCap = StrokeCap.butt;

      final double currentStartAngle = startAngle + (i * arcPerLevel);
      final double currentSweepAngle = arcPerLevel;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        currentStartAngle,
        currentSweepAngle,
        false,
        paint,
      );
    }

    // Draw curved text labels outside the outer border
    // labelGap controls the space between the gauge border and text labels
    final double labelRadius = outerRadius + labelGap;
    _drawCurvedLabels(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      labelRadius: labelRadius,
      startAngle: startAngle,
      arcPerLevel: arcPerLevel,
    );

    // Draw needle based on which level the price falls in (ABOVE border)
    // Find which level contains the current price (ordered by order field)
    int levelIndex = 0;
    double progressInLevel = 0.0;

    for (int i = 0; i < levels.length; i++) {
      final PriceLevel level = levels[i];
      if (currentPrice >= level.minPrice && currentPrice <= level.maxPrice) {
        levelIndex = i;
        // Calculate progress within this specific level (0.0 to 1.0)
        final double range = level.maxPrice - level.minPrice;
        progressInLevel = (currentPrice - level.minPrice) / range;

        break;
      }
    }

    // Calculate needle angle based on level index (left to right order)
    final double needleAngle =
        startAngle +
        (levelIndex * arcPerLevel) +
        (arcPerLevel * progressInLevel);

    // ============ NEEDLE PIVOT POINT (moves entire needle + circle as one unit) ============
    // Offset for the needle pivot point (adjustable - moves entire needle assembly)
    const double needlePivotOffsetX = 0.0; // Horizontal offset (positive = right, negative = left)
    const double needlePivotOffsetY = 4.0; // Vertical offset (positive = down, negative = up)
    
    // Calculate the pivot point (center of the needle assembly)
    final double pivotX = centerX + needlePivotOffsetX;
    final double pivotY = centerY + needlePivotOffsetY;

    // Draw custom needle shape (like reference image - wider, tapered with curved sides)
    final double needleLength = radius + 8;
    const double needleBaseWidth = 22.0; // Width at the base
    const double needleTipWidth = 4.0; // Width at the tip (slightly rounded, not sharp)

    // Create needle path (custom shape with curved sides)
    final Path needlePath = Path();

    // Calculate the perpendicular angle for width
    final double perpAngle = needleAngle + (math.pi / 2);

    // Base points (at pivot point)
    final double baseLeftX = pivotX + (needleBaseWidth / 2) * math.cos(perpAngle);
    final double baseLeftY = pivotY + (needleBaseWidth / 2) * math.sin(perpAngle);
    final double baseRightX = pivotX - (needleBaseWidth / 2) * math.cos(perpAngle);
    final double baseRightY = pivotY - (needleBaseWidth / 2) * math.sin(perpAngle);

    // Tip points (slightly apart for rounded tip effect)
    final double tipLeftX = pivotX + needleLength * math.cos(needleAngle) +
        (needleTipWidth / 2) * math.cos(perpAngle);
    final double tipLeftY = pivotY + needleLength * math.sin(needleAngle) +
        (needleTipWidth / 2) * math.sin(perpAngle);
    final double tipRightX = pivotX + needleLength * math.cos(needleAngle) -
        (needleTipWidth / 2) * math.cos(perpAngle);
    final double tipRightY = pivotY + needleLength * math.sin(needleAngle) -
        (needleTipWidth / 2) * math.sin(perpAngle);

    // Control points for curved sides (at ~60% of needle length)
    const double curvePosition = 0.6;
    final double controlLeftX = pivotX + (needleLength * curvePosition) * math.cos(needleAngle) +
        (needleBaseWidth * 0.25) * math.cos(perpAngle);
    final double controlLeftY = pivotY + (needleLength * curvePosition) * math.sin(needleAngle) +
        (needleBaseWidth * 0.25) * math.sin(perpAngle);
    final double controlRightX = pivotX + (needleLength * curvePosition) * math.cos(needleAngle) -
        (needleBaseWidth * 0.25) * math.cos(perpAngle);
    final double controlRightY = pivotY + (needleLength * curvePosition) * math.sin(needleAngle) -
        (needleBaseWidth * 0.25) * math.sin(perpAngle);

    // Create the needle shape with curved sides
    needlePath
      ..moveTo(baseLeftX, baseLeftY)
      ..quadraticBezierTo(controlLeftX, controlLeftY, tipLeftX, tipLeftY)
      ..lineTo(tipRightX+1, tipRightY+1) // Tip edge (creates slightly rounded tip)
      ..quadraticBezierTo(controlRightX, controlRightY, baseRightX, baseRightY)
      ..close();

    // Draw the needle with dark grey/black fill
    final Paint needlePaint = Paint()
      ..color = const Color(0xFF3D3D3D)
      ..style = PaintingStyle.fill;

    canvas.drawPath(needlePath, needlePaint);

    // Center circle (larger, with thick black ring and white center)
    // Uses the same pivot point so it moves with the needle
    const double outerCircleRadius = 14.0;
    const double innerCircleRadius = 8.0;

    final Paint centerBorderPaint = Paint()
      ..color = const Color(0xFF3D3D3D)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(pivotX, pivotY), outerCircleRadius, centerBorderPaint);

    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(pivotX, pivotY), innerCircleRadius, centerPaint);
  }

  /// Draws text labels along a curved path following the gauge arc
  void _drawCurvedLabels({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double labelRadius,
    required double startAngle,
    required double arcPerLevel,
  }) {
    for (final _LabelConfig label in _labels) {
      // Calculate the center angle for this label's arc span
      final double labelStartAngle =
          startAngle + (label.startArc * arcPerLevel);
      final double labelEndAngle =
          startAngle + ((label.endArc + 1) * arcPerLevel);
      final double labelCenterAngle = (labelStartAngle + labelEndAngle) / 2;

      _drawTextAlongArc(
        canvas: canvas,
        text: label.text,
        centerX: centerX,
        centerY: centerY,
        radius: labelRadius,
        centerAngle: labelCenterAngle,
      );
    }
  }

  /// Draws a single text string along an arc, with each character following
  /// the curve
  void _drawTextAlongArc({
    required Canvas canvas,
    required String text,
    required double centerX,
    required double centerY,
    required double radius,
    required double centerAngle,
  }) {
    // Text style matching Poppins - grey color
    const TextStyle textStyle = TextStyle(
      color: Color(0xFF9E9E9E), // Grey 500 equivalent
      fontSize: 14.0,
      fontFamily: "Poppins",
      fontWeight: FontWeight.w500,
    );

    // Measure each character's width using TextPainter
    final List<double> charWidths = <double>[];
    final List<TextPainter> charPainters = <TextPainter>[];
    double totalWidth = 0;

    for (int i = 0; i < text.length; i++) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: text[i], style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      charPainters.add(painter);
      charWidths.add(painter.width);
      totalWidth += painter.width;
    }

    // Calculate the angular span needed for the text
    // Arc length = radius * angle, so angle = arc length / radius
    final double totalAngleSpan = totalWidth / radius;

    // Start angle for the first character (centered around centerAngle)
    double currentAngle = centerAngle - (totalAngleSpan / 2);

    // Draw each character
    for (int i = 0; i < text.length; i++) {
      final TextPainter painter = charPainters[i];
      final double charWidth = charWidths[i];

      // Calculate angle for this character's center
      final double charAngleSpan = charWidth / radius;
      final double charCenterAngle = currentAngle + (charAngleSpan / 2);

      // Calculate position on the arc
      final double x = centerX + radius * math.cos(charCenterAngle);
      final double y = centerY + radius * math.sin(charCenterAngle);

      // Save canvas state
      canvas.save();

      // Translate to character position
      canvas.translate(x, y);

      // Rotate to follow the arc tangent
      // Add π/2 (90°) because text baseline should be perpendicular to radius
      canvas.rotate(charCenterAngle + (math.pi / 2));

      // Draw the character centered at the position
      painter.paint(canvas, Offset(-charWidth / 2, -painter.height / 2));

      // Restore canvas state
      canvas.restore();

      // Move to next character position
      currentAngle += charAngleSpan;
    }
  }

  Color _hexToColor(String hexCode) {
    final String hex = hexCode.replaceAll("#", "");
    return Color(int.parse("FF$hex", radix: 16));
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.currentPrice != currentPrice ||
      oldDelegate.levels != levels ||
      oldDelegate.labelGap != labelGap;
}

/// Configuration for a label on the gauge
class _LabelConfig {
  final String text;
  final int startArc; // 0-based index of the starting arc
  final int endArc; // 0-based index of the ending arc

  const _LabelConfig({
    required this.text,
    required this.startArc,
    required this.endArc,
  });
}
