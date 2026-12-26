import 'package:flutter/material.dart';

/// LED-style digits drawn in code, so no extra font is needed.
class SevenSegment extends StatelessWidget {
  const SevenSegment(this.text, {super.key, required this.height, required this.color});

  final String text;
  final double height;
  final Color color;

  static double _units(String text) =>
      text.split('').fold<double>(0, (w, c) => w + (':.'.contains(c) ? 60 : 128)) - 20;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(_units(text) * height / 184, height),
        painter: _Painter(text, color),
      );
}

class _Painter extends CustomPainter {
  _Painter(this.text, this.color);

  final String text;
  final Color color;

  static const _map = ['abcdef', 'bc', 'abged', 'abgcd', 'fgbc', 'afgcd', 'afgedc', 'abc', 'abcdefg', 'abcdfg'];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.scale(size.height / 184);
    canvas.translate(4, 2);

    void horizontal(double x, double y) => canvas.drawPath(
        Path()
          ..addPolygon([
            Offset(x + 6, y), Offset(x + 17, y - 11), Offset(x + 83, y - 11),
            Offset(x + 94, y), Offset(x + 83, y + 11), Offset(x + 17, y + 11),
          ], true),
        paint);
    void vertical(double x, double y) => canvas.drawPath(
        Path()
          ..addPolygon([
            Offset(x, y), Offset(x + 11, y + 11), Offset(x + 11, y + 68),
            Offset(x, y + 79), Offset(x - 11, y + 68), Offset(x - 11, y + 11),
          ], true),
        paint);

    var x = 0.0;
    for (final c in text.split('')) {
      if (c == ':' || c == '.') {
        for (final y in c == ':' ? const [45.0, 115.0] : const [156.0]) {
          canvas.drawRect(Rect.fromLTWH(x + 4, y, 24, 24), paint);
        }
        x += 60;
        continue;
      }
      final on = _map[int.parse(c)];
      if (on.contains('a')) horizontal(x, 11);
      if (on.contains('g')) horizontal(x, 90);
      if (on.contains('d')) horizontal(x, 169);
      if (on.contains('f')) vertical(x + 11, 12);
      if (on.contains('b')) vertical(x + 89, 12);
      if (on.contains('e')) vertical(x + 11, 91);
      if (on.contains('c')) vertical(x + 89, 91);
      x += 128;
    }
  }

  @override
  bool shouldRepaint(_Painter old) => old.text != text || old.color != color;
}
