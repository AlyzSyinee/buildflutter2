import 'package:flutter/material.dart';
import 'theme.dart';

class NightLogo extends StatelessWidget {
  const NightLogo({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final Offset c = Offset(s.width / 2, s.height / 2);
    final double r = s.width / 2;

    final RRect tile = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(r * .56),
    );
    canvas.drawRRect(tile, Paint()..color = NightColors.surface);
    canvas.drawRRect(
      tile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * .014
        ..color = const Color(0x22FFFFFF),
    );

    final Offset moonCenter = c.translate(0, -r * .1);
    final double moonR = r * .5;
    canvas.drawCircle(
      moonCenter,
      moonR,
      Paint()
        ..shader = NightColors.redGradient.createShader(
          Rect.fromCircle(center: moonCenter, radius: moonR),
        ),
    );

    final Path cloak = Path()
      ..moveTo(c.dx - r * .52, c.dy + r * .64)
      ..quadraticBezierTo(c.dx - r * .36, c.dy + r * .04, c.dx, c.dy - r * .14)
      ..quadraticBezierTo(c.dx + r * .36, c.dy + r * .04, c.dx + r * .52, c.dy + r * .64)
      ..close();
    canvas.drawPath(cloak, Paint()..color = NightColors.bg);

    final Paint eye = Paint()..color = NightColors.redSoft;
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(-r * .08, r * .1), width: r * .11, height: r * .035),
      eye,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(r * .08, r * .1), width: r * .11, height: r * .035),
      eye,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
