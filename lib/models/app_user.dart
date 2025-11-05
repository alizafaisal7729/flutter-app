import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String email;
  final String password;
  final String confirmPassword;

  const AppUser({
    required this.id,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toMap() => {
    'email': email,
    'password': password,
    'confirmPassword': confirmPassword,
  };

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      email: data['email'] ?? '',
      password: data['password'] ?? '',
      confirmPassword: data['confirmPassword'] ?? '',
    );
  }
}