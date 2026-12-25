import 'package:flutter/material.dart';

enum SunGlyph { home, work, calendar, chat, more, bell, spark }

/// Nét biểu tượng lấy từ bản mẫu đã duyệt.
class SunIcon extends StatelessWidget {
  const SunIcon(this.glyph,
      {super.key, required this.color, this.size = 23, this.selected = false});
  final SunGlyph glyph;
  final Color color;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _SunIconPainter(glyph, color, selected),
      );
}

class _SunIconPainter extends CustomPainter {
  const _SunIconPainter(this.glyph, this.color, this.selected);
  final SunGlyph glyph;
  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final path = switch (glyph) {
      SunGlyph.home => Path()
        ..moveTo(3, 10)
        ..lineTo(12, 3)
        ..lineTo(21, 10)
        ..lineTo(21, 20)
        ..arcToPoint(const Offset(20, 21),
            radius: const Radius.elliptical(1, 1),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..lineTo(15, 21)
        ..lineTo(15, 14)
        ..lineTo(9, 14)
        ..lineTo(9, 21)
        ..lineTo(4, 21)
        ..arcToPoint(const Offset(3, 20),
            radius: const Radius.elliptical(1, 1),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..close(),
      SunGlyph.work => Path()
        ..moveTo(9, 5)
        ..lineTo(6, 5)
        ..arcToPoint(const Offset(4, 7),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: false)
        ..lineTo(4, 20)
        ..arcToPoint(const Offset(6, 22),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: false)
        ..lineTo(18, 22)
        ..arcToPoint(const Offset(20, 20),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: false)
        ..lineTo(20, 7)
        ..arcToPoint(const Offset(18, 5),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: false)
        ..lineTo(15, 5)
        ..moveTo(9, 3)
        ..lineTo(15, 3)
        ..lineTo(15, 7)
        ..lineTo(9, 7)
        ..close()
        ..moveTo(8.5, 14)
        ..lineTo(11, 16.5)
        ..lineTo(16, 11.5),
      SunGlyph.calendar => Path()
        ..moveTo(5, 5)
        ..lineTo(19, 5)
        ..arcToPoint(const Offset(21, 7),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..lineTo(21, 19)
        ..arcToPoint(const Offset(19, 21),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..lineTo(5, 21)
        ..arcToPoint(const Offset(3, 19),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..lineTo(3, 7)
        ..arcToPoint(const Offset(5, 5),
            radius: const Radius.elliptical(2, 2),
            rotation: 0,
            largeArc: false,
            clockwise: true)
        ..close()
        ..moveTo(8, 3)
        ..lineTo(8, 7)
        ..moveTo(16, 3)
        ..lineTo(16, 7)
        ..moveTo(3, 10)
        ..lineTo(21, 10)
        ..moveTo(8, 14)
        ..lineTo(9, 14)
        ..moveTo(12, 14)
        ..lineTo(13, 14)
        ..moveTo(16, 14)
        ..lineTo(16.2, 14)
        ..moveTo(8, 17)
        ..lineTo(9, 17)
        ..moveTo(12, 17)
        ..lineTo(13, 17),
      SunGlyph.chat => Path()
        ..moveTo(21, 11.5)
        ..cubicTo(21, 16.5, 17, 20, 12, 20)
        ..quadraticBezierTo(10, 20, 8, 19)
        ..lineTo(3, 21)
        ..lineTo(4.3, 16)
        ..cubicTo(-1, 6, 12, -1, 19, 6)
        ..quadraticBezierTo(21, 8, 21, 11.5)
        ..close()
        ..moveTo(8, 12)
        ..lineTo(8.2, 12)
        ..moveTo(12, 12)
        ..lineTo(12.2, 12)
        ..moveTo(16, 12)
        ..lineTo(16.2, 12),
      SunGlyph.more => Path()
        ..moveTo(4, 3)
        ..lineTo(10, 3)
        ..lineTo(10, 10)
        ..lineTo(3, 10)
        ..lineTo(3, 4)
        ..quadraticBezierTo(3, 3, 4, 3)
        ..close()
        ..moveTo(15, 3)
        ..lineTo(20, 3)
        ..quadraticBezierTo(21, 3, 21, 4)
        ..lineTo(21, 10)
        ..lineTo(14, 10)
        ..lineTo(14, 3)
        ..close()
        ..moveTo(3, 14)
        ..lineTo(10, 14)
        ..lineTo(10, 21)
        ..lineTo(4, 21)
        ..quadraticBezierTo(3, 21, 3, 20)
        ..close()
        ..moveTo(14, 14)
        ..lineTo(21, 14)
        ..lineTo(21, 20)
        ..quadraticBezierTo(21, 21, 20, 21)
        ..lineTo(14, 21)
        ..close(),
      SunGlyph.bell => Path()
        ..moveTo(5, 10)
        ..arcToPoint(const Offset(19, 10),
            radius: const Radius.elliptical(7, 7),
            rotation: 0,
            largeArc: true,
            clockwise: true)
        ..lineTo(19, 13)
        ..lineTo(21, 17)
        ..lineTo(3, 17)
        ..lineTo(5, 13)
        ..close()
        ..moveTo(10, 20)
        ..arcToPoint(const Offset(14, 20),
            radius: const Radius.elliptical(2.5, 2.5),
            rotation: 0,
            largeArc: false,
            clockwise: false),
      SunGlyph.spark => Path()
        ..moveTo(10, 3)
        ..cubicTo(10.6, 9, 12.8, 11.3, 18, 12)
        ..cubicTo(12.8, 12.8, 10.6, 15.2, 10, 21)
        ..cubicTo(9.3, 15.2, 7.2, 12.8, 2, 12)
        ..cubicTo(7.2, 11.3, 9.3, 9, 10, 3)
        ..close()
        ..moveTo(19, 2)
        ..lineTo(19, 8)
        ..moveTo(16, 5)
        ..lineTo(22, 5)
        ..moveTo(19, 17)
        ..lineTo(19, 21)
        ..moveTo(17, 19)
        ..lineTo(21, 19),
    };
    canvas.scale(size.width / 24);
    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2.25 : 1.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_SunIconPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.selected != selected;
}
