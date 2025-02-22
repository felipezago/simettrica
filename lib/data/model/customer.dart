import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/data/model/entity.dart';

class Customer extends Entity {
  @override
  final String? uid;
  final String name;
  final String? notes;
  final String? phone;
  final String? profilePicture;

  Customer({
    required this.name,
    this.phone,
    this.notes,
    this.uid,
    this.profilePicture,
  });

  @override
  factory Customer.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return Customer(
      uid: data?['id'],
      name: data?['name'],
      phone: data?['phone'],
      profilePicture: data?['profile_pic'],
      notes: data?['notes'],
    );
  }

  @override
  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "phone": phone,
      if (notes != null) "notes": notes,
      if (profilePicture != null) "profile_pic": profilePicture,
    };
  }

  @override
  Customer copyWith({
    String? uid,
    String? phone,
    String? name,
    String? profilePicture,
    String? notes,
  }) {
    return Customer(
      uid: uid ?? this.uid,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      notes: notes ?? this.notes,
    );
  }
}
