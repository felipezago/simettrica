import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/installation_service.dart';
import 'package:simettrica/data/services/remote_config_service.dart';
import 'package:simettrica/data/services/usage_ramp_service.dart';

class UsageLimitByInstallService {
  static const _migrationKeyPrefix = 'usageMigrationDone_';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final InstallationService _installationService;
  final UsageRampService _rampService;

  late final Future<void> _initFuture;

  UsageLimitByInstallService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    InstallationService? installationService,
    UsageRampService? rampService,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _installationService = installationService ?? InstallationService(),
        _rampService = rampService ?? UsageRampService() {
    _initFuture = _initialize();
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Map<String, dynamic> resetUsageData(
      int effectiveLimit, int daysSinceInstall) {
    return {
      'usageCount': 0,
      'lastUsedDate': Timestamp.fromDate(today),
      'rewarded': false,
      'updatedAt': FieldValue.serverTimestamp(),
      // denormalized for debugging/analytics correlation
      'effectiveLimit': effectiveLimit,
      'daysSinceInstall': daysSinceInstall,
    };
  }

  Future<void> _initialize() async {
    // Ensure install identity exists locally and (best-effort) in Firestore.
    await _installationService.ensureInstallationInitialized();
  }

  Future<String> _installId() => _installationService.getOrCreateInstallId();

  Future<int> _daysSinceInstall() async {
    final installDate = await _installationService.getOrCreateInstallDate();
    return _rampService.daysSinceInstall(installDate);
  }

  Future<int> effectiveMaxUsageLimit() async {
    final days = await _daysSinceInstall();
    final maxUsageLimit = RemoteConfigService.maxUsageLimit;
    return _rampService.effectiveMaxUsageLimit(
      maxUsageLimit: maxUsageLimit,
      daysSinceInstall: days,
    );
  }

  DocumentReference<Map<String, dynamic>> _usageDoc(String installId) {
    return _firestore.collection('usageLimitsByInstall').doc(installId);
  }

  Future<void> _migrateFromUidIfNeeded(String installId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_migrationKeyPrefix$installId';
    if (prefs.getBool(key) == true) return;

    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      await prefs.setBool(key, true);
      return;
    }

    try {
      final oldRef = _firestore.collection('usageLimits').doc(user.uid);
      final oldSnap = await oldRef.get();
      if (!oldSnap.exists) {
        await prefs.setBool(key, true);
        return;
      }

      final data = oldSnap.data();
      if (data == null) {
        await prefs.setBool(key, true);
        return;
      }

      final oldLastUsed = (data['lastUsedDate'] as Timestamp?)?.toDate();
      if (oldLastUsed == null) {
        await prefs.setBool(key, true);
        return;
      }

      // Only migrate if it refers to "today".
      final oldDay =
          DateTime(oldLastUsed.year, oldLastUsed.month, oldLastUsed.day);
      if (oldDay != today) {
        await prefs.setBool(key, true);
        return;
      }

      final usageCount = (data['usageCount'] as int?) ?? 0;
      final rewarded = (data['rewarded'] as bool?) ?? false;

      await _usageDoc(installId).set(
        {
          'usageCount': usageCount,
          'lastUsedDate': Timestamp.fromDate(today),
          'rewarded': rewarded,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Ignore migration issues.
    } finally {
      await prefs.setBool(key, true);
    }
  }

  Future<Map<String, dynamic>> _getUsageData() async {
    await _initFuture;

    final installId = await _installId();
    await _migrateFromUidIfNeeded(installId);

    final docRef = _usageDoc(installId);

    final effectiveLimit = await effectiveMaxUsageLimit();
    final daysSinceInstall = await _daysSinceInstall();

    final snap = await docRef.get();
    if (!snap.exists) {
      final reset = resetUsageData(effectiveLimit, daysSinceInstall);
      await docRef.set(reset);
      await AnalyticsService.logUsageLimitEffective(
        effectiveLimit: effectiveLimit,
        daysSinceInstall: daysSinceInstall,
      );
      return reset;
    }

    final data = snap.data()!;

    final lastUsedTs = data['lastUsedDate'] as Timestamp?;
    final lastUsed = lastUsedTs?.toDate();
    if (lastUsed == null || lastUsed.isBefore(today)) {
      final reset = resetUsageData(effectiveLimit, daysSinceInstall);
      await docRef.set(reset, SetOptions(merge: true));
      await AnalyticsService.logUsageLimitEffective(
        effectiveLimit: effectiveLimit,
        daysSinceInstall: daysSinceInstall,
      );
      return {
        ...data,
        ...reset,
      };
    }

    return data;
  }

  Future<bool> canUse() async {
    final data = await _getUsageData();
    final usageCount = (data['usageCount'] as int?) ?? 0;

    final effectiveLimit = await effectiveMaxUsageLimit();
    final daysSinceInstall = await _daysSinceInstall();

    final allowed = usageCount < effectiveLimit;
    if (!allowed) {
      await AnalyticsService.logUsageLimitReached(
        effectiveLimit: effectiveLimit,
        usageCount: usageCount,
        daysSinceInstall: daysSinceInstall,
      );
    }

    return allowed;
  }

  Future<int> updateUsage({int amount = 1}) async {
    final installId = await _installId();
    final docRef = _usageDoc(installId);

    final data = await _getUsageData();
    final current = (data['usageCount'] as int?) ?? 0;
    final newCount = (current + amount).clamp(0, 1 << 30);

    await docRef.set(
      {
        'usageCount': newCount,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    return newCount;
  }

  Future<int> getUsageCount() async {
    final data = await _getUsageData();
    return (data['usageCount'] as int?) ?? 0;
  }

  Future<void> setRewarded() async {
    final installId = await _installId();
    await _usageDoc(installId).set(
      {
        'rewarded': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<bool> isRewarded() async {
    final data = await _getUsageData();
    return (data['rewarded'] as bool?) ?? false;
  }

  // ── Email-verification bonus (+1 use per install) ──────────────────────────

  static const _emailBonusKey = 'emailVerifiedBonusGranted_';

  Future<bool> isEmailBonusGranted() async {
    final installId = await _installId();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_emailBonusKey$installId') == true;
  }

  /// Grants one extra use by decrementing today's usage count (floor 0).
  /// Idempotent: the bonus is only ever applied once per install.
  Future<void> grantEmailVerificationBonus() async {
    final installId = await _installId();
    final prefs = await SharedPreferences.getInstance();
    final key = '$_emailBonusKey$installId';
    if (prefs.getBool(key) == true) return;

    final docRef = _usageDoc(installId);
    await docRef.set(
      {'usageCount': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );
    await prefs.setBool(key, true);
  }
}
