import "dart:math" as math;

import "package:depotcamp/home/domain/entities/price_gauge.dart";
import "package:depotcamp/home/domain/entities/price_level.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

/// Animated price gauge widget that displays a half-circle gauge with:
/// - Colored zones based on price levels (decorative, equally distributed)
/// - A needle that points to the current price position
/// - minPrice and maxPrice labels below the arc endpoints
class PriceGaugeWidget extends StatefulWidget {
  final double currentPrice;
  final PriceGauge priceGauge;

  const PriceGaugeWidget({
    required this.currentPrice,
    required this.priceGauge,
    super.key,
  });

  @override
  State<PriceGaugeWidget> createState() => _PriceGaugeWidgetState();
}

class _PriceGaugeWidgetState extends State<PriceGaugeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _needleAnimation;
  late double _previousAngle;

  @override
  void initState() {
    super.initState();
    
    // Initialize _previousAngle to the actual calculated angle
    // This prevents the "flick to zero" bug on first interaction
    _previousAngle = _calculateNeedleAngle();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    // Initialize animation with the same begin/end value (no initial animation)
    // The needle will immediately show at the correct position
    _needleAnimation = AlwaysStoppedAnimation<double>(_previousAngle);
  }

  @override
  void didUpdateWidget(PriceGaugeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPrice != widget.currentPrice ||
        oldWidget.priceGauge.minPrice != widget.priceGauge.minPrice ||
        oldWidget.priceGauge.maxPrice != widget.priceGauge.maxPrice) {
      _animateNeedle();
    }
  }

  void _animateNeedle() {
    final double newAngle = _calculateNeedleAngle();
    _needleAnimation = Tween<double>(
      begin: _previousAngle,
      end: newAngle,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _previousAngle = newAngle;
    _animationController
      ..reset()
      ..forward();
  }

  /// Calculate needle angle based on currentPrice relative to minPrice/maxPrice
  double _calculateNeedleAngle() {
    const double startAngle = math.pi; // Start at left (180°)
    const double sweepAngle = math.pi; // Sweep 180° to right

    final double minPrice = widget.priceGauge.minPrice;
    final double maxPrice = widget.priceGauge.maxPrice;
    final double currentPrice = widget.currentPrice;

    // Handle edge case where minPrice equals maxPrice
    if (maxPrice <= minPrice) {
      return startAngle + sweepAngle / 2; // Point to middle
    }

    // Clamp the price to the valid range
    final double clampedPrice = currentPrice.clamp(minPrice, maxPrice);

    // Calculate progress from 0 to 1
    final double progress = (clampedPrice - minPrice) / (maxPrice - minPrice);

    // Calculate the needle angle
    return startAngle + (sweepAngle * progress);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sort levels by order
    final List<PriceLevel> sortedLevels = List<PriceLevel>.from(
      widget.priceGauge.levels,
    )..sort((PriceLevel a, PriceLevel b) => a.order.compareTo(b.order));

    return SizedBox(
      width: 300.w,
      height: 220.h, // Increased height to accommodate labels
      child: AnimatedBuilder(
        animation: _needleAnimation,
        builder: (BuildContext context, Widget? child) => CustomPaint(
          painter: _GaugePainter(
            levels: sortedLevels,
            needleAngle: _needleAnimation.value,
            minPrice: widget.priceGauge.minPrice,
            maxPrice: widget.priceGauge.maxPrice,
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final List<PriceLevel> levels;
  final double needleAngle;
  final double minPrice;
  final double maxPrice;

  _GaugePainter({
    required this.levels,
    required this.needleAngle,
    required this.minPrice,
    required this.maxPrice,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height - 50; // Leave space for labels
    final double radius = size.width / 2 - 40;

    // Draw gauge arcs (6 levels, equally distributed)
    const double startAngle = math.pi; // Start at left (180°)
    const double sweepAngle = math.pi; // Sweep 180° to right

    final int levelCount = levels.isNotEmpty ? levels.length : 6;
    final double arcPerLevel = sweepAngle / levelCount;

    // Gray perimeter dimensions
    const double arcThickness = 33.0;
    const double borderThickness = 12.0;
    final double innerRadius = radius - (arcThickness / 5) - borderThickness;
    final double outerRadius = radius + (arcThickness / 2) + borderThickness;

    // Bottom base dimensions
    const double baseHeight = 14.0;
    const double bottomCornerRadius = 10.0;

    // Calculate key points
    final double leftOuterX = centerX - outerRadius;
    final double rightOuterX = centerX + outerRadius;
    final double leftInnerX = centerX - innerRadius;
    final double rightInnerX = centerX + innerRadius;
    final double baseY = centerY + baseHeight;

    final double capRadius = (outerRadius - innerRadius) / 2;

    // Draw unified gray perimeter
    final Path perimeterPath = Path();
    final Paint perimeterPaint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    perimeterPath
      ..moveTo(leftOuterX, centerY)
      ..arcTo(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: outerRadius),
        startAngle,
        sweepAngle,
        false,
      )
      ..arcTo(
        Rect.fromCircle(
          center: Offset(rightOuterX - capRadius, centerY),
          radius: capRadius,
        ),
        -math.pi / 2,
        math.pi / 2,
        false,
      )
      ..lineTo(rightOuterX, baseY - bottomCornerRadius)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(
            rightOuterX - bottomCornerRadius,
            baseY - bottomCornerRadius,
          ),
          radius: bottomCornerRadius,
        ),
        0,
        math.pi / 2,
        false,
      )
      ..lineTo(leftOuterX + bottomCornerRadius, baseY)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(
            leftOuterX + bottomCornerRadius,
            baseY - bottomCornerRadius,
          ),
          radius: bottomCornerRadius,
        ),
        math.pi / 2,
        math.pi / 2,
        false,
      )
      ..lineTo(leftOuterX, centerY)
      ..close();

    // Inner cutout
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

    // Combine paths
    final Path finalPath = Path.combine(
      PathOperation.difference,
      perimeterPath,
      innerCutout,
    );

    canvas.drawPath(finalPath, perimeterPaint);

    // Draw colored arcs (equally distributed)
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

    // Draw minPrice and maxPrice labels below the arc endpoints
    _drawPriceLabels(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      outerRadius: outerRadius,
      baseY: baseY,
    );

    // Draw needle
    _drawNeedle(
      canvas: canvas,
      centerX: centerX,
      centerY: centerY,
      radius: radius,
    );
  }

  /// Draw minPrice and maxPrice labels below the arc endpoints
  void _drawPriceLabels({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double outerRadius,
    required double baseY,
  }) {
    const TextStyle labelStyle = TextStyle(
      color: Color(0xFF666666),
      fontSize: 13.0,
      fontFamily: "Poppins",
      fontWeight: FontWeight.w600,
    );

    // Format price with euro sign
    String formatPrice(double price) {
      if (price >= 1000000) {
        return "${(price / 1000000).toStringAsFixed(1)}M€";
      } else if (price >= 1000) {
        return "${(price / 1000).toStringAsFixed(0)}K€";
      }
      return "${price.toStringAsFixed(0)}€";
    }

    // Min price label (left side)
    final TextPainter minPricePainter = TextPainter(
      text: TextSpan(text: formatPrice(minPrice), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final double minPriceX = centerX - outerRadius;
    final double labelY = baseY + 8; // Below the base

    minPricePainter.paint(
      canvas,
      Offset(minPriceX - minPricePainter.width / 2, labelY),
    );

    // Max price label (right side)
    final TextPainter maxPricePainter = TextPainter(
      text: TextSpan(text: formatPrice(maxPrice), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final double maxPriceX = centerX + outerRadius;

    maxPricePainter.paint(
      canvas,
      Offset(maxPriceX - maxPricePainter.width / 2, labelY),
    );
  }

  /// Draw the needle at the calculated angle
  void _drawNeedle({
    required Canvas canvas,
    required double centerX,
    required double centerY,
    required double radius,
  }) {
    // Needle pivot point offset
    const double needlePivotOffsetX = 0.0;
    const double needlePivotOffsetY = 4.0;

    final double pivotX = centerX + needlePivotOffsetX;
    final double pivotY = centerY + needlePivotOffsetY;

    // Draw custom needle shape
    final double needleLength = radius + 8;
    const double needleBaseWidth = 22.0;
    const double needleTipWidth = 4.0;

    final Path needlePath = Path();

    final double perpAngle = needleAngle + (math.pi / 2);

    // Base points
    final double baseLeftX =
        pivotX + (needleBaseWidth / 2) * math.cos(perpAngle);
    final double baseLeftY =
        pivotY + (needleBaseWidth / 2) * math.sin(perpAngle);
    final double baseRightX =
        pivotX - (needleBaseWidth / 2) * math.cos(perpAngle);
    final double baseRightY =
        pivotY - (needleBaseWidth / 2) * math.sin(perpAngle);

    // Tip points
    final double tipLeftX = pivotX +
        needleLength * math.cos(needleAngle) +
        (needleTipWidth / 2) * math.cos(perpAngle);
    final double tipLeftY = pivotY +
        needleLength * math.sin(needleAngle) +
        (needleTipWidth / 2) * math.sin(perpAngle);
    final double tipRightX = pivotX +
        needleLength * math.cos(needleAngle) -
        (needleTipWidth / 2) * math.cos(perpAngle);
    final double tipRightY = pivotY +
        needleLength * math.sin(needleAngle) -
        (needleTipWidth / 2) * math.sin(perpAngle);

    // Control points for curved sides
    const double curvePosition = 0.6;
    final double controlLeftX = pivotX +
        (needleLength * curvePosition) * math.cos(needleAngle) +
        (needleBaseWidth * 0.25) * math.cos(perpAngle);
    final double controlLeftY = pivotY +
        (needleLength * curvePosition) * math.sin(needleAngle) +
        (needleBaseWidth * 0.25) * math.sin(perpAngle);
    final double controlRightX = pivotX +
        (needleLength * curvePosition) * math.cos(needleAngle) -
        (needleBaseWidth * 0.25) * math.cos(perpAngle);
    final double controlRightY = pivotY +
        (needleLength * curvePosition) * math.sin(needleAngle) -
        (needleBaseWidth * 0.25) * math.sin(perpAngle);

    // Create needle shape
    needlePath
      ..moveTo(baseLeftX, baseLeftY)
      ..quadraticBezierTo(controlLeftX, controlLeftY, tipLeftX, tipLeftY)
      ..lineTo(tipRightX + 1, tipRightY + 1)
      ..quadraticBezierTo(controlRightX, controlRightY, baseRightX, baseRightY)
      ..close();

    // Draw needle
    final Paint needlePaint = Paint()
      ..color = const Color(0xFF3D3D3D)
      ..style = PaintingStyle.fill;

    canvas.drawPath(needlePath, needlePaint);

    // Center circle
    const double outerCircleRadius = 14.0;
    const double innerCircleRadius = 8.0;

    final Paint centerBorderPaint = Paint()
      ..color = const Color(0xFF3D3D3D)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(pivotX, pivotY),
      outerCircleRadius,
      centerBorderPaint,
    );

    final Paint centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(pivotX, pivotY), innerCircleRadius, centerPaint);
  }

  Color _hexToColor(String hexCode) {
    final String hex = hexCode.replaceAll("#", "");
    return Color(int.parse("FF$hex", radix: 16));
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.needleAngle != needleAngle ||
      oldDelegate.levels != levels ||
      oldDelegate.minPrice != minPrice ||
      oldDelegate.maxPrice != maxPrice;
}
