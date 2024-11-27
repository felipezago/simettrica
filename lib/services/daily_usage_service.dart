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

  DateTime get today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Map<String, dynamic> get resetUsageData =>
      {'usageCount': 0, 'lastUsedDate': today, "rewarded": false};

  Future<void> _initializeRemoteConfig() async {
    await remoteConfig.setDefaults({'maxUsageLimit': 5});
    await remoteConfig.fetchAndActivate();
  }

  DocumentReference<Map<String, dynamic>>? getReference() {
    if (currentUser == null) return null;

    return _firestore.collection('usageLimits').doc(currentUser!.uid);
  }

  Future<bool> canUse() async {
    final DocumentReference<Map<String, dynamic>>? docRef = getReference();
    if (docRef == null) return false;

    final DocumentSnapshot<Map<String, dynamic>> doc = await docRef.get();
    // the document does not exist
    if (!doc.exists) {
      await docRef.set(resetUsageData);
      return true;
    }

    final Map<String, dynamic> data = doc.data()!;
    final DateTime lastUsedDate = (data['lastUsedDate'] as Timestamp).toDate();
    // new day, reset the usage
    if (lastUsedDate.isBefore(today)) {
      await docRef.update(resetUsageData);
      return true;
    }

    final int maxUsageLimit = remoteConfig.getInt('maxUsageLimit');
    final int usageCount = data['usageCount'] as int;
    return usageCount < maxUsageLimit;
  }

  Future<void> increaseUsage() async {
    final DocumentReference<Map<String, dynamic>>? docRef = getReference();
    if (docRef == null) return;

    final DocumentSnapshot<Map<String, dynamic>> doc = await docRef.get();
    final Map<String, dynamic> data = doc.data()!;

    final DateTime lastUsedDate = (data['lastUsedDate'] as Timestamp).toDate();
    if (lastUsedDate.isBefore(today)) {
      await docRef.update(resetUsageData);
    } else {
      final int usageCount = data['usageCount'] as int;
      docRef.update({'usageCount': usageCount + 1});
    }
  }

  void setRewarded() {
    final DocumentReference<Map<String, dynamic>>? docRef = getReference();
    if (docRef == null) return;

    docRef.update({"rewarded": true});
  }

  Future<bool> isRewarded() async {
    final DocumentReference<Map<String, dynamic>>? docRef = getReference();
    if (docRef == null) return false;

    final DocumentSnapshot<Map<String, dynamic>> doc = await docRef.get();
    final Map<String, dynamic> data = doc.data()!;
    final DateTime lastUsedDate = (data['lastUsedDate'] as Timestamp).toDate();
    // new day, reset the usage
    if (lastUsedDate.isBefore(today)) {
      await docRef.update(resetUsageData);
      return false;
    }

    return data['rewarded'] as bool;
  }
}
