import 'package:flutter/material.dart';
import 'package:simettrica/features/symmetry/widgets/triangle_line_border.dart';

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
              left: leftLinePosition,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    // Impede que a linha saia da tela
                    leftLinePosition = (leftLinePosition! + details.delta.dx)
                        .clamp(
                            0.0, centralLinePosition! - minDistanceFromCenter);

                    // Mover a linha inferior proporcionalmente
                    double displacement =
                        centralLinePosition! - leftLinePosition!;
                    rightLinePosition = (centralLinePosition! + displacement)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth);
                  });
                },
                child: Column(
                  children: [
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.down,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: widget.thickness,
                        color: widget.color,
                      ),
                    ),
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.up,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Linha central
            Positioned(
              left: centralLinePosition,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    // Atualiza a posição da linha central com limites de movimento
                    double newCentralPosition =
                        (centralLinePosition! + details.delta.dx).clamp(
                            minDistanceFromCenter,
                            screenWidth - minDistanceFromCenter);

                    // Calcule o deslocamento da linha central
                    double centralDelta =
                        newCentralPosition - centralLinePosition!;

                    // Atualize a posição da linha central
                    centralLinePosition = newCentralPosition;

                    // Atualize as posições das linhas superior e inferior, travando ao alcançar as bordas
                    leftLinePosition = (leftLinePosition! + centralDelta)
                        .clamp(0, screenWidth - 2);
                    rightLinePosition = (rightLinePosition! + centralDelta)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth);
                  });
                },
                child: Column(
                  children: [
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: Colors.red,
                        direction: TriangleDirection.down,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: widget.thickness,
                        color: Colors.red,
                      ),
                    ),
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: Colors.red,
                        direction: TriangleDirection.up,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Linha direita
            Positioned(
              left: rightLinePosition,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    // Impede que a linha saia da tela e limita o movimento à parte inferior da tela
                    rightLinePosition = (rightLinePosition! + details.delta.dx)
                        .clamp(centralLinePosition! + minDistanceFromCenter,
                            screenWidth - 25);

                    // Mover a linha superior proporcionalmente
                    double displacement =
                        rightLinePosition! - centralLinePosition!;
                    leftLinePosition = (centralLinePosition! - displacement)
                        .clamp(
                            0.0, centralLinePosition! - minDistanceFromCenter);
                  });
                },
                child: Column(
                  children: [
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.down,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: widget.thickness,
                        color: widget.color,
                      ),
                    ),
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.up,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
