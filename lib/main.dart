import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'app_routes.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Only import firebase_messaging if not web
// ignore: avoid_web_imports
import 'package:firebase_messaging/firebase_messaging.dart';
// Only import firebase_messaging if not web
// ignore: avoid_web_imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
    await Supabase.initialize(
      url: 'https://jkzytgyjtoxxfcbsozxr.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imprenl0Z3lqdG94eGZjYnNvenhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg1MjY2NTUsImV4cCI6MjA4NDEwMjY1NX0.Ru3-cmyK3Hou_cg8gu2cNscxr3_N71O_qGbk8pyBFcA',
    );
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "YOUR_API_KEY",
        authDomain: "YOUR_AUTH_DOMAIN",
        projectId: "YOUR_PROJECT_ID",
        storageBucket: "YOUR_STORAGE_BUCKET",
        messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
        appId: "YOUR_APP_ID",
        measurementId: "YOUR_MEASUREMENT_ID", // optional
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  if (!kIsWeb) {
    // Request notification permissions (iOS)
    await FirebaseMessaging.instance.requestPermission();

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // You can show a dialog, snackbar, or notification here
      debugPrint('Received a foreground message: [32m${message.notification?.title}[0m');
    });
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('fr')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const EduMRRoot(),
    ),
  );
}

class EduMRRoot extends StatelessWidget {
  const EduMRRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: const EduMRApp(),
    );
  }
}

class EduMRApp extends StatelessWidget {
  const EduMRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Edu-MR Mobile',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        primaryColor: const Color(0xFF4A148C),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18.0),
          bodyMedium: TextStyle(fontSize: 16.0),
          titleLarge: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        colorScheme: ColorScheme.highContrastLight(
          primary: const Color(0xFF4A148C),
          secondary: Colors.purpleAccent,
        ),
      ),
      initialRoute: AppRoutes.onboarding,
      routes: AppRoutes.getRoutes(),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: EasyLoading.init(),
    );
  }
}