import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Account Settings"), backgroundColor: Colors.purple),
      body: const Center(child: Text("Profile and Notification Settings")),
    );
  }
}