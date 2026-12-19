import 'dart:math' as math;

import 'package:flutter/material.dart';

class WeightChartPainter extends CustomPainter {
  final List<double> data;
  final double? crosshairX;
  final double visibleHours;
  final double scrollOffset;

  WeightChartPainter({
    required this.data,
    this.crosshairX,
    required this.visibleHours,
    required this.scrollOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    double minVal = data.reduce(math.min);
    double maxVal = data.reduce(math.max);

    if (maxVal - minVal < 0.2) {
      minVal -= 0.5;
      maxVal += 0.5;
    } else {
      minVal -= 0.1;
      maxVal += 0.1;
    }

    final double chartHeight = size.height - 25;

    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;

    canvas.drawLine(const Offset(0, 0), Offset(size.width, 0), gridPaint);
    canvas.drawLine(
      Offset(0, chartHeight / 2),
      Offset(size.width, chartHeight / 2),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      gridPaint,
    );

    void drawText(
      String text,
      double x,
      double y, {
      bool alignRight = false,
      bool alignCenter = false,
    }) {
      final textSpan = TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      double dx = x;
      if (alignRight) {
        dx = x - textPainter.width;
      } else if (alignCenter)
        dx = x - (textPainter.width / 2);

      textPainter.paint(canvas, Offset(dx, y));
    }

    drawText('${maxVal.toStringAsFixed(1)} kg', 4, 2);
    drawText('${minVal.toStringAsFixed(1)} kg', 4, chartHeight - 14);

    final linePaint = Paint()
      ..color = const Color(0xFFD97706)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFF59E0B).withValues(alpha: 0.35),
          const Color(0xFFF59E0B).withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight))
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();
    final stepX = data.length > 1 ? size.width / (data.length - 1) : size.width;

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final normalizedY = (data[i] - minVal) / (maxVal - minVal);
      final y = chartHeight - (normalizedY * (chartHeight - 10)) - 5;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, chartHeight);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, chartHeight);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);

    final lastX = size.width;
    final lastNormalizedY = (data.last - minVal) / (maxVal - minVal);
    final lastY = chartHeight - (lastNormalizedY * (chartHeight - 10)) - 5;
    canvas.drawCircle(
      Offset(lastX, lastY),
      4.5,
      Paint()..color = const Color(0xFFB45309),
    );

    // DYNAMIC X-AXIS
    double rightHour = scrollOffset;
    double leftHour = scrollOffset + visibleHours;

    double interval = visibleHours <= 12 ? 3 : (visibleHours <= 24 ? 6 : 12);

    int firstTick = (rightHour / interval).ceil() * interval.toInt();
    for (int h = firstTick; h <= leftHour; h += interval.toInt()) {
      double x = size.width * (1.0 - (h - rightHour) / visibleHours);
      String label = h == 0 ? 'Τώρα' : '-${h}h';

      bool isRightEdge = h == 0;
      bool alignCenter = !isRightEdge;
      drawText(
        label,
        x,
        chartHeight + 8,
        alignRight: isRightEdge,
        alignCenter: alignCenter,
      );
    }

    if (crosshairX != null &&
        crosshairX! >= 0 &&
        crosshairX! <= size.width &&
        data.length > 1) {
      int index = (crosshairX! / stepX).round().clamp(0, data.length - 1);
      double snappedX = index * stepX;
      double val = data[index];
      double normalizedY = (val - minVal) / (maxVal - minVal);
      double snappedY = chartHeight - (normalizedY * (chartHeight - 10)) - 5;

      double pointHour = leftHour - (index / (data.length - 1)) * visibleHours;
      String timeLabel = pointHour <= 0.1
          ? 'Τώρα'
          : '-${pointHour.toStringAsFixed(1)}h';

      canvas.drawLine(
        Offset(snappedX, 0),
        Offset(snappedX, chartHeight),
        Paint()
          ..color = const Color(0xFF64748B)
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(
        Offset(snappedX, snappedY),
        6,
        Paint()..color = const Color(0xFF2563EB),
      );

      final tipTp = TextPainter(
        text: TextSpan(
          text: '${val.toStringAsFixed(1)} kg\n$timeLabel',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      double boxX = snappedX - (tipTp.width / 2) - 6;
      if (boxX < 0) boxX = 0;
      if (boxX + tipTp.width + 12 > size.width)
        boxX = size.width - tipTp.width - 12;

      canvas.drawRect(
        Rect.fromLTWH(boxX, snappedY - 38, tipTp.width + 12, tipTp.height + 8),
        Paint()..color = Colors.black87,
      );
      tipTp.paint(canvas, Offset(boxX + 6, snappedY - 34));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// WINDSOCK PAINTER
