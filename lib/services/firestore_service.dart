import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1️⃣ Create - Add a user
  Future<void> addUser(String uid, String email, String passwordHash,
      {String? firstName, String? lastName, String? photoUrl}) async {
    final docRef = _db.collection('users').doc(uid);
    await docRef.set({
      'email': email,
      'passwordHash': passwordHash, // ✅ correct field
      'firstName': firstName,
      'lastName': lastName,
      'photoUrl': photoUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2️⃣ Read - Get all users (as Stream)
  Stream<List<AppUser>> getUsers() {
    return _db
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return AppUser(
          id: doc.id,
          email: data['email'] ?? '',
          passwordHash: data['passwordHash'] ?? '',
          firstName: data['firstName'],
          lastName: data['lastName'],
          photoUrl: data['photoUrl'],
        );
      }).toList();
    });
  }

  // 3️⃣ Update - Update a user by ID
  Future<void> updateUser(String id,
      {String? email, String? passwordHash, String? firstName, String? lastName, String? photoUrl}) async {
    final Map<String, dynamic> updatedData = {};
    if (email != null) updatedData['email'] = email;
    if (passwordHash != null) updatedData['passwordHash'] = passwordHash;
    if (firstName != null) updatedData['firstName'] = firstName;
    if (lastName != null) updatedData['lastName'] = lastName;
    if (photoUrl != null) updatedData['photoUrl'] = photoUrl;

    await _db.collection('users').doc(id).update(updatedData);
  }

  // 4️⃣ Delete - Delete a user by ID
  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }
}
