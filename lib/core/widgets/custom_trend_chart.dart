import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

class CustomTrendChart extends StatelessWidget {
  const CustomTrendChart({
    super.key,
    required this.counts,
    required this.selectedMonthIndex,
    this.lineColor = AppColors.moodHappy,
    this.height = 170.0,
  });

  final List<int> counts;
  final int selectedMonthIndex;
  final Color lineColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendChartPainter(
          counts: counts,
          selectedIndex: selectedMonthIndex,
          lineColor: lineColor,
        ),
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  _TrendChartPainter({
    required this.counts,
    required this.selectedIndex,
    required this.lineColor,
  });

  final List<int> counts;
  final int selectedIndex;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (counts.isEmpty) return;

    final double width = size.width;
    final double height = size.height;
    final int maxVal = max(counts.reduce(max), 1);

    // Compute point coordinates
    final int countLen = counts.length;
    double px(int i) => 30.0 + i * (width - 60.0) / (countLen > 1 ? (countLen - 1) : 1);
    double py(num v) => height - 25.0 - (v / maxVal) * (height - 60.0);

    // Find last point with data
    int lastDataIndex = 0;
    for (int i = 0; i < counts.length; i++) {
      if (counts[i] > 0) lastDataIndex = i;
    }

    final List<Offset> points = [];
    for (int i = 0; i <= lastDataIndex; i++) {
      points.add(Offset(px(i), py(counts[i])));
    }

    final double selX = px(selectedIndex.clamp(0, countLen - 1));
    final double selY = selectedIndex <= lastDataIndex
        ? py(counts[selectedIndex])
        : height - 25.0;

    // 1. Draw Selected Month background rounded pill
    final Paint pillPaint = Paint()
      ..color = const Color(0xFF16171B)
      ..style = PaintingStyle.fill;

    final RRect pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(selX, height / 2),
        width: 48,
        height: height - 20,
      ),
      const Radius.circular(24),
    );
    canvas.drawRRect(pillRect, pillPaint);

    // 2. Draw Average Dotted Baseline
    final double avg = counts.reduce((a, b) => a + b) / max(lastDataIndex + 1, 1);
    final double avgY = py(avg);
    final Paint dashPaint = Paint()
      ..color = AppColors.buttonDefault
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double dashWidth = 4.0;
    const double dashSpace = 5.0;
    double startX = 0;
    while (startX < width) {
      canvas.drawLine(
        Offset(startX, avgY),
        Offset(min(startX + dashWidth, width), avgY),
        dashPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // 3. Draw Trend Path
    if (points.isNotEmpty) {
      final Paint linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final Path path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 1; i < points.length; i++) {
        final p0 = points[i - 1];
        final p1 = points[i];
        final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
        final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
        path.cubicTo(
          controlPoint1.dx, controlPoint1.dy,
          controlPoint2.dx, controlPoint2.dy,
          p1.dx, p1.dy,
        );
      }

      canvas.drawPath(path, linePaint);
    }

    // 4. Draw Selected Indicator Dot
    final Paint dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(selX, selY), 8.0, dotPaint);

    // Subtle outer halo on dot
    final Paint glowPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(selX, selY), 12.0, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.counts != counts;
  }
}
