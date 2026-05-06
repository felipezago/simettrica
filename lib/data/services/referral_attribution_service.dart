import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/indication_code_store.dart';

/// Handles first-wins referral attribution.
///
/// On attribution, the [code] is written to:
/// - `installations/{installId}.indicationCode` (keyed by install, permanent)
/// - `users/{uid}.indicationCode` (for paywall selection; only for signed-in users)
class ReferralAttributionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Attributes [code] to [installId] using first-wins semantics.
  ///
  /// A code is only written if the field is not already set. Safe to call
  /// multiple times; subsequent calls are no-ops.
  Future<void> attributeIndicationCode({
    required String installId,
    required String code,
  }) async {
    final installRef = _db.collection('installations').doc(installId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(installRef);
      final data = snap.exists ? snap.data() : null;
      final existing = data?['indicationCode'] as String?;

      if (existing != null && existing.isNotEmpty) {
        // Already attributed — first-wins, skip.
        await AnalyticsService.logIndicationAttributionSkipped(
          reason: 'already_attributed',
        );
        return;
      }

      tx.set(
        installRef,
        {'indicationCode': code, 'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    });

    // Best-effort: mirror to the user doc for paywall access.
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        await _db.collection('users').doc(uid).set(
          {'indicationCode': code},
          SetOptions(merge: true),
        );
      } catch (_) {
        // Non-blocking — paywall will fall back to local store.
      }
    }

    // Persist locally as "attributed" (upgraded from "pending").
    await IndicationCodeStore().setAttributed(code);
    await IndicationCodeStore().clearPending();

    await AnalyticsService.logIndicationAttributed(
      code: code,
      installId: installId,
    );
  }
}
