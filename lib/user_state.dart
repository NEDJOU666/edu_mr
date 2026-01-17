
class UserState {
  static String name = "User Name";
  static String email = "";
  static String role = "Student"; // Options: Student, Teacher, Company
  static bool isVerified = false;
  static int examScore = 0;

  static void updateUser({required String newName, required String newEmail, required String newRole}) {
    name = newName;
    email = newEmail;
    role = newRole;
  }
}