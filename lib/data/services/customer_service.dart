import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/services/crud_service.dart';
import 'package:simettrica/core/tools/locale.dart';

class CustomerService extends CrudService<Customer> {
  CustomerService() : super(collectionName: 'customers');

  @override
  CollectionReference<Customer> get collection =>
      userService.userCollection
          .doc(currentUser.uid)
          .collection(collectionName)
          .withConverter(
            fromFirestore: fromFirestore,
            toFirestore: (Customer customer, options) => customer.toFirestore(),
          );

  @override
  Future<String?> validateData(Customer entity) async {
    AppLocalizations t = await loadLocalization();

    final QuerySnapshot<Customer> customerWithSamePhone = await collection
        .where("phone", isEqualTo: entity.phone)
        .where("phone", isNotEqualTo: "")
        .get();
    if (customerWithSamePhone.docs.isNotEmpty &&
        !customerWithSamePhone.docs.any((doc) => doc.id == entity.uid)) {
      return t.customerWithSamePhoneError;
    }

    return null;
  }

  @override
  Customer fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    return Customer.fromFirestore(snapshot, options);
  }

  CollectionReference<CustomerImage> getCustomerImageCollection(
    String customerUid,
  ) {
    return collection.doc(customerUid).collection("images").withConverter(
          fromFirestore: CustomerImage.fromFirestore,
          toFirestore: (CustomerImage customerImg, options) =>
              customerImg.toFirestore(),
        );
  }

  Future<List<CustomerImage>> getImages(String customerUid) async {
    final QuerySnapshot<CustomerImage> imagesSnapshot =
        await getCustomerImageCollection(customerUid).get();
    return imagesSnapshot.docs.map((imageDoc) => imageDoc.data()).toList();
  }

  Future<void> saveImage(String customerUid, CustomerImage customerImg) async {
    await getCustomerImageCollection(customerUid).add(customerImg);
  }
}
