import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'screens/loginpage.dart';
import 'screens/adminpage.dart';
import 'screens/studentpage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase before running the application.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, stackTrace) {
    debugPrint('Firebase initialization error: $e');
    debugPrintStack(stackTrace: stackTrace);

    rethrow;
  }

  runApp(const ExamPortalApp());
}

class ExamPortalApp extends StatelessWidget {
  const ExamPortalApp({super.key});
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Colors.black;
  static const Color primary = Color.fromARGB(255, 0, 140, 255);
  static const Color secondary = Color(0xFF43D9C5);
  static const Color error = Color(0xFFFF6B7A);
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExaRegPort',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: secondary,
          surface: surface,
          error: error,
        ),
        cardColor: surface,
        dividerColor: Colors.white12,
        fontFamily: 'Poppins',
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          labelStyle: const TextStyle(color: Color(0xFFADB8D0)),
          hintStyle: const TextStyle(color: Color(0xFF7F8AA5)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: AuthService.instance.authStateChanges,
        builder: (context, snapshot) {
          // Authentication loading state.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Handle authentication stream errors.
          if (snapshot.hasError) {
            debugPrint('Authentication stream error: ${snapshot.error}');

            return const LoginPage();
          }

          final user = snapshot.data;

          // User is not authenticated.
          if (user == null) {
            return const LoginPage();
          }

          // Verify whether the authenticated user is an admin.
          return FutureBuilder<bool>(
            future: AuthService.instance.isAdmin(user),
            builder: (context, adminSnapshot) {
              // Admin verification loading state.
              if (adminSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // Admin verification error / network failure.
              if (adminSnapshot.hasError) {
                debugPrint('Admin verification error: ${adminSnapshot.error}');

                return Scaffold(
                  extendBodyBehindAppBar: true,
                  extendBody: true,
                  body: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage('assets/images/background.png'),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Center(
                          child: Icon(
                            Icons.wifi_off,
                            color: Color.fromARGB(255, 0, 140, 255),
                            size: 50,
                          ),
                        ),
                        const Text(
                          "check your internet connection",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Admin verification completed.
              final isAdmin = adminSnapshot.data;

              if (isAdmin == true) {
                return const AdminPage();
              }

              // Preserve the existing student navigation.
              return const StudentPage();
            },
          );
        },
      ),
    );
  }
}
