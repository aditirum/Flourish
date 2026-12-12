
import 'package:flutter/material.dart';

class SubjectTree extends StatelessWidget {
  const SubjectTree({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      width: double.infinity,
      child: CustomPaint(
        painter: _SubjectTreePainter(),
      ),
    );
  }
}

class _SubjectTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 340;
    final sy = size.height / 260;

    canvas.save();
    canvas.scale(sx, sy);

    final groundPaint = Paint()
      ..color = const Color(0xFFC8E4C9);

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(170, 243),
        width: 290,
        height: 28,
      ),
      groundPaint,
    );

    final trunkPaint = Paint()
      ..color = const Color(0xFFA88A76)
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final branches = Path()
      ..moveTo(170, 232)
      ..quadraticBezierTo(165, 175, 170, 115)
      ..moveTo(170, 180)
      ..quadraticBezierTo(125, 140, 91, 103)
      ..moveTo(170, 158)
      ..quadraticBezierTo(210, 128, 247, 93)
      ..moveTo(169, 140)
      ..quadraticBezierTo(158, 112, 167, 72);

    canvas.drawPath(branches, trunkPaint);

    void drawCanopy(
      Offset center,
      double width,
      double height,
      Color color,
    ) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: width,
          height: height,
        ),
        Paint()..color = color,
      );
    }

    drawCanopy(
      const Offset(91, 103),
      94,
      70,
      const Color(0xFFF8DCE6),
    );

    drawCanopy(
      const Offset(247, 93),
      92,
      74,
      const Color(0xFFDCD0F3),
    );

    drawCanopy(
      const Offset(167, 70),
      88,
      72,
      const Color(0xFFFFF0BD),
    );

    drawCanopy(
      const Offset(169, 152),
      76,
      56,
      const Color(0xFFD0EAD8),
    );

    void drawFlower(Offset center, Color color) {
      final petals = Paint()..color = color;

      for (int i = 0; i < 5; i++) {
        final angle = i * 1.2566370614;
        final dx = 8 * _cos(angle);
        final dy = 8 * _sin(angle);

        canvas.drawCircle(
          Offset(center.dx + dx, center.dy + dy),
          5,
          petals,
        );
      }

      canvas.drawCircle(
        center,
        4,
        Paint()..color = const Color(0xFFF0D57F),
      );
    }

    drawFlower(const Offset(42, 229), const Color(0xFFF8DCE6));
    drawFlower(const Offset(86, 242), const Color(0xFFDCD0F3));
    drawFlower(const Offset(257, 239), const Color(0xFFFFF0BD));
    drawFlower(const Offset(301, 228), const Color(0xFFF8DCE6));

    canvas.restore();
  }

  double _cos(double angle) {
    return _approxCos(angle);
  }

  double _sin(double angle) {
    return _approxSin(angle);
  }

  double _approxCos(double x) {
    return 1 - (x * x / 2) + (x * x * x * x / 24);
  }

  double _approxSin(double x) {
    return x - (x * x * x / 6) + (x * x * x * x * x / 120);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
