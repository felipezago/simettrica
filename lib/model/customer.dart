import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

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

class CustomerImage {
  final String? uid;
  final String image;
  final DateTime datetime;

  CustomerImage({
    required this.image,
    this.uid,
    DateTime? customDatetime,
  }) : datetime = customDatetime ?? DateTime.now();

  factory CustomerImage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return CustomerImage(
      image: data?['image'],
      customDatetime: DateTime.fromMicrosecondsSinceEpoch(
        (data?['datetime'] as Timestamp).microsecondsSinceEpoch,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "image": image,
      "datetime": datetime,
    };
  }

  static Map<String, List<CustomerImage>> groupImagesByMonth(
      List<CustomerImage> images) {
    final Map<String, List<CustomerImage>> groupedImages = {};
    for (final CustomerImage image in images) {
      final String monthYear = DateFormat('yyyy-MM').format(image.datetime);
      if (!groupedImages.containsKey(monthYear)) {
        groupedImages[monthYear] = [];
      }
      groupedImages[monthYear]!.add(image);
    }

    final Map<String, List<CustomerImage>> sortedGroupedImages = SplayTreeMap(
      (a, b) => b.compareTo(a),
    )..addAll(groupedImages);
    return sortedGroupedImages;
  }

  static List<String> getAvailableYearsFromImages(List<CustomerImage> images) {
    final List<String> years = images
        .map((image) => DateFormat('yyyy').format(image.datetime))
        .toSet()
        .toList();
    years.sort((a, b) => b.compareTo(a));
    return years;
  }
}
