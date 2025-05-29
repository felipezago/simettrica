import 'package:flutter/material.dart';

class ConnectedVerticalLines extends StatefulWidget {
  final Color color;
  final double thickness;

  const ConnectedVerticalLines({
    super.key,
    this.color = Colors.black,
    this.thickness = 2.0,
  });

  @override
  State<ConnectedVerticalLines> createState() => _ConnectedVerticalLinesState();
}

class _ConnectedVerticalLinesState extends State<ConnectedVerticalLines> {
  double? leftLinePosition;
  double? rightLinePosition;
  double? centralLinePosition;
  Orientation? lastOrientation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double minDistanceFromCenter = 25.0;
        double screenWidth = constraints.maxWidth;

        // Detecta mudanças de orientação
        Orientation currentOrientation = MediaQuery.of(context).orientation;
        if (currentOrientation != lastOrientation) {
          centralLinePosition = screenWidth / 2;
          leftLinePosition = centralLinePosition! - 50;
          rightLinePosition = centralLinePosition! + 50;
          lastOrientation = currentOrientation;
        }

        return Stack(
          children: [
            // Linha esquerda
            Positioned(
              left: leftLinePosition! - 20,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    leftLinePosition = (leftLinePosition! + details.delta.dx)
                        .clamp(
                            0.0, centralLinePosition! - minDistanceFromCenter);

                    double displacement =
                        centralLinePosition! - leftLinePosition!;
                    rightLinePosition = (centralLinePosition! + displacement)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth);
                  });
                },
                child: Container(
                  width: 40,
                  color: Colors.transparent,
                  child: Center(
                    child: Container(
                      width: widget.thickness,
                      color: widget.color,
                    ),
                  ),
                ),
              ),
            ),

            // Linha central
            Positioned(
              left: centralLinePosition! - 20,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    double newCentralPosition =
                        (centralLinePosition! + details.delta.dx).clamp(
                            minDistanceFromCenter,
                            screenWidth - minDistanceFromCenter);

                    double centralDelta =
                        newCentralPosition - centralLinePosition!;
                    centralLinePosition = newCentralPosition;

                    leftLinePosition = (leftLinePosition! + centralDelta)
                        .clamp(0, screenWidth - 2);
                    rightLinePosition = (rightLinePosition! + centralDelta)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth);
                  });
                },
                child: Container(
                  width: 40,
                  color: Colors.transparent,
                  child: Center(
                    child: Container(
                      width: widget.thickness,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ),

            // Linha direita
            Positioned(
              left: rightLinePosition! - 20,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    rightLinePosition = (rightLinePosition! + details.delta.dx)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth - 25);

                    double displacement =
                        rightLinePosition! - centralLinePosition!;
                    leftLinePosition = (centralLinePosition! - displacement)
                        .clamp(
                            0.0, centralLinePosition! - minDistanceFromCenter);
                  });
                },
                child: Container(
                  width: 40,
                  color: Colors.transparent,
                  child: Center(
                    child: Container(
                      width: widget.thickness,
                      color: widget.color,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
