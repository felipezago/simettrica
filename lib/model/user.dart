import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String? profilePicture;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.profilePicture,
  });

  Map<String, dynamic> toJson() =>
      {"uid": uid, "name": name, "email": email, "profile_pic": profilePicture};

  static UserProfile fromSnap(DocumentSnapshot snap) {
    Map<String, dynamic> snapshot = snap.data() as Map<String, dynamic>;
    return UserProfile(
      uid: snapshot['uid'],
      name: snapshot['name'],
      email: snapshot['email'],
      profilePicture: snapshot['profile_pic'],
    );
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    String? profilePicture,
    List<String>? images,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
    );
  }
}
