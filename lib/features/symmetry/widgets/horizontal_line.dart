import 'package:flutter/material.dart';
import 'package:simettrica/features/symmetry/widgets/triangle_line_border.dart';

class HorizontalLine extends StatefulWidget {
  final double position;
  final Color color;
  final double thickness;

  const HorizontalLine({
    super.key,
    required this.position,
    this.color = Colors.black,
    this.thickness = 2.0,
  });

  @override
  State<HorizontalLine> createState() => _HorizontalLineState();
}

class _HorizontalLineState extends State<HorizontalLine>
    with WidgetsBindingObserver {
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
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double containerHeight = constraints.maxHeight;
        const double padding = 20;
        final double minPos = 0.0;
        final double maxPos = containerHeight - padding;

        void updatePosition(double delta) {
          setState(() => pos = (pos + delta).clamp(minPos, maxPos));
        }

        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: pos.clamp(minPos, maxPos),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onPanUpdate: (details) => updatePosition(details.delta.dy),
                    child: CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.right,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onPanUpdate: (details) =>
                          updatePosition(details.delta.dy),
                      child: Container(
                        height: widget.thickness,
                        color: widget.color,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onPanUpdate: (details) => updatePosition(details.delta.dy),
                    child: CustomPaint(
                      size: const Size(20, 20),
                      painter: TriangleLineBorder(
                        color: widget.color,
                        direction: TriangleDirection.left,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
