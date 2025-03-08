import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/data/model/entity.dart';

class Ambassador extends Entity {
  @override
  final String? uid;
  final String? code;
  final String email;
  final String? linkUrl;

  Ambassador({this.uid, this.code, this.linkUrl, required this.email});

  @override
  factory Ambassador.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Ambassador(
        uid: snapshot.id,
        email: data['email'],
        code: data['code'],
        linkUrl: data['linkUrl']);
  }

  @override
  Map<String, dynamic> toFirestore() {
    return {'email': email, 'code': code, 'linkUrl': linkUrl};
  }

  @override
  Ambassador copyWith({
    String? uid,
    String? email,
    String? code,
    String? linkUrl,
  }) {
    return Ambassador(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      code: code ?? this.code,
      linkUrl: linkUrl ?? this.linkUrl,
    );
  }
}
