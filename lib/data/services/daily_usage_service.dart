import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

class DailyUsageService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

  late final Future<void> _initFuture;

  DailyUsageService() {
    _initFuture = _initializeRemoteConfig();
  }

  User? get currentUser => _auth.currentUser;

  int get maxUsageLimit {
    final int value = remoteConfig.getInt('maxUsageLimit');
    return value > 0 ? value : 5;
  }

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Map<String, dynamic> get resetUsageData => {
        'usageCount': 0,
        'lastUsedDate': today,
        'rewarded': false,
      };

  Future<void> _initializeRemoteConfig() async {
    await remoteConfig.setDefaults({'maxUsageLimit': 5});

    try {
      await remoteConfig.fetchAndActivate();
    } catch (_) {
      // Offline / transient errors: keep defaults / cached values.
    }
  }

  DocumentReference<Map<String, dynamic>>? _getUsageDoc() {
    if (currentUser == null) return null;
    return _firestore.collection('usageLimits').doc(currentUser!.uid);
  }

  Future<Map<String, dynamic>> _getUsageData() async {
    await _initFuture;
    final docRef = _getUsageDoc();
    if (docRef == null) throw Exception("User not logged in");

    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set(resetUsageData);
      return resetUsageData;
    }

    final data = doc.data()!;
    if ((data['lastUsedDate'] as Timestamp).toDate().isBefore(today)) {
      await docRef.update(resetUsageData);
      return resetUsageData;
    }

    return data;
  }

  Future<bool> canUse() async {
    await _initFuture;
    final data = await _getUsageData();
    return data['usageCount'] < maxUsageLimit;
  }

  Future<int> updateUsage({int amount = 1}) async {
    await _initFuture;
    final docRef = _getUsageDoc();
    if (docRef == null) return 0;

    final data = await _getUsageData();
    final newCount = (data['usageCount'] as int) + amount;

    await docRef.update({'usageCount': newCount});
    return newCount;
  }

  Future<int> getUsageCount() async {
    await _initFuture;
    final data = await _getUsageData();
    return data['usageCount'] as int;
  }

  Future<void> setRewarded() async {
    await _initFuture;
    final docRef = _getUsageDoc();
    if (docRef == null) return;

    await docRef.update({'rewarded': true});
  }

  Future<bool> isRewarded() async {
    await _initFuture;
    final data = await _getUsageData();
    return data['rewarded'] as bool;
  }
}
