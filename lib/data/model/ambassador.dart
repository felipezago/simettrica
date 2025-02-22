import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/data/model/entity.dart';

class Ambassador extends Entity {
  @override
  final String? uid;
  final String email;

  Ambassador({this.uid, required this.email});

  @override
  factory Ambassador.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Ambassador(
      uid: snapshot.id,
      email: data['email'],
    );
  }

  @override
  Map<String, dynamic> toFirestore() {
    return {'email': email};
  }

  @override
  Ambassador copyWith({
    String? uid,
    String? email,
  }) {
    return Ambassador(
      uid: uid ?? this.uid,
      email: email ?? this.email,
    );
  }
}
