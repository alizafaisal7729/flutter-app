import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/app_user.dart';

// ==================== USERS LIST PAGE ====================
class UsersListPage extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  final dynamic userPhoto;

  const UsersListPage({
    super.key,
    this.userName,
    this.userEmail,
    this.userPhoto,
  });

  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  final firestore = FirestoreService();

  // ✅ USER AVATAR BUILDER (Moved outside build for clean structure)
  Widget _buildUserAvatar(AppUser user) {
    String firstName = user.firstName ?? '';
    String lastName = user.lastName ?? '';

    // Make initials from first and last name
    String initials = (firstName.isNotEmpty || lastName.isNotEmpty)
        ? (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '')
        : 'NN';
    initials = initials.toUpperCase();

    // ✅ If photo exists, show image
    if (user.photoUrl != null && user.photoUrl!.isNotEmpty) {
      return CircleAvatar(
        backgroundImage: NetworkImage(user.photoUrl!),
      );
    }

    // ✅ Otherwise, show initials
    return CircleAvatar(
      backgroundColor: const Color(0xFF6A11CB),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  // ==================== EDIT USER DIALOG ====================
  Future<void> _showEditDialog(AppUser user) async {
    final emailCtrl = TextEditingController(text: user.email);
    final passCtrl = TextEditingController(text: user.passwordHash);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: "Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newEmail = emailCtrl.text.trim();
              final newPass = passCtrl.text.trim();

              if (newEmail.isEmpty || newPass.isEmpty) return;

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.id)
                  .update({
                'email': newEmail,
                'passwordHash': newPass,
              });

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("User updated successfully!")),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ==================== DELETE USER CONFIRMATION ====================
  Future<void> _confirmDelete(AppUser user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete ${user.email}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await firestore.deleteUser(user.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${user.email} deleted")),
      );
    }
  }

  // ==================== MAIN BUILD ====================
  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser; // 👈 Logged-in user

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Users"),
        backgroundColor: const Color(0xFF6A11CB),
      ),

      // ==================== SIDEBAR / DRAWER ====================
      drawer: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser?.uid ?? 'dummyUser')
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Drawer(
              child: Center(child: CircularProgressIndicator()),
            );
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>?;

          // ✅ Get Firestore data safely
          String firstName = userData?['firstName'] ?? '';
          String lastName = userData?['lastName'] ?? '';
          String name = (firstName + ' ' + lastName).trim().isEmpty
              ? 'No Name'
              : '$firstName $lastName';
          String email = userData?['email'] ?? 'No Email';
          String? imageUrl = userData?['photoUrl'];

          // ✅ If no image, show initials
          String initials = (firstName.isNotEmpty || lastName.isNotEmpty)
              ? (firstName.isNotEmpty ? firstName[0] : '') +
              (lastName.isNotEmpty ? lastName[0] : '')
              : 'NN';
          initials = initials.toUpperCase();

          return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  accountName: Text(name),
                  accountEmail: Text(email),
                  currentAccountPicture: imageUrl != null && imageUrl.isNotEmpty
                      ? CircleAvatar(
                    backgroundImage: NetworkImage(imageUrl),
                  )
                      : CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Color(0xFF6A11CB),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // ✅ Edit Profile Option
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: const Text('Edit Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/editProfile');
                  },
                ),

                const Divider(),

                // ✅ Logout Button
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Log Out',
                      style: TextStyle(color: Colors.red)),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),

      // ==================== USERS LIST BODY ====================
      body: StreamBuilder<List<AppUser>>(
        stream: firestore.getUsers(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!;

          // ✅ Exclude current logged-in user
          final otherUsers = users
              .where((u) => currentUser == null || u.id != currentUser.uid)
              .toList();

          if (otherUsers.isEmpty) {
            return const Center(child: Text("No other users found."));
          }

          return ListView.builder(
            itemCount: otherUsers.length,
            itemBuilder: (context, index) {
              final u = otherUsers[index];
              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                elevation: 2,
                child: ListTile(
                  leading: _buildUserAvatar(u),
                  title: Text(
                    '${u.firstName ?? ''} ${u.lastName ?? ''}'.trim().isEmpty
                        ? u.email
                        : '${u.firstName!} ${u.lastName!}',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(u.email),
                      const SizedBox(height: 2),
                      Text(
                        "Password Hash: ${u.passwordHash ?? ''}",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditDialog(u),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _confirmDelete(u),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
