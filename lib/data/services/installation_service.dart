import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:uuid/uuid.dart';

class InstallationService {
  static const _installIdKey = 'installId';
  static const _installDateKey = 'installDateMs';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  InstallationService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> getOrCreateInstallId() async {
    final prefs = await SharedPreferences.getInstance();

    final cached = prefs.getString(_installIdKey);
    if (cached != null && cached.isNotEmpty) return cached;

    // Preferred: Firebase App Installations ID (not yet wired).
    // Current fallback: deviceId (if available) else random UUID persisted.
    final deviceId = await getDeviceId();
    final generated = (deviceId != null && deviceId.isNotEmpty)
        ? deviceId
        : const Uuid().v4();

    await prefs.setString(_installIdKey, generated);
    return generated;
  }

  Future<DateTime> getOrCreateInstallDate() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_installDateKey);
    if (ms != null && ms > 0) {
      return DateTime.fromMillisecondsSinceEpoch(ms);
    }

    final now = DateTime.now();
    await prefs.setInt(_installDateKey, now.millisecondsSinceEpoch);
    return now;
  }

  String get platform {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  DocumentReference<Map<String, dynamic>> installationDoc(String installId) {
    return _firestore.collection('installations').doc(installId);
  }

  Future<void> upsertInstallation({
    required String installId,
    required DateTime installDate,
  }) async {
    final uid = _auth.currentUser?.uid;

    try {
      final docRef = installationDoc(installId);

      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(docRef);

        if (!snap.exists) {
          tx.set(docRef, {
            'installId': installId,
            'installDate': Timestamp.fromDate(installDate),
            'createdAt': FieldValue.serverTimestamp(),
            'lastSeenAt': FieldValue.serverTimestamp(),
            'platform': platform,
            if (uid != null) 'uid': uid,
          });
        } else {
          tx.set(
            docRef,
            {
              'lastSeenAt': FieldValue.serverTimestamp(),
              'platform': platform,
              if (uid != null) 'uid': uid,
            },
            SetOptions(merge: true),
          );
        }
      });

      // Best-effort telemetry
      await AnalyticsService.logInstallationSeen(installId: installId);
    } catch (_) {
      // Offline/transient errors should not block UX.
    }
  }

  Future<void> ensureInstallationInitialized() async {
    final installId = await getOrCreateInstallId();
    final installDate = await getOrCreateInstallDate();

    await upsertInstallation(installId: installId, installDate: installDate);

    // Emit created event only when we had no local installId before is tricky.
    // For now, keep it simple: do not spam; created is emitted by backend when first created.
    // (We still have installation_seen as a lightweight heartbeat.)
  }
}
