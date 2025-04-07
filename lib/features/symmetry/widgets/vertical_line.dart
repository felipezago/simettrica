import 'package:flutter/material.dart';
import 'package:simettrica/features/symmetry/widgets/triangle_line_border.dart';

class VerticalLine extends StatefulWidget {
  final double position;
  final Color color;
  final double thickness;

  const VerticalLine({
    super.key,
    required this.position,
    this.color = Colors.black,
    this.thickness = 2.0,
  });

  @override
  State<VerticalLine> createState() => _VerticalLineState();
}

class _VerticalLineState extends State<VerticalLine> with WidgetsBindingObserver {
  late double pos;
  late double initialPos;
  Orientation? lastOrientation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    pos = widget.position;
    initialPos = widget.position;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    Orientation currentOrientation = MediaQuery.of(context).orientation;
    if (currentOrientation != lastOrientation) {
      lastOrientation = currentOrientation;
      setState(() => pos = widget.position);
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    void updatePosition(double delta) {
      setState(() => pos = (pos + delta).clamp(0, width - 1));
    }

    return Positioned(
      top: 0,
      bottom: 0,
      left: pos,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onPanUpdate: (details) => updatePosition(details.delta.dx),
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
              onPanUpdate: (details) => updatePosition(details.delta.dx),
              child: Container(
                width: widget.thickness,
                color: widget.color,
              ),
            ),
          ),
          GestureDetector(
            onPanUpdate: (details) => updatePosition(details.delta.dx),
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
