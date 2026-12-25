import 'package:flutter/material.dart';

/// Minh hoạ trong thẻ tiến độ của bản mẫu v1.2.
class DashboardArt extends CustomPainter {
  const DashboardArt();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 350, size.height / 153);
    const bounds = Rect.fromLTWH(0, 0, 350, 153);
    canvas.drawRect(
        bounds,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment(1, .36),
            colors: [Color(0xFF203FC4), Color(0xFF3369EB), Color(0xFF79C4FF)],
            stops: [0, .53, 1],
          ).createShader(bounds));
    const sun = Offset(278, 73);
    for (final radius in [75.0, 55.0, 40.0]) {
      canvas.drawCircle(sun, radius, Paint()..color = const Color(0x18FFFFFF));
    }
    canvas.drawCircle(
        sun,
        30,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF2B5), Color(0xFFFFA652)],
          ).createShader(Rect.fromCircle(center: sun, radius: 30)));
    canvas.drawPath(
        Path()
          ..moveTo(191, 82)
          ..quadraticBezierTo(194, 76, 206, 77)
          ..quadraticBezierTo(212, 61, 223, 69)
          ..quadraticBezierTo(227, 71, 228, 75)
          ..quadraticBezierTo(241, 74, 244, 82)
          ..close()
          ..moveTo(307, 41)
          ..quadraticBezierTo(310, 36, 318, 37)
          ..quadraticBezierTo(327, 23, 335, 35)
          ..quadraticBezierTo(341, 33, 347, 41)
          ..close(),
        Paint()..color = const Color(0x8CFFFFFF));
    canvas.drawPath(
        Path()
          ..moveTo(157, 125)
          ..lineTo(219, 91)
          ..lineTo(246, 102)
          ..lineTo(277, 84)
          ..lineTo(296, 90)
          ..lineTo(323, 72)
          ..lineTo(350, 76)
          ..lineTo(350, 153)
          ..lineTo(157, 153)
          ..close(),
        Paint()..color = const Color(0xFFA9D8FF));
    canvas.drawPath(
        Path()
          ..moveTo(121, 145)
          ..lineTo(183, 113)
          ..lineTo(214, 109)
          ..lineTo(251, 95)
          ..lineTo(273, 108)
          ..lineTo(298, 100)
          ..lineTo(350, 79)
          ..lineTo(350, 153)
          ..lineTo(120, 153),
        Paint()..color = const Color(0xFF5487F3));
    canvas.drawPath(
        Path()
          ..moveTo(54, 153)
          ..quadraticBezierTo(162, 128, 190, 129)
          ..quadraticBezierTo(218, 130, 274, 115)
          ..quadraticBezierTo(313, 98, 350, 108)
          ..lineTo(350, 153)
          ..close(),
        Paint()..color = const Color(0xFF164DCE));
    canvas.drawPath(
        Path()
          ..moveTo(130, 153)
          ..quadraticBezierTo(195, 144, 242, 133)
          ..quadraticBezierTo(289, 122, 350, 94)
          ..lineTo(350, 153)
          ..close(),
        Paint()..color = const Color(0xFF1335A9));
    canvas.drawPath(
        Path()
          ..moveTo(213, 41)
          ..quadraticBezierTo(219, 40, 222, 45)
          ..quadraticBezierTo(225, 39, 231, 38)
          ..moveTo(229, 29)
          ..quadraticBezierTo(234, 28, 236, 32)
          ..quadraticBezierTo(239, 27, 243, 27)
          ..moveTo(307, 57)
          ..quadraticBezierTo(311, 56, 313, 60)
          ..quadraticBezierTo(315, 56, 319, 55),
        Paint()
          ..color = const Color(0xD9FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        Path()
          ..moveTo(250, 153)
          ..quadraticBezierTo(243, 145, 276, 138)
          ..quadraticBezierTo(309, 131, 276, 126)
          ..quadraticBezierTo(257, 120, 292, 115)
          ..quadraticBezierTo(266, 120, 285, 125)
          ..quadraticBezierTo(303, 131, 278, 139)
          ..quadraticBezierTo(253, 147, 267, 153)
          ..close(),
        Paint()..color = const Color(0xFF90CAFF));
  }

  @override
  bool shouldRepaint(DashboardArt oldDelegate) => false;
}
