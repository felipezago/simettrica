import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/data/services/crud_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AmbassadorService extends CrudService<Ambassador> {
  AmbassadorService() : super(collectionName: 'ambassadors');

  @override
  Ambassador fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    return Ambassador.fromFirestore(snapshot, options);
  }

  @override
  Future<String?> validateData(Ambassador entity) async {
    AppLocalizations t = await loadLocalization();

    final QuerySnapshot<Ambassador> ambassadorWithSameEmail =
        await collection.where("email", isEqualTo: entity.email).get();
    if (ambassadorWithSameEmail.docs.isNotEmpty &&
        !ambassadorWithSameEmail.docs.any((doc) => doc.id == entity.uid)) {
      return t.customerWithSamePhoneError;
    }

    return null;
  }

  Future<bool> isAmbassador(String email) async {
    final QuerySnapshot<Ambassador> ambassador =
        await collection.where("email", isEqualTo: email).get();
    return ambassador.docs.isNotEmpty;
  }

  Future<bool> accountExists(String email) async {
    return await userService.accountExists(email);
  }
}
