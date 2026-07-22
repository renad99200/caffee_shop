// drip_clipper.dart
import 'package:flutter/material.dart';

class DripClipper extends CustomClipper<Path> {
  final double progress;
  const DripClipper(this.progress);

  @override
  Path getClip(Size size) {
    final path = Path();
    final height = size.height * progress;
    const dripCount = 5;
    final dripWidth = size.width / dripCount;

    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, height);

    for (int i = dripCount; i >= 0; i--) {
      final dripHeight = height + (i % 2 == 0 ? 60.0 : 30.0);
      if (i == dripCount) path.lineTo(i * dripWidth, height);
      final controlX = (i * dripWidth) - dripWidth / 2;
      path.quadraticBezierTo(
        controlX + dripWidth * 0.75,
        dripHeight,
        controlX,
        height,
      );
    }

    path.lineTo(0, height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(DripClipper oldClipper) => oldClipper.progress != progress;
}