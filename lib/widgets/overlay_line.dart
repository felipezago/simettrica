import 'package:flutter/material.dart';
import 'package:simettrica/widgets/triangle_line_border.dart';

class OverlayLine extends StatefulWidget {
  final double position;
  final Color color;

  const OverlayLine({
    super.key,
    required this.position,
    this.color = Colors.black,
  });

  @override
  State<OverlayLine> createState() => _OverlayLineState();
}

class _OverlayLineState extends State<OverlayLine> {
  double pos = 0.0;

  @override
  void initState() {
    super.initState();
    pos = widget.position;
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return Positioned(
      top: 0,
      bottom: 0,
      left: pos,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Controlador superior (triângulo apontando para baixo)
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                pos = (pos + details.delta.dx).clamp(0, width - 1);
              });
            },
            child: CustomPaint(
              size: const Size(20, 20),
              painter: TriangleLineBorder(
                color: widget.color,
                direction: TriangleDirection.down,
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  pos = (pos + details.delta.dx).clamp(0, width - 1);
                });
              },
              child: Container(
                width: 2,
                color: widget.color,
              ),
            ),
          ),
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                pos = (pos + details.delta.dx).clamp(0, width - 1);
              });
            },
            child: CustomPaint(
              size: const Size(20, 20),
              painter: TriangleLineBorder(
                color: widget.color,
                direction: TriangleDirection.up,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
