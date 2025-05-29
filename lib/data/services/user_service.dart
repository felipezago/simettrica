import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/core/exceptions/firebase_error_handler.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/data/model/user_device.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  FirebaseAuth get auth => _auth;
  FirebaseFirestore get fireStore => _fireStore;
  User? get currentUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get userCollection =>
      _fireStore.collection("users");

  Future<String?> registerUser(
      {required String email,
      required String name,
      required String password,
      required Locale preferredLang,
      String? indicationCode}) async {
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
          preferredLang: preferredLang,
          indicationCode: indicationCode,
        );
        await Future.wait([
          userCollection.doc(user.uid).set(userData.toJson()),
          user.updateDisplayName(name),
        ]);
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
    try {
      await _auth.signOut();
      // Aguarda um pouco para garantir que o Firebase processou
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      // Se der erro, tenta novamente
      await _auth.signOut();
    }
  }

  Future<UserProfile> getUserDetails() async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userCollection.doc(currentUser!.uid).get();
    final UserProfile userProfile = UserProfile.fromJson(snapshot);

    return userProfile.copyWith(name: currentUser!.displayName);
  }

  CollectionReference<UserDevice> getUserDeviceCollection() {
    return userCollection
        .doc(currentUser!.uid)
        .collection("devices")
        .withConverter(
          fromFirestore: UserDevice.fromFirestore,
          toFirestore: (UserDevice customerImg, options) =>
              customerImg.toFirestore(),
        );
  }

  Future<List<UserDevice>> getAvailableDevices() async {
    final QuerySnapshot<UserDevice> devicesSnapshot =
        await getUserDeviceCollection().get();
    return devicesSnapshot.docs.map((device) => device.data()).toList();
  }

  Future<void> saveDevice() async {
    String? deviceId = await getDeviceId();
    String? deviceName = await getDeviceName();
    if (deviceId == null || deviceName == null) return;

    List<UserDevice> devices = await getAvailableDevices();
    if (devices.map((device) => device.uid).contains(deviceId)) return;

    final UserDevice userDevice = UserDevice(uid: deviceId, name: deviceName);
    await getUserDeviceCollection().add(userDevice);
  }

  Future<bool> accountExists(String email) async {
    final QuerySnapshot<Map<String, dynamic>> userAccount =
        await userCollection.where('email', isEqualTo: email).get();
    return userAccount.docs.isNotEmpty;
  }
}
