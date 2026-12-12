import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Illustrated garden scene. No additional Flutter packages are required.
/// Growth is interpreted as points earned per subject; each 60 points
/// advances the illustration by one stage, up to stage 3.
class FlourishGardenScene extends StatefulWidget {
  final Map<String, int> growth;
  final List<String> decorations;
  final ValueChanged<String>? onPlantTap;

  const FlourishGardenScene({
    super.key,
    required this.growth,
    required this.decorations,
    this.onPlantTap,
  });

  @override
  State<FlourishGardenScene> createState() => _FlourishGardenSceneState();
}

class _FlourishGardenSceneState extends State<FlourishGardenScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breeze;

  @override
  void initState() {
    super.initState();
    _breeze = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breeze.dispose();
    super.dispose();
  }

  int _stage(String subject) =>
      ((widget.growth[subject] ?? 0) ~/ 60).clamp(0, 3).toInt();

  Widget _plant(String subject, double x, double y, double size, double sway) {
    final slug = subject == 'Computer Science'
        ? 'computer_science'
        : subject.toLowerCase();
    return Positioned(
      left: x,
      top: y,
      width: size,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onPlantTap?.call(subject),
        child: Transform.rotate(
          alignment: Alignment.bottomCenter,
          angle: sway * 0.014,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/garden/${slug}_stage_${_stage(subject)}.png',
                width: size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              Transform.translate(
                offset: const Offset(0, -14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9ED).withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD9C8A6)),
                    boxShadow: const [BoxShadow(
                      color: Color(0x33968C70), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Text(
                    subject == 'Computer Science' ? 'Computer Science' : subject,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10.5, fontWeight: FontWeight.w700,
                      color: Color(0xFF586A4E),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 900 / 1050,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final scale = w / 900;
          return AnimatedBuilder(
            animation: _breeze,
            builder: (context, _) {
              final sway = math.sin(_breeze.value * math.pi * 2);
              return Stack(children: [
                Positioned.fill(child: Image.asset('assets/images/storybook/garden_world.jpg', fit: BoxFit.cover)),
                // Foreground illustrated plants; tap each to see growth details.
                _plant('Physics', 275 * scale, 360 * scale, 275 * scale, sway),
                _plant('Mathematics', 560 * scale, 485 * scale, 250 * scale, -sway),
                _plant('Computer Science', 175 * scale, 675 * scale, 260 * scale, sway * .7),
                if (widget.decorations.contains('Butterfly'))
                  Positioned(
                    left: (550 + sway * 22) * scale,
                    top: (345 - sway * 14) * scale,
                    child: Icon(Icons.flutter_dash_outlined, color: const Color(0xFFB8A3CC), size: 31 * scale),
                  ),
                if (widget.decorations.contains('Garden bench'))
                  Positioned(
                    left: 630 * scale, top: 790 * scale,
                    child: Icon(Icons.chair_outlined, color: const Color(0xFF9D8D7A), size: 48 * scale),
                  ),
                if (widget.decorations.contains('Lanterns'))
                  Positioned(
                    left: 780 * scale, top: 590 * scale,
                    child: Icon(Icons.light_outlined, color: const Color(0xFFD7B078), size: 44 * scale),
                  ),
                if (widget.decorations.contains('Little pond'))
                  Positioned(
                    left: 60 * scale, top: 800 * scale,
                    child: Icon(Icons.water_outlined, color: const Color(0xFF8ABBC7), size: 28 * scale),
                  ),
              ]);
            },
          );
        }),
      ),
    );
  }
}


/// Flat pastel garden background drawn in Flutter; no realistic textures.
class _GardenBackdrop extends CustomPainter {
  const _GardenBackdrop();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEAF4EF));
    canvas.drawCircle(Offset(w * .82, h * .13), w * .085, Paint()..color = const Color(0xFFFFE7B9));
    canvas.drawOval(Rect.fromLTWH(-w * .22, h * .32, w * 1.0, h * .55), Paint()..color = const Color(0xFFD2E8D4));
    canvas.drawOval(Rect.fromLTWH(w * .35, h * .30, w * 1.0, h * .60), Paint()..color = const Color(0xFFC1DDC8));
    canvas.drawRect(Rect.fromLTWH(0, h * .75, w, h * .25), Paint()..color = const Color(0xFFB9D7B8));
    final leaf = Paint()..color = const Color(0xFF91BDA0);
    final pink = Paint()..color = const Color(0xFFF2BFD0);
    final cream = Paint()..color = const Color(0xFFFFE9B7);
    for (final point in [
      Offset(w * .10, h * .46), Offset(w * .83, h * .42),
      Offset(w * .10, h * .77), Offset(w * .85, h * .82),
      Offset(w * .47, h * .89),
    ]) {
      canvas.drawOval(Rect.fromCenter(center: point.translate(0, 13), width: 13, height: 21), leaf);
      for (var i = 0; i < 5; i++) {
        final angle = i * math.pi * 2 / 5;
        canvas.drawCircle(Offset(point.dx + 9 * math.cos(angle), point.dy + 9 * math.sin(angle)), 7, pink);
      }
      canvas.drawCircle(point, 5, cream);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
