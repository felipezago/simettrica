import 'package:cloud_firestore/cloud_firestore.dart';

class UserDevice {
  final String uid;
  final String name;

  const UserDevice({
    required this.uid,
    required this.name,
  });

  factory UserDevice.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return UserDevice(
      uid: data?['uid'],
      name: data?['name'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "uid": uid,
      "name": name,
    };
  }

  UserDevice copyWith({
    String? uid,
    String? name,
  }) {
    return UserDevice(
      uid: uid ?? this.uid,
      name: name ?? this.name,
    );
  }
}
