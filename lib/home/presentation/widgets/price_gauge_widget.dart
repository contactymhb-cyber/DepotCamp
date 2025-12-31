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
  static const double labelGap = 20.0;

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

    // Draw gray background track
    final Paint trackPaint = Paint()
      ..color = const Color(0xFFE8E8E8) // #E8E8E8
      ..style = PaintingStyle.stroke
      ..strokeWidth = 32
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Draw colored arcs in order from left to right (based on order field)
    for (int i = 0; i < levels.length; i++) {
      final PriceLevel level = levels[i];
      final Color color = _hexToColor(level.colorCode);

      final Paint paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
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

    // Draw gray border and base line (12px thick) - AFTER colored arcs
    final Paint borderPaint = Paint()
      ..color = const Color(0xFFE8E8E8) // #E8E8E8
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    // Calculate border positions
    final double outerRadius = radius + 10;
    
    // Calculate endpoints
    final double leftOuterX = centerX + outerRadius * math.cos(startAngle);
    final double leftOuterY = centerY + outerRadius * math.sin(startAngle);
    final double rightOuterX =
        centerX + outerRadius * math.cos(startAngle + sweepAngle);
    final double rightOuterY =
        centerY + outerRadius * math.sin(startAngle + sweepAngle);
    
    // Draw outer arc border
    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: outerRadius),
      startAngle,
      sweepAngle,
      false,
      borderPaint,
    );
    
    // Draw gray base line at the bottom (connecting the two extremities)
    // Increased by 8px (20px total) to expand downward
    final Paint baseLinePaint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20 // Increased from 12px by 8px
      ..strokeCap = StrokeCap.round;
    
    // Move base line down by 4px (half of the increase) to expand downward
    canvas.drawLine(
      Offset(leftOuterX, leftOuterY + 4),
      Offset(rightOuterX, rightOuterY + 4),
      baseLinePaint,
    );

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
    final double needleAngle = startAngle + 
                              (levelIndex * arcPerLevel) + 
                              (arcPerLevel * progressInLevel);

    // Draw custom needle shape (like image - elongated triangle)
    final double needleLength = radius + 5;
    final double needleWidth = 16.0; // Width at the base (doubled)
    
    // Create needle path (custom shape)
    final Path needlePath = Path();
    
    // Calculate the tip of the needle
    final double tipX = centerX + needleLength * math.cos(needleAngle);
    final double tipY = centerY + needleLength * math.sin(needleAngle);
    
    // Calculate the perpendicular angle for the base width
    final double perpAngle = needleAngle + (math.pi / 2);
    
    // Base points (wider part at center)
    final double baseLeft1X = centerX + (needleWidth / 2) * math.cos(perpAngle);
    final double baseLeft1Y = centerY + (needleWidth / 2) * math.sin(perpAngle);
    final double baseRight1X = centerX - (needleWidth / 2) * math.cos(perpAngle);
    final double baseRight1Y = centerY - (needleWidth / 2) * math.sin(perpAngle);
    
    // Create the needle shape: triangle from base to tip
    needlePath.moveTo(baseLeft1X, baseLeft1Y);
    needlePath.lineTo(tipX, tipY);
    needlePath.lineTo(baseRight1X, baseRight1Y);
    needlePath.close();
    
    // Draw the needle with solid black fill
    final Paint needlePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(needlePath, needlePaint);

    // Center circle (larger, with border) - to cover the base of the needle
    final Paint centerBorderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 10, centerBorderPaint);

    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 6, centerPaint);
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
      final double labelCenterAngle =
          (labelStartAngle + labelEndAngle) / 2;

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
      painter.paint(
        canvas,
        Offset(-charWidth / 2, -painter.height / 2),
      );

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

