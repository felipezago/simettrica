import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:symface/model/user.dart';
import 'package:symface/resources/firebase_error_handler.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  Future<String?> registerUser({
    required String email,
    required String name,
    required String password,
  }) async {
    String? response;
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      UserProfile userData = UserProfile(
        uid: cred.user!.uid,
        name: name,
        email: email,
        password: password,
      );
      await _fireStore
          .collection("users")
          .doc(cred.user!.uid)
          .set(userData.toJson());
    } on FirebaseException catch (err) {
      response = FirebaseErrorHandler.getErrorMessage(err);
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
      response = FirebaseErrorHandler.getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<UserProfile> getUserDetails() async {
    User currentUser = _auth.currentUser!;
    DocumentSnapshot snap =
        await _fireStore.collection('users').doc(currentUser.uid).get();
    return UserProfile.fromSnap(snap);
  }
}
