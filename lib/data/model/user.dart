import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';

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
  final SymmetrySettings symmetrySettings;
  final bool isAnonymous;

  const UserProfile({
    required this.uid,
    required this.symmetrySettings,
    this.preferredLang = const Locale('pt', 'BR'),
    this.preferredTheme = ThemeMode.light,
    this.permission = Permission.regular,
    this.lastUsedDate,
    this.name,
    this.email,
    this.profilePicture,
    this.indicationCode,
    this.isAnonymous = false,
  });

  Map<String, dynamic> toJson() {
    return {
      "uid": uid,
      "lang": preferredLang.toString(),
      "theme": preferredTheme.name,
      "permission": permission.name,
      "email": email,
      "indicationCode": indicationCode,
      "symmetrySettings": symmetrySettings.toJson(),
      "isAnonymous": isAnonymous,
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
      isAnonymous: data?['isAnonymous'] ?? false,
      indicationCode: data?["indicationCode"],
      symmetrySettings: data?['symmetrySettings'] != null
          ? SymmetrySettings.fromJson(data?['symmetrySettings'])
          : SymmetrySettings.empty(),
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
    SymmetrySettings? symmetrySettings,
    bool? isAnonymous,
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
      symmetrySettings: symmetrySettings ?? this.symmetrySettings,
      isAnonymous: isAnonymous ?? this.isAnonymous,
    );
  }
}
