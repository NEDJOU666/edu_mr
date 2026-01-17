import 'package:flutter/material.dart';

// Import all your pages
import 'login_page.dart';
import 'signup_page.dart';
import 'dashboard_page.dart';
import 'company_dashboard.dart';
import 'teacher_dashboard.dart';
import 'marketplace_page.dart';
import 'project_details_page.dart';
import 'exam_page.dart';
import 'workspace_page.dart';
import 'create_gig_page.dart';
import 'applicants_page.dart';
import 'review_page.dart';
import 'wallet_page.dart';
import 'idea_generator_page.dart';
import 'chat_page.dart'; 
import 'team_collaboration_page.dart';
import 'profile_page.dart';
import 'onboarding_page.dart';

class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String companyDashboard = '/company';
  static const String teacherDashboard = '/teacher';
  static const String marketplace = '/marketplace';
  static const String projectDetails = '/project-details';
  static const String exam = '/exam';
  static const String workspace = '/workspace';
  static const String createGig = '/create-gig';
  static const String applicants = '/applicants';
  static const String review = '/review';
  static const String wallet = '/wallet';
  static const String chat = '/chat';
  static const String generator = '/generator';
  static const String collaborate = '/collaborate';
  static const String profile = '/profile'; // Added Profile Route Name

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      onboarding: (context) => const OnboardingPage(),
      login: (context) => const LoginPage(),
      signup: (context) => const SignupPage(),
      dashboard: (context) => const DashboardPage(),
      companyDashboard: (context) => const CompanyDashboard(),
      teacherDashboard: (context) => const TeacherDashboard(),
      marketplace: (context) => MarketplacePage(),
      projectDetails: (context) =>  ProjectDetailsPage(),
      exam: (context) => const ExamPage(),
      workspace: (context) =>  WorkspacePage(),
      createGig: (context) => const CreateGigPage(),
      applicants: (context) =>  ApplicantsPage(),
      review: (context) => const ReviewPage(),
      wallet: (context) => const WalletPage(),
      generator: (context) => const IdeaGeneratorPage(), 
      chat: (context) => const ChatPage(), 
      collaborate: (context) => const TeamCollaborationPage(),
      profile: (context) => const ProfilePage(),
    };
  }
}