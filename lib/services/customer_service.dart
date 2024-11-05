import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:symface/model/customer.dart';

class CustomerService {
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  CollectionReference<Customer> get collection =>
      _fireStore.collection("customers").withConverter(
            fromFirestore: Customer.fromFirestore,
            toFirestore: (Customer customer, options) => customer.toFirestore(),
          );

  Future<List<Customer>?> get() async {
    final customersSnapshot = await collection.get();
    if (customersSnapshot.docs.isEmpty) return null;

    return customersSnapshot.docs.map((doc) {
      final Customer customer = doc.data();
      return customer.copyWith(uid: doc.id);
    }).toList();
  }

  Future<String?> createOrUpdate(Customer customer) async {
    String? error = await validateData(customer);
    if (error != null) return error;

    if (customer.uid != null) {
      await collection.doc(customer.uid).set(customer);
    } else {
      await collection.add(customer);
    }

    return null;
  }

  Future<String?> delete(String uid) async {
    await collection.doc(uid).delete();

    return null;
  }

  Future<String?> validateData(Customer customer) async {
    QuerySnapshot<Object?> customerWithSamePhone =
        await collection.where("phone", isEqualTo: customer.phone).get();
    if (customerWithSamePhone.docs.isNotEmpty &&
        !customerWithSamePhone.docs.any((doc) => doc.id == customer.uid)) {
      return "Já existe um cliente com o mesmo telefone.";
    }

    return null;
  }
}
