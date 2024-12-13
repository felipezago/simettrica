import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/tools/locale.dart';

class CustomerService {
  final UserService userService = UserService();

  User get currentUser => userService.currentUser!;

  CollectionReference<Customer> get customerCollection =>
      userService.userCollection
          .doc(currentUser.uid)
          .collection("customers")
          .withConverter(
            fromFirestore: Customer.fromFirestore,
            toFirestore: (Customer customer, options) => customer.toFirestore(),
          );

  Future<List<Customer>?> get() async {
    final QuerySnapshot<Customer> customersSnapshot =
        await customerCollection.get();
    if (customersSnapshot.docs.isEmpty) return null;

    return customersSnapshot.docs.map((doc) {
      final customerData = doc.data();
      return customerData.copyWith(uid: doc.id);
    }).toList();
  }

  Future<String?> createOrUpdate(Customer customer) async {
    String? error = await validateData(customer);
    if (error != null) return error;

    if (customer.uid != null) {
      await customerCollection.doc(customer.uid).set(customer);
    } else {
      await customerCollection.add(customer);
    }

    return null;
  }

  Future<void> delete(String uid) async {
    await customerCollection.doc(uid).delete();
  }

  Future<String?> validateData(Customer customer) async {
    AppLocalizations t = await loadLocalization();

    final QuerySnapshot<Customer> customerWithSamePhone =
        await customerCollection
            .where("phone", isEqualTo: customer.phone)
            .where("phone", isNotEqualTo: "")
            .get();
    if (customerWithSamePhone.docs.isNotEmpty &&
        !customerWithSamePhone.docs.any((doc) => doc.id == customer.uid)) {
      return t.customerWithSamePhoneError;
    }

    return null;
  }

  CollectionReference<CustomerImage> getCustomerImageCollection(
    String customerUid,
  ) {
    return customerCollection
        .doc(customerUid)
        .collection("images")
        .withConverter(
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
