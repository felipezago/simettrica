import 'package:flutter_test/flutter_test.dart';
import 'package:simettrica/core/enums/image_quality.dart';

void main() {
  group('ImageQuality Improvements', () {
    test('should have improved quality values', () {
      // Test that low quality is now much better (60% vs previous 10%)
      expect(ImageQuality.low.value, equals(60));
      
      // Test that high quality is optimized (95% vs previous 100%)
      // 95% provides excellent quality while being slightly smaller than 100%
      expect(ImageQuality.high.value, equals(95));
    });

    test('quality values should be reasonable for image compression', () {
      // Low quality should be acceptable for preview/draft
      expect(ImageQuality.low.value, greaterThanOrEqualTo(50));
      
      // High quality should be near-maximum but not wasteful
      expect(ImageQuality.high.value, greaterThanOrEqualTo(90));
      expect(ImageQuality.high.value, lessThanOrEqualTo(95));
    });
  });
}