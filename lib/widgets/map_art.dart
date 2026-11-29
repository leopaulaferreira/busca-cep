import 'package:flutter/material.dart';

/// Vinheta cartográfica vetorial que acompanha a escala da tela.
class MapArt extends StatelessWidget {
  final double size;
  const MapArt(this.size, {super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MapPainter(),
        child: Center(
          child: Icon(
            Icons.location_on_rounded,
            size: size * .42,
            color: const Color(0xff2563eb),
          ),
        ),
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final bounds = const Rect.fromLTWH(0, 0, 100, 100);
    canvas.clipPath(Path()..addOval(bounds));
    final paint = Paint()..color = const Color(0xffdbeafe);
    canvas.drawRect(bounds, paint);
    canvas.drawOval(
      const Rect.fromLTWH(53, 8, 51, 33),
      paint..color = const Color(0xffb5e4ce),
    );
    final river = Path()
      ..moveTo(-8, 65)
      ..cubicTo(30, 84, 56, 31, 105, 51);
    canvas.drawPath(
      river,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = const Color(0xff96c9f5),
    );
    canvas.rotate(-.27);
    for (var i = -24; i < 140; i += 28) {
      canvas.drawLine(
        Offset(i.toDouble(), -20),
        Offset(i.toDouble(), 150),
        paint
          ..strokeWidth = 3
          ..color = Colors.white,
      );
      canvas.drawLine(
        Offset(-30, i.toDouble()),
        Offset(150, i.toDouble()),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter oldDelegate) => false;
}
