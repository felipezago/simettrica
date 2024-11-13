import 'dart:ui';

class UserProfile {
  final String uid;
  final String? name;
  final String? email;
  final String? profilePicture;
  final Locale preferredLang;

  const UserProfile({
    required this.uid,
    this.preferredLang = const Locale('pt', 'BR'),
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
