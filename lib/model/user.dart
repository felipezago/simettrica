import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:simettrica/tools/locale.dart';

class UserProfile {
  final String uid;
  final String? name;
  final String? email;
  final String? profilePicture;
  final Locale preferredLang;
  final ThemeMode preferredTheme;
  final DateTime? lastUsedDate;
  final int dailyUsageCount;

  const UserProfile({
    required this.uid,
    this.preferredLang = const Locale('pt', 'BR'),
    this.preferredTheme = ThemeMode.light,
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
      "theme": preferredTheme.name,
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
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      preferredLang: preferredLang ?? this.preferredLang,
      preferredTheme: preferredTheme ?? this.preferredTheme,
    );
  }
}
