import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseErrorHandler {
  static final Map<String, String> errorsMap = {
    "email-already-in-use":
        "Já existe um usuário cadastrado com o mesmo email.",
    "invalid-email": "Email inválido.",
    "operation-not-allowed": "Operação não permitida",
    "weak-password": "Senha muito fraca.",
    "invalid-credential": "Credenciais Inválidas."
  };

  static String getErrorMessage(FirebaseException exc) {
    if (!errorsMap.containsKey(exc.code)) return exc.toString();

    return errorsMap[exc.code]!;
  }
}
