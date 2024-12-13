import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String? uid;
  final String name;
  final String? notes;
  final String? phone;
  final String? profilePicture;

  const Customer({
    required this.name,
    this.phone,
    this.notes,
    this.uid,
    this.profilePicture,
  });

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

  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "phone": phone,
      if (notes != null) "notes": notes,
      if (profilePicture != null) "profile_pic": profilePicture,
    };
  }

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
