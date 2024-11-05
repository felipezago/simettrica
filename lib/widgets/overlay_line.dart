import 'package:flutter/material.dart';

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
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            // Impede que a linha saia da tela
            pos = (pos + details.delta.dx).clamp(0, width - 1);
          });
        },
        child: Container(
          width: 1,
          color: widget.color,
        ),
      ),
    );
  }
}
