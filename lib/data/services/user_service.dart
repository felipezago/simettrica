import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/core/exceptions/firebase_error_handler.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/model/user_device.dart';
import 'package:simettrica/data/services/analytics_service.dart';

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
    String? indicationCode,
  }) async {
    String? response;

    try {
      final bool isConnected = await _hasInternetConnection();
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none) ||
          !isConnected) {
        return "Sem conexão com a internet.";
      }

      // When the current user is anonymous we promote (link) rather than create
      // a second account. This preserves the same UID and all associated data.
      final bool isGuest = currentUser?.isAnonymous ?? false;
      unawaited(AnalyticsService.logGuestPromotionStarted());

      UserCredential cred;
      if (isGuest) {
        final credential =
            EmailAuthProvider.credential(email: email, password: password);
        cred = await currentUser!
            .linkWithCredential(credential)
            .timeout(const Duration(seconds: 30));
      } else {
        cred = await _auth
            .createUserWithEmailAndPassword(
              email: email,
              password: password,
            )
            .timeout(const Duration(seconds: 30));
      }

      User? user = cred.user;
      if (user == null) {
        return "Erro ao criar usuário no Firebase Auth.";
      }

      try {
        await user.updateDisplayName(name);
        await user.reload();

        UserProfile userData = UserProfile(
          uid: user.uid,
          name: name,
          email: email,
          preferredLang: preferredLang,
          indicationCode: indicationCode,
          isAnonymous: false,
          symmetrySettings: SymmetrySettings.empty(),
        );

        await userCollection.doc(user.uid).set(userData.toJson());

        final doc = await userCollection.doc(user.uid).get();
        if (!doc.exists) {
          throw Exception("Falha ao salvar dados do usuário no Firestore");
        }

        unawaited(
          AnalyticsService.logGuestPromotionSucceeded(uidPreserved: isGuest),
        );
      } catch (e) {
        // Only delete the account if we freshly created it.
        // Never delete a promoted guest — that would discard all their data.
        if (!isGuest) {
          await user.delete();
        }
        rethrow;
      }
    } on TimeoutException {
      response = "Tempo de conexão esgotado. Tente novamente.";
    } on FirebaseException catch (err) {
      if (err.code == 'credential-already-in-use' ||
          err.code == 'email-already-in-use') {
        unawaited(AnalyticsService.logGuestPromotionConflict());
      } else {
        unawaited(
          AnalyticsService.logGuestPromotionFailed(errorCode: err.code),
        );
      }
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      unawaited(
        AnalyticsService.logGuestPromotionFailed(errorCode: 'unexpected'),
      );
      response = "Erro inesperado durante o registro: ${err.toString()}";
    }

    return response;
  }

  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    String? response;

    try {
      final bool isConnected = await _hasInternetConnection();
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none) ||
          !isConnected) {
        return "Sem conexão com a internet.";
      }

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (currentUser == null) {
        return "Falha ao carregar dados do usuário autenticado.";
      }
    } on TimeoutException {
      response = "Tempo de conexão esgotado ao tentar fazer login.";
    } on FirebaseException catch (err) {
      response = await FirebaseErrorHandler().getErrorMessage(err);
    } catch (err) {
      response = err.toString();
    }

    return response;
  }

  Future<void> loginAnonymously() async {
    await _auth.signInAnonymously();
  }

  Future<void> reauthenticate({required String password}) async {
    if (currentUser == null) return;
    await currentUser!.reauthenticateWithCredential(
      EmailAuthProvider.credential(
        email: currentUser!.email!,
        password: password,
      ),
    );
  }

  Future<String?> updateUser(UserProfile profile) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return "Sem conexão com a internet.";
    }

    String? error = await validateData(profile);
    if (error != null) return error;

    if (currentUser == null) return "Usuário não autenticado.";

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
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return "Sem conexão com a internet.";
    }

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
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return "Sem conexão com a internet.";
    }

    String? response;
    String? userUid;

    try {
      if (currentUser == null) {
        return "Usuário não autenticado.";
      }

      userUid = currentUser!.uid;

      // 1. Primeiro reautenticar
      await reauthenticate(password: password);

      // 2. Deletar dados do Firestore ANTES de deletar a conta
      await userCollection.doc(userUid).delete();

      // 3. Deletar subcoleções se existirem (devices, etc.)
      try {
        deleteDevices();

        final customersCollection =
            userCollection.doc(userUid).collection("customers");
        final customersSnapshot = await customersCollection.get();

        for (var doc in customersSnapshot.docs) {
          await doc.reference.delete();
        }

        final usageLimits =
            await _fireStore.collection("usageLimits").doc(userUid).get();
        await usageLimits.reference.delete();

        final ambassador =
            await _fireStore.collection("ambassadors").doc(userUid).get();
        await ambassador.reference.delete();
      } catch (e) {
        debugPrint("Erro ao deletar subcoleções: $e");
      }

      // 4. Por último, deletar a conta do Firebase Auth
      await currentUser!.delete();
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
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      await _auth.signOut();
    }
  }

  Future<UserProfile> getUserDetails() async {
    if (currentUser == null) {
      throw Exception("Usuário não autenticado.");
    }

    try {
      final snapshot = await userCollection.doc(currentUser!.uid).get();

      if (!snapshot.exists) {
        // Guest-first: ensure a minimal profile exists so the app can work
        // without requiring explicit signup.
        final minimal = UserProfile(
          uid: currentUser!.uid,
          name: currentUser!.displayName,
          email: currentUser!.email ?? "",
          preferredLang: const Locale('pt', 'BR'),
          symmetrySettings: SymmetrySettings.empty(),
          isAnonymous: currentUser!.isAnonymous,
        );
        await userCollection.doc(currentUser!.uid).set(minimal.toJson());

        final created = await userCollection.doc(currentUser!.uid).get();
        final userProfile = UserProfile.fromJson(created);
        return userProfile.copyWith(name: currentUser!.displayName);
      }

      final userProfile = UserProfile.fromJson(snapshot);
      return userProfile.copyWith(name: currentUser!.displayName);
    } catch (e) {
      debugPrint("Erro ao buscar dados do usuário: $e");
      rethrow;
    }
  }

  CollectionReference<UserDevice> getUserDeviceCollection() {
    return userCollection
        .doc(currentUser!.uid)
        .collection("devices")
        .withConverter(
          fromFirestore: UserDevice.fromFirestore,
          toFirestore: (UserDevice device, options) => device.toFirestore(),
        );
  }

  Future<List<UserDevice>> getAvailableDevices() async {
    final snapshot = await getUserDeviceCollection().get();
    return snapshot.docs.map((device) => device.data()).toList();
  }

  Future<void> saveDevice() async {
    String? deviceId = await getDeviceId();
    String? deviceName = await getDeviceName();
    if (deviceId == null || deviceName == null) return;

    List<UserDevice> devices = await getAvailableDevices();
    if (devices.map((d) => d.uid).contains(deviceId)) return;

    final newDevice = UserDevice(uid: deviceId, name: deviceName);
    await getUserDeviceCollection().add(newDevice);
  }

  Future<bool> accountExists(String email) async {
    final result = await userCollection.where('email', isEqualTo: email).get();
    return result.docs.isNotEmpty;
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> saveSymmetrySettings(SymmetrySettings settings) async {
    if (currentUser == null) return;

    UserProfile userData = await getUserDetails();
    await userCollection
        .doc(currentUser!.uid)
        .set(userData.copyWith(symmetrySettings: settings).toJson());
  }

  Future<void> deleteDevices() async {
    final devicesCollection = getUserDeviceCollection();
    final devicesSnapshot = await devicesCollection.get();

    for (var doc in devicesSnapshot.docs) {
      await doc.reference.delete();
    }
  }
}
