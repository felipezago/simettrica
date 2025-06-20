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

  SymmetrySettings.empty() : this();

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

  factory SymmetrySettings.fromJson(Map<String, dynamic> json) {
    return SymmetrySettings(
      lineDirection: LineDirection.fromIndex(json['lineDirection']),
      showLines: json['showLines'],
      freezeImage: json['freezeImage'],
      lineThickness: json['lineThickness'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lineDirection': lineDirection.index,
      'showLines': showLines,
      'freezeImage': freezeImage,
      'lineThickness': lineThickness,
    };
  }
}
