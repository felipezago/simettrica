import 'package:simettrica/core/enums/line_direction.dart';

class SymmetrySettings {
  final LineDirection lineDirection;
  final bool showLines;
  final bool freezeImage;
  final double lineThickness;

  const SymmetrySettings({
    this.lineDirection = LineDirection.vertical,
    this.showLines = true,
    this.freezeImage = false,
    this.lineThickness = 2.0,
  });

  SymmetrySettings copyWith({
    LineDirection? lineDirection,
    bool? showLines,
    bool? freezeImage,
    double? lineThickness,
  }) {
    return SymmetrySettings(
      lineDirection: lineDirection ?? this.lineDirection,
      showLines: showLines ?? this.showLines,
      freezeImage: freezeImage ?? this.freezeImage,
      lineThickness: lineThickness ?? this.lineThickness,
    );
  }
}
