import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simettrica/data/model/entity.dart';
import 'package:simettrica/data/services/user_service.dart';

abstract class CrudService<T extends Entity> {
  final String collectionName;

  CrudService({required this.collectionName});

  final UserService userService = UserService();

  User get currentUser => userService.currentUser!;
    
  CollectionReference<T> get collection =>
      FirebaseFirestore.instance.collection(collectionName).withConverter<T>(
            fromFirestore: (snapshot, options) =>
                fromFirestore(snapshot, options),
            toFirestore: (entity, options) => entity.toFirestore(),
          );

  Future<List<T>?> get() async {
    final QuerySnapshot<T> snapshot = await collection.get();
    if (snapshot.docs.isEmpty) return null;

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return data.copyWith(uid: doc.id) as T;
    }).toList();
  }

  Future<String?> createOrUpdate(T entity) async {
    String? error = await validateData(entity);
    if (error != null) return error;

    if (entity.uid != null) {
      await collection.doc(entity.uid).set(entity);
    } else {
      await collection.add(entity);
    }

    return null;
  }

  Future<void> delete(String uid) async {
    await collection.doc(uid).delete();
  }

  Future<String?> validateData(T entity) async {
    throw UnimplementedError();
  }

  T fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  );
}
