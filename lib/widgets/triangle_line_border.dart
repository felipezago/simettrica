import 'package:flutter/material.dart';

enum TriangleDirection { up, down, left, right }

class TriangleLineBorder extends CustomPainter {
  final Color color;
  final TriangleDirection direction;

  TriangleLineBorder({required this.color, required this.direction});

  Path drawPathDown(double x, double y) => Path()
    ..moveTo(x * 0.05, y * 0.1)
    ..quadraticBezierTo(x / 2, -x * 0.10, x * 0.95, y * 0.1)
    //borda direita
    ..quadraticBezierTo(x, y * 0.12, x * 0.95, y * 0.2)
    ..lineTo(x * 0.5 + (x * 0.1), y * 0.9)
    //borda inferior
    ..quadraticBezierTo(x * 0.5, y * 1.15, x * 0.40, y * 0.9)
    ..lineTo(x * 0.05, y * 0.2)
    //borda esquerda
    ..quadraticBezierTo(0, y * 0.12, x * 0.05, y * 0.1)
    ..close();

  Path drawPathUp(double x, double y) => Path()
    ..moveTo(x * 0.05, y * 0.9)
    ..quadraticBezierTo(x / 2, y * 1.1, x * 0.95, y * 0.9)
    //borda direita
    ..quadraticBezierTo(x, y * 0.88, x * 1, y * 0.8)
    ..lineTo(x * 0.5 + (x * 0.1), y * 0.1)
    //borda superior
    ..quadraticBezierTo(x * 0.5, y * -0.2, x * 0.40, y * 0.1)
    ..lineTo(x * 0.05, y * 0.8)
    //borda esquerda
    ..quadraticBezierTo(0, y * 0.88, x * 0.05, y * 0.9)
    ..close();

  Path drawPathLeft(double x, double y) => Path()
    ..moveTo(x * 0.9, y * 0.05)
    ..quadraticBezierTo(x * 1.1, y / 2, x * 0.9, y * 0.95)
    // borda inferior
    ..quadraticBezierTo(x * 0.88, y, x * 0.8, y * 1)
    ..lineTo(x * 0.1, y * 0.5 + (y * 0.1))
    // borda esquerda
    ..quadraticBezierTo(x * -0.2, y * 0.5, x * 0.1, y * 0.40)
    ..lineTo(x * 0.8, y * 0.05)
    // borda superior
    ..quadraticBezierTo(x * 0.88, 0, x * 0.9, y * 0.05)
    ..close();

  Path drawPathRight(double x, double y) => Path()
    ..moveTo(x * 0.1, y * 0.05)
    ..quadraticBezierTo(x * -0.1, y / 2, x * 0.1, y * 0.95)
    // borda inferior
    ..quadraticBezierTo(x * 0.12, y, x * 0.2, y * 1)
    ..lineTo(x * 0.9, y * 0.5 + (y * 0.1))
    // borda direita
    ..quadraticBezierTo(x * 1.2, y * 0.5, x * 0.9, y * 0.40)
    ..lineTo(x * 0.2, y * 0.05)
    // borda superior
    ..quadraticBezierTo(x * 0.12, 0, x * 0.1, y * 0.05)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Path path = Path();

    if (direction == TriangleDirection.up) {
      path = drawPathUp(size.width, size.height);
    } else if (direction == TriangleDirection.down) {
      path = drawPathDown(size.width, size.height);
    } else if (direction == TriangleDirection.left) {
      path = drawPathLeft(size.width, size.height);
    } else if (direction == TriangleDirection.right) {
      path = drawPathRight(size.width, size.height);
    }

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
