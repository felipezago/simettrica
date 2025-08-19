import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/data/services/tutorial_service.dart';

void main() {
  group('TutorialService', () {
    setUp(() {
      // Clear shared preferences before each test
      SharedPreferences.setMockInitialValues({});
    });

    test('should return false for hasTutorialBeenSeen by default', () async {
      final result = await TutorialService.hasTutorialBeenSeen();
      expect(result, false);
    });

    test('should return true after marking tutorial as completed', () async {
      await TutorialService.markTutorialAsCompleted();
      final result = await TutorialService.hasTutorialBeenSeen();
      expect(result, true);
    });

    test('should return true after marking tutorial as skipped', () async {
      await TutorialService.markTutorialAsSkipped();
      final result = await TutorialService.hasTutorialBeenSeen();
      expect(result, true);
    });

    test('should differentiate between completed and skipped', () async {
      await TutorialService.markTutorialAsCompleted();
      final completed = await TutorialService.wasTutorialCompleted();
      expect(completed, true);
      
      await TutorialService.resetTutorialState();
      await TutorialService.markTutorialAsSkipped();
      final stillCompleted = await TutorialService.wasTutorialCompleted();
      expect(stillCompleted, false);
    });

    test('should reset tutorial state correctly', () async {
      await TutorialService.markTutorialAsCompleted();
      await TutorialService.resetTutorialState();
      
      final hasSeen = await TutorialService.hasTutorialBeenSeen();
      final wasCompleted = await TutorialService.wasTutorialCompleted();
      
      expect(hasSeen, false);
      expect(wasCompleted, false);
    });
  });
}