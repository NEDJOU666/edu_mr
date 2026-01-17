import 'package:flutter/material.dart';
import 'user_state.dart';

class UserProvider extends ChangeNotifier {
  String name = UserState.name;
  String email = UserState.email;
  String role = UserState.role;
  bool isVerified = UserState.isVerified;
  int examScore = UserState.examScore;

  void updateUser({String? name, String? email, String? role, bool? isVerified, int? examScore}) {
    if (name != null) this.name = name;
    if (email != null) this.email = email;
    if (role != null) this.role = role;
    if (isVerified != null) this.isVerified = isVerified;
    if (examScore != null) this.examScore = examScore;
    notifyListeners();
  }

  void reset() {
    name = '';
    email = '';
    role = '';
    isVerified = false;
    examScore = 0;
    notifyListeners();
  }
}
