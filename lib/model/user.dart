import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/widgets/utils.dart';

class UserProfile {
  final String uid;
  final String? name;
  final String? email;
  final String? profilePicture;
  final Locale preferredLang;
  final DateTime? lastUsedDate;
  final int dailyUsageCount;

  const UserProfile({
    required this.uid,
    this.preferredLang = const Locale('pt', 'BR'),
    this.dailyUsageCount = 0,
    this.lastUsedDate,
    this.name,
    this.email,
    this.profilePicture,
  });

  Map<String, dynamic> toJson() {
    return {
      "uid": uid,
      "lang": preferredLang.toString(),
      if (profilePicture != null) "profile_pic": profilePicture,
    };
  }

  factory UserProfile.fromJson(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();

    String? lang = data?['lang'];
    Locale? language;
    if (lang != null) {
      language = getLocaleFromStr(lang);
    }

    return UserProfile(
      uid: data?['uid'],
      profilePicture: data?['profile_pic'],
      preferredLang: language ?? const Locale("pt", "BR"),
    );
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    String? profilePicture,
    List<String>? images,
    Locale? preferredLang,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      preferredLang: preferredLang ?? this.preferredLang,
    );
  }
}
