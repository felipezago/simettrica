import 'package:flutter/material.dart';
import 'package:simettrica/data/services/tutorial_service.dart';

class TutorialDebugHelper {
  /// Shows a debug dialog to reset tutorial state (for development/testing only)
  static Future<void> showResetTutorialDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Tutorial State'),
          content: const Text(
            'This will reset the tutorial state so it will be shown again on next symmetry analysis. This is for testing purposes only.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Reset'),
              onPressed: () async {
                await TutorialService.resetTutorialState();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tutorial state reset successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  /// Check if tutorial has been seen (for debugging)
  static Future<bool> checkTutorialState() async {
    return await TutorialService.hasTutorialBeenSeen();
  }

  /// Check if tutorial was completed vs skipped (for analytics)
  static Future<bool> checkIfTutorialCompleted() async {
    return await TutorialService.wasTutorialCompleted();
  }
}