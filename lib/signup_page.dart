import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'users_list_page.dart';
import 'login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';



class ShopifySignupPage extends StatefulWidget {
  final String email;
  const ShopifySignupPage({super.key, required this.email});

  @override
  State<ShopifySignupPage> createState() => _ShopifySignupPageState();
}

class _ShopifySignupPageState extends State<ShopifySignupPage> {
  final emailCtrl = TextEditingController();
  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  bool _obscurePass = true;
  bool _obscureConfirmPass = true;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSignUp() async {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final storage = FirebaseStorage.instance;

    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final confirmPass = confirmPassCtrl.text.trim();
    final firstName = firstNameCtrl.text.trim();
    final lastName = lastNameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty || confirmPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    if (pass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    try {
      // ✅ 1. Create Firebase Auth user
      UserCredential userCred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );

      String? photoUrl;

      // ✅ 2. Upload photo if selected
      if (_imageFile != null) {
        final ref = storage
            .ref()
            .child('user_photos')
            .child('${userCred.user!.uid}.jpg');
        await ref.putFile(_imageFile!);
        photoUrl = await ref.getDownloadURL();
      }

      // ✅ 3. Hash the password before saving
      final passwordBytes = utf8.encode(pass);
      final passwordHash = sha256.convert(passwordBytes).toString();

// ✅ 4. Save user details in Firestore
      await firestore.collection('users').doc(userCred.user!.uid).set({
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'photoUrl': photoUrl ?? '',
        'passwordHash': passwordHash, // store hashed version
        'createdAt': FieldValue.serverTimestamp(),
      });


      // ✅ 4. Navigate after successful signup
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UsersListPage(
            userName: "$firstName $lastName",
            userEmail: email,
            userPhoto: _imageFile,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Signup failed")),
      );
    }
  }

  // 👇 Login link function
  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shopify Logo
              Row(
                children: [
                  Image.asset(
                    'assets/shopify_logo.png',
                    height: 30,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'shopify',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                "Create a Shopify account",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "One last step before starting your free trial.",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 24),

              // Email Field
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Photo Picker (optional)
              GestureDetector(
                onTap: _showImagePickerOptions,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.grey[200],
                      backgroundImage:
                      _imageFile != null ? FileImage(_imageFile!) : null,
                      child: _imageFile == null
                          ? const Icon(Icons.add_a_photo,
                          size: 30, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Add photo (optional)',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // First and Last Name
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: firstNameCtrl,
                      decoration: const InputDecoration(
                        labelText: "First name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lastNameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Last name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Password field with eye icon
              TextField(
                controller: passCtrl,
                obscureText: _obscurePass,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePass = !_obscurePass;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Confirm Password field with eye icon
              TextField(
                controller: confirmPassCtrl,
                obscureText: _obscureConfirmPass,
                decoration: InputDecoration(
                  labelText: "Confirm new password",
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPass
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPass = !_obscureConfirmPass;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 👇 Sign Up button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 👇 Login link
              Center(
                child: GestureDetector(
                  onTap: _goToLogin,
                  child: const Text.rich(
                    TextSpan(
                      text: "Already have a Shopify account? ",
                      style: TextStyle(color: Colors.black54),
                      children: [
                        TextSpan(
                          text: "Log in",
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "By proceeding, you agree to the Terms and Conditions and Privacy Policy.",
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
