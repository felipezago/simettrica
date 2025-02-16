import 'package:flutter/material.dart';
import 'package:simettrica/features/symmetry/widgets/triangle_line_border.dart';

class ConnectedHorizontalLines extends StatefulWidget {
  final Color color;
  final double thickness;

  const ConnectedHorizontalLines({
    super.key,
    this.color = Colors.black,
    this.thickness = 2.0,
  });

  @override
  State<ConnectedHorizontalLines> createState() =>
      _ConnectedHorizontalLinesState();
}

class _ConnectedHorizontalLinesState extends State<ConnectedHorizontalLines> {
  double? topLinePosition;
  double? bottomLinePosition;
  double? centralLinePosition;
  Orientation? lastOrientation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const double minDistanceFromCenter = 25.0;

      double screenHeight = constraints.maxHeight;

      Orientation currentOrientation = MediaQuery.of(context).orientation;
      if (currentOrientation != lastOrientation) {
        centralLinePosition = screenHeight / 2;
        topLinePosition = centralLinePosition! - 50;
        bottomLinePosition = centralLinePosition! + 50;
        lastOrientation = currentOrientation;
      }

      return Stack(
        children: [
          Positioned(
            top: topLinePosition,
            left: 0,
            right: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  topLinePosition = (topLinePosition! + details.delta.dy)
                      .clamp(0.0, centralLinePosition! - minDistanceFromCenter);
                  double displacement = centralLinePosition! - topLinePosition!;
                  bottomLinePosition = centralLinePosition! + displacement;
                });
              },
              child: Row(
                children: [
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: widget.color,
                      direction: TriangleDirection.right,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: widget.thickness,
                      color: widget.color,
                    ),
                  ),
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: widget.color,
                      direction: TriangleDirection.left,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: centralLinePosition,
            left: 0,
            right: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  double newCentralPosition =
                      (centralLinePosition! + details.delta.dy).clamp(
                          minDistanceFromCenter,
                          screenHeight - minDistanceFromCenter);
                  double centralDelta = newCentralPosition - centralLinePosition!;
                  centralLinePosition = newCentralPosition;
                  topLinePosition = (topLinePosition! + centralDelta)
                      .clamp(0, screenHeight - 2);
                  bottomLinePosition = bottomLinePosition! + centralDelta;
                });
              },
              child: Row(
                children: [
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: Colors.red,
                      direction: TriangleDirection.right,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: widget.thickness,
                      color: Colors.red,
                    ),
                  ),
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: Colors.red,
                      direction: TriangleDirection.left,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: bottomLinePosition,
            left: 0,
            right: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  bottomLinePosition = (bottomLinePosition! + details.delta.dy)
                      .clamp(centralLinePosition! + minDistanceFromCenter,
                          screenHeight - 2);
                  double displacement =
                      bottomLinePosition! - centralLinePosition!;
                  topLinePosition = centralLinePosition! - displacement;
                });
              },
              child: Row(
                children: [
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: widget.color,
                      direction: TriangleDirection.right,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: widget.thickness,
                      color: widget.color,
                    ),
                  ),
                  CustomPaint(
                    size: const Size(20, 20),
                    painter: TriangleLineBorder(
                      color: widget.color,
                      direction: TriangleDirection.left,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },);
  }
}
