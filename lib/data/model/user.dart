import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/tools/locale.dart';

class UserProfile {
  final String uid;
  final String? name;
  final String? email;
  final String? profilePicture;
  final Locale preferredLang;
  final ThemeMode preferredTheme;
  final DateTime? lastUsedDate;
  final Permission permission;
  final String? indicationCode;

  const UserProfile({
    required this.uid,
    this.preferredLang = const Locale('pt', 'BR'),
    this.preferredTheme = ThemeMode.light,
    this.permission = Permission.regular,
    this.lastUsedDate,
    this.name,
    this.email,
    this.profilePicture,
    this.indicationCode,
  });

  Map<String, dynamic> toJson() {
    return {
      "uid": uid,
      "lang": preferredLang.toString(),
      "theme": preferredTheme.name,
      "permission": permission.name,
      "email": email,
      "indicationCode": indicationCode,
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
      preferredTheme: ThemeMode.values.byName(data?['theme'] ?? 'light'),
      permission: Permission.values.byName(data?['permission'] ?? 'regular'),
      email: data?['email'],
      indicationCode: data?["indicationCode"],
    );
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    String? profilePicture,
    List<String>? images,
    Locale? preferredLang,
    ThemeMode? preferredTheme,
    Permission? permission,
    String? indicationCode,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      preferredLang: preferredLang ?? this.preferredLang,
      preferredTheme: preferredTheme ?? this.preferredTheme,
      permission: permission ?? this.permission,
      indicationCode: indicationCode ?? this.indicationCode,
    );
  }
}
