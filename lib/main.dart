import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'users_list_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ==================== MODEL ====================
class AppUser {
  final String id;
  final String email;
  final String passwordHash;
  final String? firstName;
  final String? lastName;
  final String? profileUrl;

  const AppUser({
    required this.id,
    required this.email,
    required this.passwordHash,
    this.firstName,
    this.lastName,
    this.profileUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      passwordHash: json['passwordHash'] ?? '',
      firstName: json['firstName'],
      lastName: json['lastName'],
      profileUrl: json['photoUrl'] ?? json['profileUrl'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'passwordHash': passwordHash,
    'firstName': firstName,
    'lastName': lastName,
    'photoUrl': profileUrl,
  };
}

// ==================== API SERVICE ====================
class ApiService {
  final String baseUrl = 'http://10.0.2.2:5000/api'; // for Android emulator

  Future<List<AppUser>> getUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/users'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => AppUser.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> addUser(Map<String, dynamic> user) async {
    final res = await http.post(
      Uri.parse('$baseUrl/users/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user),
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> updateUser(
      String id, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/users/update/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  Future<void> deleteUser(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/users/delete/$id'));
    if (res.statusCode != 200) throw Exception('Failed to delete user');
  }
}

// ==================== MAIN APP ====================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // ✅ Firebase must be initialized
  runApp(const AuthApp());
}

class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Shopify App",
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const ShopifySignupPage(email: ''), // ✅ fix here
        '/users': (context) => const UsersListPage(),
      },
    );
  }
}
