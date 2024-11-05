import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:symface/model/user.dart';
import 'package:symface/resources/firebase_error_handler.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  FirebaseAuth get auth => _auth;
  FirebaseFirestore get fireStore => _fireStore;
  User? get currentUser => _auth.currentUser;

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
      User? user = cred.user;
      if (user != null) {
        UserProfile userData = UserProfile(
          uid: user.uid,
          name: name,
          email: email,
        );
        await _fireStore
            .collection("users")
            .doc(user.uid)
            .set(userData.toJson());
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

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserProfile> getUserDetails() async {
    User currentUser = _auth.currentUser!;
    DocumentSnapshot snap =
        await _fireStore.collection('users').doc(currentUser.uid).get();
    return UserProfile.fromSnap(snap);
  }
}
