import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/model/customer.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/services/user_service.dart';
import 'package:simettrica/widgets/utils.dart';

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

    List<Customer> customers = [];
    for (var doc in customersSnapshot.docs) {
      final customerData = doc.data();

      final imagesSnapshot = await doc.reference.collection('images').get();
      final List<CustomerImage> images = imagesSnapshot.docs.map((imageDoc) {
        final data = imageDoc.data();
        return CustomerImage(
          image: data['image'],
          customDatetime: DateTime.fromMicrosecondsSinceEpoch(
            (data['datetime'] as Timestamp).microsecondsSinceEpoch,
          ),
        );
      }).toList();

      final Customer customer = customerData.copyWith(
        uid: doc.id,
        images: images,
      );
      customers.add(customer);
    }

    return customers;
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

  Future<void> saveImage(String customerUid, CustomerImage customerImg) async {
    await getCustomerImageCollection(customerUid).add(customerImg);
  }
}
