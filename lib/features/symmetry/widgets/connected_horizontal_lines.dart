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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const double minDistanceFromCenter = 25.0;

      // Calcula a altura e a largura da tela
      double screenHeight = constraints.maxHeight;

      // Calcula a posição da linha central como metade da altura da tela
      centralLinePosition ??= screenHeight / 2;

      // Inicializa as posições das linhas superior e inferior
      topLinePosition ??= centralLinePosition! - 50;
      bottomLinePosition ??= centralLinePosition! + 50;

      return Stack(
        children: [
          Positioned(
            top: topLinePosition,
            left: 0,
            right: 0,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  // Impede que a linha saia da tela
                  topLinePosition = (topLinePosition! + details.delta.dy)
                      .clamp(0.0, centralLinePosition! - minDistanceFromCenter);

                  // Mover a linha inferior proporcionalmente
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
                  // Triângulo direito (apontando para baixo)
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
                  // Atualiza a posição da linha central com limites de movimento
                  double newCentralPosition =
                      (centralLinePosition! + details.delta.dy).clamp(
                          minDistanceFromCenter,
                          screenHeight - minDistanceFromCenter);

                  // Calcule o deslocamento da linha central
                  double centralDelta =
                      newCentralPosition - centralLinePosition!;

                  // Atualize a posição da linha central
                  centralLinePosition = newCentralPosition;

                  // Atualize as posições das linhas superior e inferior, travando ao alcançar as bordas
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
                  // Impede que a linha saia da tela e limita o movimento à parte inferior da tela
                  bottomLinePosition = (bottomLinePosition! + details.delta.dy)
                      .clamp(centralLinePosition! + minDistanceFromCenter,
                          screenHeight - 2);

                  // Mover a linha superior proporcionalmente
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
    });
  }
}
