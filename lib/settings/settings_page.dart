import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bet_on_yourself/ranking/leaderboard_repository.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _nameController = TextEditingController();
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    if (user != null) {
      _nameController.text = user!.displayName ?? '';
    }
  }

  Future<void> _updateName() async {
    if (user == null) return;
    await user!.updateDisplayName(_nameController.text.trim());
    await LeaderboardRepository()
        .createUserProfile(user!, name: _nameController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Profile Updated!")));
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F7),
        appBar: AppBar(
            title: const Text('SETTINGS'), backgroundColor: Colors.transparent),
        body: const Center(
            child: Text('Login to access settings',
                style: TextStyle(color: Colors.black))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('SETTINGS',
            style: TextStyle(
                letterSpacing: 2,
                color: Colors.black,
                fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text("PROFILE",
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.5)),
          const SizedBox(height: 10),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Display Name',
              filled: true,
              fillColor: Colors.white,
              labelStyle: const TextStyle(color: Colors.grey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.black),
                onPressed: _updateName,
              ),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            style: const TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 12),
          Text("Email: ${user!.email}",
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 40),
          const Text("ACCOUNT",
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.5)),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.grey[200], // Light grey background
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Sign Out",
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: _signOut,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ],
      ),
    );
  }
}
