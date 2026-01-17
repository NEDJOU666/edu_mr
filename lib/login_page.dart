import 'package:flutter/material.dart';
import 'app_routes.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'supabase_api_service.dart';
import 'secure_storage_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:easy_localization/easy_localization.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String selectedRole = "Student"; // Matches the default tab in your image
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
    final SupabaseApiService _apiService = SupabaseApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Login', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF8E24AA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.rocket_launch, size: 80, color: Colors.white),
              const Text(
                "EDU-MR",
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              Text(
                'education_meets_marketplace'.tr(),
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _roleTab(tr('role_student')),
                  const SizedBox(width: 10),
                  _roleTab(tr('role_teacher')),
                  const SizedBox(width: 10),
                  _roleTab(tr('role_company')),
                ],
              ),
              const SizedBox(height: 25),
              _inputField(tr('email'), Icons.email_outlined, _emailController),
              const SizedBox(height: 15),
              _inputField(tr('password'), Icons.lock_outline, _passwordController, isPass: true),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6A1B9A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () async {
                    await _handleLogin();
                  },
                  child: Text(tr('login'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.signup),
                child: Text(
                  tr('dont_have_account'),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter both email and password.', backgroundColor: Colors.red);
      return;
    }
    EasyLoading.show(status: 'Logging in...');
    try {
      final response = await _apiService.signIn(email, password);
      final user = response.user;
      if (user == null) {
        throw Exception('Invalid credentials');
      }
      // Optionally fetch user profile from Supabase if you store extra info
      // For now, just use email and default role
      Provider.of<UserProvider>(context, listen: false).updateUser(
        email: user.email ?? '',
        name: user.userMetadata?['name'] ?? '',
        role: selectedRole,
      );
      await SecureStorageService.write('email', user.email ?? '');
      await SecureStorageService.write('role', selectedRole);
      if (response.session?.accessToken != null) {
        await SecureStorageService.write('token', response.session!.accessToken);
      }
      EasyLoading.dismiss();
      Fluttertoast.showToast(msg: 'Login successful!');
      final userRole = selectedRole;
      if (userRole == "Student") {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      } else if (userRole == "Company") {
        Navigator.pushReplacementNamed(context, AppRoutes.companyDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.teacherDashboard);
      }
    } catch (e) {
      EasyLoading.dismiss();
      Fluttertoast.showToast(msg: 'Login failed: ${e.toString()}', backgroundColor: Colors.red);
    }
  }

  // UI Helper: Role Tabs
  Widget _roleTab(String role) {
    bool isSelected = selectedRole == role || selectedRole == _roleKeyFromLabel(role);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedRole = _roleKeyFromLabel(role)),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            role,
            style: TextStyle(
              color: isSelected ? const Color(0xFF6A1B9A) : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  String _roleKeyFromLabel(String label) {
    if (label == tr('role_student')) return 'Student';
    if (label == tr('role_teacher')) return 'Teacher';
    if (label == tr('role_company')) return 'Company';
    return label;
  }

  // UI Helper: Input Field
  Widget _inputField(String hint, IconData icon, TextEditingController controller, {bool isPass = false}) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}