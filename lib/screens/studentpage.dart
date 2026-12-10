import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'halltickets.dart';
import 'registerpage.dart';
import 'account.dart';

class StudentPage extends StatefulWidget {
  const StudentPage({super.key});

  @override
  State<StudentPage> createState() {
    return _StudentPageState();
  }
}

class _StudentPageState extends State<StudentPage>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? user;

  late AnimationController _controller;
  late Animation<double> fadeAnim;

  static const Color _accentColor = Color.fromARGB(255, 0, 140, 255);
  static const Color _panelColor = Color(0xFF151D32);
  static const Color _pageColor = Color(0xFF0B1020);
  static const Color _overlayColor = Color.fromARGB(198, 12, 20, 31);

  @override
  void initState() {
    super.initState();
    loadUser();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> loadUser() async {
    final authUser = FirebaseAuth.instance.currentUser;

    if (authUser == null) return;

    try {
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(authUser.uid)
          .get();

      if (mounted && profile.exists) {
        setState(() {
          user = profile.data();
        });
      }
    } catch (error) {
      debugPrint('Unable to load student profile: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load your profile.')),
      );
    }
  }

  void go(String exam, String img) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString("exam", exam);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegisterPage(img: img)),
    );
  }

  Widget buildCard(
    String title,
    IconData icon,
    String desc,
    bool isMobile,
    String imgSrc,
    double cardWidth,
  ) {
    return GestureDetector(
      onTap: () => go(title, imgSrc),
      child: SizedBox(
        width: cardWidth,
        height: 190,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _panelColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white12),
            image: DecorationImage(
              image: AssetImage(imgSrc),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(
                color: Color.fromARGB(255, 0, 140, 255),
                blurRadius: 8,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(180),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 38, color: Colors.black),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFF80C4FF),
                        Color(0xFF4DADFF),
                        Color(0xFF008CFF),
                        Color(0xFF006FCC),
                        Color(0xFF004C99),
                        Color(0xFF004C99),
                        Color(0xFF006FCC),
                        Color(0xFF008CFF),
                        Color(0xFF4DADFF),
                        Color(0xFF80C4FF),
                      ],
                    ),
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget modernButton(String text, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: color != null
                ? [color, color.withValues(alpha: 0.8)]
                : [Colors.blueAccent, _accentColor],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildFeature(IconData icon, String text, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _accentColor, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLeftPanel(bool isMobile, Uint8List? imageBytes) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      decoration: BoxDecoration(
        borderRadius: isMobile
            ? const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              )
            : const BorderRadius.only(
                topLeft: Radius.circular(28),
                bottomLeft: Radius.circular(28),
              ),
        color: _accentColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.school_rounded, color: Colors.black, size: 58),
              const SizedBox(width: 13),
              Expanded(
                child: RichText(
                  textAlign: TextAlign.start,
                  text: TextSpan(
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                      fontSize: 20,
                    ),
                    children: [
                      TextSpan(
                        text: 'Welcome to ',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: 'Exa',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                        ),
                      ),
                      TextSpan(
                        text: 'Reg',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                        ),
                      ),
                      TextSpan(
                        text: 'Port !   -   ',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                        ),
                      ),
                      TextSpan(
                        text:
                            '${FirebaseAuth.instance.currentUser?.displayName?.toUpperCase()}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          if (user != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: Colors.white,
                    backgroundImage: imageBytes != null
                        ? MemoryImage(imageBytes)
                        : null,
                    child: imageBytes == null
                        ? const Icon(Icons.person, size: 33, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome Back",
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          user!['name'] ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          user!['email'] ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 30),
          const Text(
            "Choose Your Exam",
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              height: 1.15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "Register for national entrance and government examinations using the required fields below.",
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 26),
          buildFeature(
            Icons.email_outlined,
            "register with you actual email id you use to get login to this account",
            isMobile,
          ),
          buildFeature(
            Icons.list_alt_outlined,
            "full every field during the registration process appropriately",
            isMobile,
          ),
          buildFeature(
            Icons.download_done_outlined,
            "Download Hall Ticket Anytime",
            isMobile,
          ),
          buildFeature(
            Icons.picture_as_pdf_outlined,
            "once everything in the registration, you can download the Hall Titket in PDF format",
            isMobile,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget buildRightPanel(bool isMobile) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Available Exams",
            style: TextStyle(
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.bold,
              color: Color(0xFFEAF0FF),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            "Select an examination category to continue your registration.",
            style: TextStyle(
              color: _accentColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final double spacing = 36;
              final double cardWidth = constraints.maxWidth >= 570
                  ? (constraints.maxWidth - spacing) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  buildCard(
                    "JEE",
                    Icons.engineering_rounded,
                    "Engineering Entrance Examination",
                    isMobile,
                    "assets/images/jee.png",
                    cardWidth,
                  ),
                  buildCard(
                    "NEET",
                    Icons.medical_services_rounded,
                    "Medical Entrance Examination",
                    isMobile,
                    "assets/images/neet.png",
                    cardWidth,
                  ),
                  buildCard(
                    "GOVT",
                    Icons.account_balance_rounded,
                    "Government Recruitment Exams",
                    isMobile,
                    "assets/images/govt.png",
                    cardWidth,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 36),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _panelColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B67F1).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.confirmation_number_outlined,
                        color: _accentColor,
                      ),
                    ),
                    const SizedBox(width: 13),
                    const Expanded(
                      child: Text(
                        "Hall Ticket",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEAF0FF),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                const Text(
                  "View your registered examinations, download hall tickets, or cancel registrations.",
                  style: TextStyle(
                    color: _accentColor,
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 21),
                modernButton("View Your Registrations", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HallTicketsPage()),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Uint8List? imageBytes;

    if (user != null && user!['photo'] != null) {
      try {
        imageBytes = base64Decode(user!['photo']);
      } catch (_) {}
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
              fontStyle: FontStyle.italic,
            ),
            children: [
              TextSpan(
                text: 'Exa',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: 'Reg',
                style: const TextStyle(
                  color: Color.fromARGB(255, 0, 140, 255),
                  fontWeight: FontWeight.w900,
                  backgroundColor: Color.fromARGB(198, 12, 20, 31),
                ),
              ),
              TextSpan(
                text: 'Port',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountScreen()),
              );
            },
            child: Container(
              height: 38,
              width: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white),
              ),
              child: Text(
                FirebaseAuth.instance.currentUser?.displayName
                            ?.trim()
                            .isNotEmpty ==
                        true
                    ? FirebaseAuth.instance.currentUser!.displayName!
                          .trim()[0]
                          .toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: _accentColor,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: _overlayColor),
              onPressed: () async {
                final shouldExit = await showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    title: const Text("Logout"),
                    content: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        children: [
                          const TextSpan(
                            text: "Are you sure you want to logout from ",
                          ),
                          TextSpan(
                            text:
                                '${FirebaseAuth.instance.currentUser?.displayName}',
                            style: const TextStyle(
                              color: _accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(text: "?"),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("cancel"),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accentColor,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          "ok",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
                if (shouldExit == true) {
                  SystemNavigator.pop();
                }
              },
            ),
          ),
        ],
      ),
      backgroundColor: _pageColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("assets/images/background.png", fit: BoxFit.cover),
          FadeTransition(
            opacity: fadeAnim,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isWideScreen = constraints.maxWidth >= 900;
                  final EdgeInsets pagePadding = EdgeInsets.all(
                    isWideScreen ? 24 : 14,
                  );

                  return SingleChildScrollView(
                    padding: pagePadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight - pagePadding.vertical)
                                .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: _overlayColor,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 30,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                            ),
                            child: isWideScreen
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: buildLeftPanel(
                                          false,
                                          imageBytes,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 7,
                                        child: buildRightPanel(false),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      buildLeftPanel(true, imageBytes),
                                      buildRightPanel(true),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
