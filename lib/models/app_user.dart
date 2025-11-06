import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String email;
  final String? passwordHash;
  final String? firstName;
  final String? lastName;
  final String? photoUrl;

  const AppUser({
    required this.id,
    required this.email,
    this.passwordHash,
    this.firstName,
    this.lastName,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() => {
    'email': email,
    'passwordHash': passwordHash,
    'firstName': firstName,
    'lastName': lastName,
    'photoUrl': photoUrl,
  };

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      email: data['email'] ?? '',
      passwordHash: data['passwordHash'],
      firstName: data['firstName'],
      lastName: data['lastName'],
      photoUrl: data['photoUrl'],
    );
  }
}
