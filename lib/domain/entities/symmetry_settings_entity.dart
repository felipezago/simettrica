/// Pure domain entity for symmetry settings without framework dependencies
class SymmetrySettingsEntity {
  final LineDirectionEntity lineDirection;
  final bool showLines;
  final bool freezeImage;
  final double lineThickness;

  const SymmetrySettingsEntity({
    this.lineDirection = LineDirectionEntity.vertical,
    this.showLines = true,
    this.freezeImage = false,
    this.lineThickness = 2.0,
  });

  factory SymmetrySettingsEntity.empty() {
    return const SymmetrySettingsEntity();
  }

  SymmetrySettingsEntity copyWith({
    LineDirectionEntity? lineDirection,
    bool? showLines,
    bool? freezeImage,
    double? lineThickness,
  }) {
    return SymmetrySettingsEntity(
      lineDirection: lineDirection ?? this.lineDirection,
      showLines: showLines ?? this.showLines,
      freezeImage: freezeImage ?? this.freezeImage,
      lineThickness: lineThickness ?? this.lineThickness,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SymmetrySettingsEntity &&
        other.lineDirection == lineDirection &&
        other.showLines == showLines &&
        other.freezeImage == freezeImage &&
        other.lineThickness == lineThickness;
  }

  @override
  int get hashCode {
    return lineDirection.hashCode ^
        showLines.hashCode ^
        freezeImage.hashCode ^
        lineThickness.hashCode;
  }
}

/// Domain value object for line direction
enum LineDirectionEntity {
  vertical,
  horizontal;
}