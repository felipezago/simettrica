import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/model/user.dart';
import 'package:simettrica/resources/firebase_error_handler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/tools/locale.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  FirebaseAuth get auth => _auth;
  FirebaseFirestore get fireStore => _fireStore;
  User? get currentUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get userCollection =>
      _fireStore.collection("users");

  Future<String?> registerUser({
    required String email,
    required String name,
    required String password,
    required Locale preferredLang,
  }) async {
    String? response;
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = cred.user;
      if (user != null) {
        UserProfile userData = UserProfile(
          uid: user.uid,
          preferredLang: preferredLang,
        );
        await userCollection.doc(user.uid).set(userData.toJson());
        user.updateDisplayName(name);
      }
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    String? response;

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<void> reauthenticate({required String password}) async {
    await currentUser!.reauthenticateWithCredential(
      EmailAuthProvider.credential(
        email: currentUser!.email!,
        password: password,
      ),
    );
  }

  Future<String?> updateUser(UserProfile profile) async {
    String? error = await validateData(profile);
    if (error != null) return error;

    await userCollection.doc(profile.uid).set(profile.toJson());
    if (currentUser!.displayName != profile.name) {
      currentUser!.updateDisplayName(profile.name);
      await currentUser!.reload();
    }

    return null;
  }

  Future<String?> changeUserEmail({
    required String email,
    required String password,
  }) async {
    AppLocalizations t = await loadLocalization();

    String? response;

    if (email == currentUser?.email) {
      return t.sameEmailError;
    }

    try {
      await reauthenticate(password: password);
      await currentUser!.verifyBeforeUpdateEmail(email);
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<String?> deleteCurrentUser({required String password}) async {
    String? response;

    try {
      await reauthenticate(password: password);

      String userUid = currentUser!.uid;
      await currentUser!.delete();
      userCollection.doc(userUid).delete();
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<String?> resetPassword({required String email}) async {
    String? response;

    try {
      await auth.sendPasswordResetEmail(email: email);
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<String?> validateData(UserProfile profile) async {
    AppLocalizations t = await loadLocalization();
    if (currentUser == null) {
      return t.invalidUser;
    }

    return null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserProfile> getUserDetails() async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userCollection.doc(currentUser!.uid).get();
    UserProfile userProfile = UserProfile.fromJson(snapshot);

    return userProfile.copyWith(
      name: currentUser!.displayName,
      email: currentUser!.email,
    );
  }
}
