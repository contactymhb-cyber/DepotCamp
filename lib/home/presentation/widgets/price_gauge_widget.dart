import "dart:math" as math;
import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:google_fonts/google_fonts.dart";

class PriceGaugeWidget extends StatelessWidget {
  final double currentPrice;
  final PriceGauge priceGauge;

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
      child: Stack(
        children: <Widget>[
          // Main gauge
          Positioned.fill(
            child: CustomPaint(
              painter: _GaugePainter(
                levels: sortedLevels,
                currentPrice: currentPrice,
              ),
            ),
          ),

          // Labels around the gauge, aligned with arcs
          _buildAlignedLabels(sortedLevels),
        ],
      ),
    );
  }

  Widget _buildAlignedLabels(List<PriceLevel> levels) => Stack(
      children: <Widget>[
        // Bottom left - Expres (rotated -45 degrees)
        Positioned(
          left: -6.w, // Back to visible position
          bottom: 80.h, // Moved up by 48px (was 15.h)
          child: Transform.rotate(
            angle: -70 * (math.pi / 180), // -45 degrees in radians
            child: Text(
              "Expres",
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Top left - Bien placé (rotated -40 degrees)
        Positioned(
          left: 45.w,
          top: 19.h,
          child: Transform.rotate(
            angle: -29 * (math.pi / 180), // -40 degrees in radians
            child: Text(
              "Bien placé",
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Top right - Hors marché (rotated 40 degrees)
        Positioned(
          right: 30.w,
          top: 25.h,
          child: Transform.rotate(
            angle: 35 * (math.pi / 180), // 40 degrees in radians
            child: Text(
              "Hors marché",
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        // Bottom right - Miracle (rotated 60 degrees)
        Positioned(
          right: -12.w, // Back to visible position
          bottom: 63.h, // Moved up by 48px (was 15.h)
          child: Transform.rotate(
            angle: 73 * (math.pi / 180), // 60 degrees in radians
            child: Text(
              "Miracle",
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
}

class _GaugePainter extends CustomPainter {
  final List<PriceLevel> levels;
  final double currentPrice;

  _GaugePainter({
    required this.levels,
    required this.currentPrice,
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

    // Draw colored arcs in REVERSE order (dark red on right → bright green on left)
    // Reverse the levels so dark red (lowest) is on the right
    final List<PriceLevel> reversedLevels = levels.reversed.toList();
    
    for (int i = 0; i < reversedLevels.length; i++) {
      final PriceLevel level = reversedLevels[i];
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
    final double outerRadius = radius + 15;
    
    // Calculate endpoints
    final double leftOuterX = centerX + outerRadius * math.cos(startAngle);
    final double leftOuterY = centerY + outerRadius * math.sin(startAngle);
    final double rightOuterX = centerX + outerRadius * math.cos(startAngle + sweepAngle);
    final double rightOuterY = centerY + outerRadius * math.sin(startAngle + sweepAngle);
    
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

    // Draw needle based on which level the price falls in (ABOVE border)
    // Find which level contains the current price (in original order)
    int originalLevelIndex = 0;
    double progressInLevel = 0.0;
    
    for (int i = 0; i < levels.length; i++) {
      final PriceLevel level = levels[i];
      if (currentPrice >= level.minPrice && currentPrice <= level.maxPrice) {
        originalLevelIndex = i;
        // Calculate progress within this specific level (0.0 to 1.0)
        final double range = level.maxPrice - level.minPrice;
        progressInLevel = (currentPrice - level.minPrice) / range;
        
        // Debug output
        debugPrint('🎯 Needle Debug:');
        debugPrint('  Price: $currentPrice');
        debugPrint('  Level: ${level.name} (original index: $i)');
        debugPrint('  Range: ${level.minPrice} - ${level.maxPrice}');
        debugPrint('  Progress in level: ${(progressInLevel * 100).toStringAsFixed(1)}%');
        break;
      }
    }
    
    // Since we draw arcs in REVERSED order (dark red on right),
    // we need to reverse the index for needle calculation
    final int reversedIndex = levels.length - 1 - originalLevelIndex;
    
    // Calculate needle angle based on reversed index
    final double needleAngle = startAngle + 
                              (reversedIndex * arcPerLevel) + 
                              (arcPerLevel * progressInLevel);
    
    final double needleAngleDegrees = needleAngle * 180 / math.pi;
    debugPrint('  Reversed index: $reversedIndex');
    debugPrint('  Needle angle: ${needleAngleDegrees.toStringAsFixed(1)}°');

    // Draw needle (clean black, no shadow)
    final double needleLength = radius + 5;
    final double needleEndX = centerX + needleLength * math.cos(needleAngle);
    final double needleEndY = centerY + needleLength * math.sin(needleAngle);

    final Paint needlePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 // Thicker for better visibility
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(centerX, centerY),
      Offset(needleEndX, needleEndY),
      needlePaint,
    );

    // Center circle (larger, with border)
    final Paint centerBorderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 10, centerBorderPaint);

    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 6, centerPaint);
  }

  Color _hexToColor(String hexCode) {
    final String hex = hexCode.replaceAll("#", "");
    return Color(int.parse("FF$hex", radix: 16));
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.currentPrice != currentPrice ||
      oldDelegate.levels != levels;
}

