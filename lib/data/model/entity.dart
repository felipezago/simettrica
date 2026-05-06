import 'package:cloud_firestore/cloud_firestore.dart';

abstract class Entity {
  String? get uid;

  Entity();

  factory Entity.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    throw UnimplementedError();
  }

  Map<String, dynamic> toFirestore();

  Entity copyWith({String? uid});
}
