import 'package:flutter/material.dart';

class SunProfilePortrait extends StatelessWidget {
  const SunProfilePortrait({super.key});

  @override
  Widget build(BuildContext context) => Stack(children: [
        ClipOval(
            child: CustomPaint(
                size: const Size.square(43),
                painter: const _PortraitPainter())),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF0CB989),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              )),
        ),
      ]);
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 64);
    canvas.drawColor(const Color(0xFFFFDFA5), BlendMode.src);
    canvas.drawPath(
        Path()
          ..moveTo(12, 53)
          ..quadraticBezierTo(6, 5, 32, 6)
          ..quadraticBezierTo(57, 6, 52, 53)
          ..close(),
        Paint()..color = const Color(0xFF222741));
    canvas.drawPath(
        Path()
          ..moveTo(4, 67)
          ..quadraticBezierTo(7, 48, 32, 48)
          ..quadraticBezierTo(57, 48, 60, 67)
          ..close(),
        Paint()..color = const Color(0xFF3B64CE));
    canvas.drawPath(
        Path()
          ..moveTo(25, 40)
          ..lineTo(39, 40)
          ..lineTo(39, 51)
          ..quadraticBezierTo(33, 61, 25, 51)
          ..close(),
        Paint()..color = const Color(0xFFFFBC8E));
    canvas.drawPath(
        Path()
          ..moveTo(17, 26)
          ..quadraticBezierTo(28, 24, 33, 14)
          ..quadraticBezierTo(37, 24, 47, 26)
          ..lineTo(47, 33)
          ..quadraticBezierTo(46, 46, 32, 47)
          ..quadraticBezierTo(17, 46, 17, 26),
        Paint()..color = const Color(0xFFFFD0A7));
    final eyes = Paint()
      ..color = const Color(0xFF322237)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(26, 31), const Offset(26, 32), eyes);
    canvas.drawLine(const Offset(38, 31), const Offset(38, 32), eyes);
    canvas.drawPath(
        Path()
          ..moveTo(29, 39)
          ..quadraticBezierTo(32, 42, 35, 39),
        Paint()
          ..color = const Color(0xFFBB5851)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        Path()
          ..moveTo(25, 47)
          ..lineTo(20, 50)
          ..lineTo(26, 59)
          ..lineTo(32, 54)
          ..lineTo(38, 59)
          ..lineTo(44, 50)
          ..lineTo(39, 47)
          ..lineTo(32, 54)
          ..close(),
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PortraitPainter oldDelegate) => false;
}
