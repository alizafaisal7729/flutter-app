import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1️⃣ Create - Add a user
  Future<void> addUser(String uid, String email, String password,
      String confirmPassword) async {
    final docRef = _db.collection('users').doc(uid); // ✅ UID as document ID
    await docRef.set({
      'email': email,
      'passwordHash': password,
      // ✅ match Firestore field name
      'confirmPassword': confirmPassword,
      // optional, if you really want to keep it
      'createdAt': FieldValue.serverTimestamp(),
      // ✅ match Firestore field name
    });
  }


  Stream<List<AppUser>> getUsers() {
    return _db
        .collection('users')
        .orderBy('createdAt', descending: true) // ✅ fixed field name
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return AppUser(
          id: doc.id,
          email: data['email'] ?? '',
          password: data['passwordHash'] ?? '', // ✅ field name match karo
          confirmPassword: data['confirmPassword'] ?? '',
        );
      }).toList();
    });
  }


  // 3️⃣ Update - Update a user by ID
  Future<void> updateUser(String id, String email, String password,
      String confirmPassword) async {
    await _db.collection('users').doc(id).update({
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
    });
  }

  // 4️⃣ Delete - Delete a user by ID
  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }
}