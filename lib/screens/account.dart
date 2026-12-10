import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() {
    return _AccountScreenState();
  }
}

class _AccountScreenState extends State<AccountScreen> {
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Color(0xFF151D32);
  static const Color primary = Color.fromARGB(255, 0, 140, 255);
  static const Color muted = Color(0xFF9BA8C2);

  final AuthService _authService = AuthService.instance;
  final StorageService _storageService = StorageService.instance;

  bool isLoading = false;

  User? get currentUser => _authService.currentUser;

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: error ? Colors.red : surface),
        ),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
      ),
    );
  }

  Future<Map<String, dynamic>> loadProfile() async {
    return _storageService.loadProfile(currentUser?.uid);
  }

  Future<void> signOut() async {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("logout"),
        content: Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 16, color: Colors.white),
            children: [
              const TextSpan(text: "Are you sure you want to logout from "),
              TextSpan(
                text: '${FirebaseAuth.instance.currentUser?.displayName}',
                style: const TextStyle(
                  color: Color.fromARGB(255, 0, 140, 255),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(text: "?"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 0, 140, 255),
            ),
            onPressed: isLoading
                ? null
                : () async {
                    if (isLoading) return;

                    setState(() => isLoading = true);

                    try {
                      await _authService.signOut();

                      if (!mounted) return;

                      Navigator.of(context).popUntil((route) => route.isFirst);
                    } on FirebaseAuthException catch (e) {
                      if (!mounted) return;

                      showMessage(
                        e.message ?? 'Unable to sign out. Please try again.',
                        error: true,
                      );
                    } catch (e) {
                      if (!mounted) return;

                      showMessage(
                        'Something went wrong. Please try again.',
                        error: true,
                      );
                    } finally {
                      if (mounted) {
                        setState(() => isLoading = false);
                      }
                    }
                  },
            child: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("ok", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> deleteAccount() async {
    final user = currentUser;

    if (user == null || isLoading) return;

    final passwordController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Delete Account?',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'This action permanently deletes your account '
                'and associated application records.',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Enter your password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      passwordController.dispose();
      return;
    }

    final password = passwordController.text.trim();
    passwordController.dispose();

    if (password.isEmpty) {
      showMessage('Please enter your password.', error: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      await _authService.deleteAccount(user, password);

      if (!mounted) return;

      showMessage('Account deleted successfully.');

      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      String message;

      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        message = 'Incorrect password.';
      } else if (e.code == 'requires-recent-login') {
        message = 'Please sign in again and retry.';
      } else {
        message = e.message ?? 'Account deletion failed.';
      }

      showMessage(message, error: true);
    } on FirebaseException catch (e) {
      showMessage('Firestore error: ${e.message ?? e.code}', error: true);
    } catch (_) {
      showMessage('Unable to delete account.', error: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('Account'),
          backgroundColor: background,
        ),
        body: const Center(
          child: Text(
            'Please sign in to continue.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("assets/images/background.png", fit: BoxFit.cover),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    profileCard(user),
                    const SizedBox(height: 22),

                    FutureBuilder<Map<String, dynamic>>(
                      future: loadProfile(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(25),
                              child: CircularProgressIndicator(
                                color: Color.fromARGB(255, 0, 140, 255),
                              ),
                            ),
                          );
                        }

                        return detailsCard(snapshot.data ?? {}, user);
                      },
                    ),

                    const SizedBox(height: 22),
                    actionCard(),
                    const SizedBox(height: 25),

                    const Text(
                      'Your account is protected by Firebase Authentication.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget profileCard(User user) {
    final name = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : 'Student';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [primary, Colors.blueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Colors.black,
            child: Text(
              name[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  user.email ?? 'Email unavailable',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'STUDENT ACCOUNT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_user_outlined,
            color: Colors.white70,
            size: 26,
          ),
        ],
      ),
    );
  }

  Widget detailsCard(Map<String, dynamic> profile, User user) {
    String value(dynamic data, String? fallback) {
      final text = data?.toString().trim() ?? '';

      if (text.isNotEmpty) return text;

      if (fallback != null && fallback.trim().isNotEmpty) {
        return fallback.trim();
      }

      return 'Not provided';
    }

    return infoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(Icons.person_outline, 'Personal Information'),
          const SizedBox(height: 22),

          detailRow('Full Name', value(profile['name'], user.displayName)),
          detailRow('Email Address', value(profile['email'], user.email)),
          detailRow('Account Role', value(profile['role'], 'student')),
          detailRow('User ID', user.uid),

          const Text(
            'Your exam and application information can be viewed '
            'from your student dashboard.',
            style: TextStyle(color: primary, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: const TextStyle(
              color: Color(0xFFEAF0FF),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionCard() {
    return infoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sectionHeading(Icons.settings_outlined, 'Account Actions'),
          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: isLoading ? null : signOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          const SizedBox(height: 13),

          OutlinedButton.icon(
            onPressed: isLoading ? null : deleteAccount,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete Account Permanently'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFF7585),
              side: const BorderSide(color: Color(0x66FF7585)),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: child,
    );
  }

  Widget sectionHeading(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: primary, size: 22),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFEAF0FF),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
