import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String? uid;
  final String name;
  final String phone;
  final String? profilePicture;
  final List<String>? images;

  const Customer({
    required this.name,
    required this.phone,
    this.uid,
    this.images,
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
      images: data?['images'] is Iterable ? List.from(data?['images']) : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "phone": phone,
      if (images != null) "images": images,
      if (profilePicture != null) "profile_pic": profilePicture,
    };
  }

  Customer copyWith({
    String? uid,
    String? phone,
    String? name,
    String? profilePicture,
    List<String>? images,
  }) {
    return Customer(
      uid: uid ?? this.uid,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      images: images ?? this.images,
    );
  }
}
