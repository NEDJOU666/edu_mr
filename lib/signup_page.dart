import 'package:flutter/material.dart';
import 'app_routes.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'supabase_api_service.dart';
import 'secure_storage_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:easy_localization/easy_localization.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
      bool _showPassword = false;
      bool _showConfirmPassword = false;
    bool isValidEmail(String email) {
      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
        return emailRegex.hasMatch(email);
    }

    bool isStrongPassword(String password) {
      // At least 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char
        final strongRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#\$&*~]).{8,}$');
      return strongRegex.hasMatch(password);
    }
  String selectedRole = "Student"; 
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController deptController = TextEditingController();
  final TextEditingController matricController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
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
        title: const Text('Sign Up', style: TextStyle(color: Colors.white)),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 80),
              const Icon(Icons.group_add, size: 80, color: Colors.white),
              Text(
                tr('join_as', namedArgs: {'role': tr('role_${selectedRole.toLowerCase()}')}),
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    _roleTab(tr('role_student')),
                    _roleTab(tr('role_teacher')),
                    _roleTab(tr('role_company')),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              _inputField(tr('name'), Icons.person_outline, nameController),
              const SizedBox(height: 15),
              _inputField(tr('email'), Icons.email_outlined, emailController),
              const SizedBox(height: 15),
              if (selectedRole == "Student") ...[
                _inputField(tr('department'), Icons.school_outlined, deptController),
                const SizedBox(height: 15),
                _inputField(tr('matric'), Icons.badge_outlined, matricController),
                const SizedBox(height: 15),
              ],
              _inputField(tr('password'), Icons.lock_outline, passwordController, isPass: true, showPassword: _showPassword, onToggle: () => setState(() => _showPassword = !_showPassword)),
              const SizedBox(height: 15),
              _inputField('Confirm Password', Icons.lock_outline, confirmPasswordController, isPass: true, showPassword: _showConfirmPassword, onToggle: () => setState(() => _showConfirmPassword = !_showConfirmPassword)),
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
                    if (passwordController.text != confirmPasswordController.text) {
                      Fluttertoast.showToast(msg: 'Passwords do not match', backgroundColor: Colors.red);
                      return;
                    }
                    await _handleSignup();
                  },
                  child: Text(tr('signup'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                child: Text(tr('already_have_account'), style: const TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignup() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final dept = deptController.text.trim();
    final matric = matricController.text.trim();
    if (name.isEmpty || email.isEmpty || password.isEmpty ||
        (selectedRole == 'Student' && (dept.isEmpty || matric.isEmpty))) {
      Fluttertoast.showToast(msg: 'Please fill all required fields.', backgroundColor: Colors.red);
      return;
    }
    if (!isValidEmail(email)) {
      Fluttertoast.showToast(msg: 'Please enter a valid email address.', backgroundColor: Colors.red);
      return;
    }
    if (!isStrongPassword(password)) {
      Fluttertoast.showToast(msg: 'Password must be at least 8 characters and include uppercase, lowercase, number, and special character.', backgroundColor: Colors.red);
      return;
    }
    EasyLoading.show(status: 'Signing up...');
    try {
      final response = await _apiService.signUp(
        email,
        password,
        data: {
          'name': name,
          'role': selectedRole,
          if (selectedRole == 'Student') ...{
            'department': dept,
            'matric': matric,
          },
        },
      );
      final user = response.user;
      final result = user != null ? {
        'name': user.userMetadata?['name'] ?? '',
        'email': user.email,
        'role': user.userMetadata?['role'] ?? selectedRole,
        'token': response.session?.accessToken,
      } : {};
      Provider.of<UserProvider>(context, listen: false).updateUser(
        name: result['name'] ?? '',
        email: result['email'] ?? '',
        role: result['role'] ?? selectedRole,
      );
      // Store sensitive data securely
      await SecureStorageService.write('email', result['email'] ?? '');
      await SecureStorageService.write('role', result['role'] ?? selectedRole);
      if (result['token'] != null) {
        await SecureStorageService.write('token', result['token']);
      }
      EasyLoading.dismiss();
      Fluttertoast.showToast(msg: 'Signup successful!');
      final userRole = result['role'] ?? selectedRole;
      if (userRole == "Student") {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      } else if (userRole == "Company") {
        Navigator.pushReplacementNamed(context, AppRoutes.companyDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.teacherDashboard);
      }
    } catch (e) {
      EasyLoading.dismiss();
      Fluttertoast.showToast(msg: 'Signup failed: ${e.toString()}', backgroundColor: Colors.red);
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
  Widget _inputField(String hint, IconData icon, TextEditingController controller, {bool isPass = false, bool showPassword = false, VoidCallback? onToggle}) {
    return TextField(
      controller: controller,
      obscureText: isPass && !showPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        suffixIcon: isPass
            ? IconButton(
                icon: Icon(
                  showPassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white70,
                ),
                onPressed: onToggle,
              )
            : null,
      ),
    );
  }
}