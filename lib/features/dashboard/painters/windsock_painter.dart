import 'package:flutter/material.dart';

class WindsockPainter extends CustomPainter {
  final bool isAlert;
  WindsockPainter({this.isAlert = false});

  @override
  void paint(Canvas canvas, Size size) {
    final orange = Paint()
      ..color = (isAlert ? const Color(0xFFEA580C) : const Color(0xFFF97316))
      ..style = PaintingStyle.fill;
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = (isAlert ? const Color(0xFF9A3412) : const Color(0xFF94A3B8))
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(3, size.height * 0.15),
      line,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(3, size.height * 0.85),
      line,
    );

    void drawStripe(double x1, double x2, double h1, double h2, Paint p) {
      Path path = Path()
        ..moveTo(x1, (size.height - h1) / 2)
        ..lineTo(x2, (size.height - h2) / 2)
        ..lineTo(x2, (size.height + h2) / 2)
        ..lineTo(x1, (size.height + h1) / 2)
        ..close();
      canvas.drawPath(path, p);
    }

    drawStripe(3, 6, size.height * 0.9, size.height * 0.75, orange);
    drawStripe(6, 9, size.height * 0.75, size.height * 0.6, white);
    drawStripe(9, 12, size.height * 0.6, size.height * 0.45, orange);
    drawStripe(12, 15, size.height * 0.45, size.height * 0.3, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ==========================================
// 6. MAP TRACKING SCREEN (THEFT RECOVERY)
// ==========================================
