
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'supabase_api_service.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _deptController;
  late TextEditingController _skillsController;
  File? _avatarFile;
  bool loading = true;
  String? error;
  String userId = 'me';
  String matricNumber = '';
  int projectsCompleted = 0;
  String examStatus = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _deptController = TextEditingController();
    _skillsController = TextEditingController();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      final response = await api.getUserProfile(userId);
      // Fetch completed projects
      final projects = await api.getProjects();
      final completed = projects.where((p) => p['student_id'] == userId && p['status'] == 'completed').length;
      setState(() {
        _nameController.text = response?['name'] ?? '';
        _deptController.text = response?['department'] ?? '';
        _skillsController.text = response?['skills'] ?? '';
        matricNumber = response?['matric_number'] ?? '';
        projectsCompleted = completed;
        examStatus = (response?['exam_passed'] == true || response?['exam_status'] == 'passed') ? 'Verified' : 'Not Verified';
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() { loading = true; });
    try {
      final api = SupabaseApiService();
      final body = {
        'name': _nameController.text,
        'department': _deptController.text,
        'skills': _skillsController.text,
      };
      await api.updateUserProfile(userId, body);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.updateUser(
        name: _nameController.text,
        role: userProvider.role,
      );
      setState(() { loading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated Successfully!")),
      );
    } catch (e) {
      setState(() { loading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );
    }
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _avatarFile = File(picked.path);
      });
      // TODO: Upload avatar to backend if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF8E24AA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
                : Column(
                    children: [
                      const SizedBox(height: 60),
                      _buildProfileHeader(),
                      const SizedBox(height: 20),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(40),
                              topRight: Radius.circular(40),
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Personal Information", 
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                                const SizedBox(height: 20),
                                _editField("Full Name", _nameController),
                                _editField("Department", _deptController),
                                _editField("My Skills (Comma separated)", _skillsController),
                                const SizedBox(height: 30),
                                const Text("Academic Stats", 
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                                const SizedBox(height: 15),
                                _statRow("Matric Number", matricNumber.isNotEmpty ? matricNumber : "-"),
                                _statRow("Projects Completed", projectsCompleted.toString()),
                                _statRow("Exam Status", examStatus.isNotEmpty ? examStatus : "Not Verified"),
                                const SizedBox(height: 40),
                                _buildSaveButton(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickAvatar,
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white24,
            backgroundImage: _avatarFile != null ? FileImage(_avatarFile!) : null,
            child: _avatarFile == null
                ? const Icon(Icons.person, size: 60, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(height: 10),
        Consumer<UserProvider>(
          builder: (context, userProvider, _) => Column(
            children: [
              Text(userProvider.name,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text(userProvider.role,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text("Tap avatar to change", style: TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _editField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF4A148C))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A148C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: _saveProfile,
        child: const Text("Save Changes", 
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}