import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/data/services/crud_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/data/shared/utils.dart';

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
      return t.ambassadorWithSameEmailError;
    }

    return null;
  }

  @override
  Future<String?> createOrUpdate(Ambassador entity) async {
    if (entity.code == null) {
      final String generatedCode = await generateUniqueCode();
      final String linkUrl = await Utils.generateShortUrl(generatedCode);
      entity = entity.copyWith(code: generatedCode, linkUrl: linkUrl);
    }

    return super.createOrUpdate(entity);
  }

  Future<bool> accountExists(String email) async {
    return await userService.accountExists(email);
  }

  Future<Ambassador?> findAmbassadorByEmail(String email) async {
    final QuerySnapshot<Ambassador> ambassador =
        await collection.where("email", isEqualTo: email.toLowerCase()).get();
    if (ambassador.docs.isEmpty) return null;

    return ambassador.docs.first.data();
  }

  Future<Ambassador?> findByCode(String code) async {
    final QuerySnapshot<Ambassador> ambassador =
        await collection.where("indicationCode", isEqualTo: code).get();
    if (ambassador.docs.isEmpty) return null;

    return ambassador.docs.first.data();
  }

  Future<String> generateUniqueCode() async {
    String generatedCode = "";
    bool isUnique = false;

    while (!isUnique) {
      generatedCode = Utils.generateCode(6);

      if (!await ambassadorWithCodeExists(generatedCode)) {
        isUnique = true;
      }
    }

    return generatedCode;
  }

  Future<bool> ambassadorWithCodeExists(String code) async {
    final QuerySnapshot<Ambassador> ambassador =
        await collection.where("code", isEqualTo: code).get();
    return ambassador.docs.isNotEmpty;
  }

  Future<int> getReferredUsersCount(String code) async {
    // Count directly from installations to avoid Cloud Functions dependency.
    // Firestore aggregation count() avoids downloading full documents.
    final aggregate = await FirebaseFirestore.instance
        .collection('installations')
        .where('indicationCode', isEqualTo: code)
        .count()
        .get();
    return aggregate.count ?? 0;
  }
}
