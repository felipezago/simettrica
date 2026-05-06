import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FirebaseErrorHandler {
  Future<Map<String, String>> getErrorMap() async {
    AppLocalizations t = await loadLocalization();
    return {
      "email-already-in-use": t.emailInUse,
      // Returned by linkWithCredential when the credential is already bound
      // to a different Firebase account.
      "credential-already-in-use": t.emailInUse,
      "invalid-email": t.invalidEmail,
      "operation-not-allowed": t.operationNotAllowed,
      "weak-password": t.weakPassword,
      "invalid-credential": t.invalidCredentials,
    };
  }

  Future<String> getErrorMessage(FirebaseException exc) async {
    Map<String, String> errorsMap = await getErrorMap();
    if (!errorsMap.containsKey(exc.code)) return exc.toString();

    return errorsMap[exc.code]!;
  }
}
