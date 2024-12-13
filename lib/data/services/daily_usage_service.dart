import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

class DailyUsageService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

  DailyUsageService() {
    _initializeRemoteConfig();
  }

  User? get currentUser => _auth.currentUser;

  int get maxUsageLimit => remoteConfig.getInt('maxUsageLimit');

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
    await remoteConfig.fetchAndActivate();
  }

  DocumentReference<Map<String, dynamic>>? _getUsageDoc() {
    if (currentUser == null) return null;
    return _firestore.collection('usageLimits').doc(currentUser!.uid);
  }

  Future<Map<String, dynamic>> _getUsageData() async {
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
    final data = await _getUsageData();
    return data['usageCount'] < maxUsageLimit;
  }

  Future<int> updateUsage({int amount = 1}) async {
    final docRef = _getUsageDoc();
    if (docRef == null) return 0;

    final data = await _getUsageData();
    final newCount = (data['usageCount'] as int) + amount;

    await docRef.update({'usageCount': newCount});
    return newCount;
  }

  Future<int> getUsageCount() async {
    final data = await _getUsageData();
    return data['usageCount'] as int;
  }

  Future<void> setRewarded() async {
    final docRef = _getUsageDoc();
    if (docRef == null) return;

    await docRef.update({'rewarded': true});
  }

  Future<bool> isRewarded() async {
    final data = await _getUsageData();
    return data['rewarded'] as bool;
  }
}
