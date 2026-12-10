import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'studentpage.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({required this.img, super.key});

  final String img;

  @override
  State<RegisterPage> createState() {
    return _RegisterPageState();
  }
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService.instance;
  final StorageService _storageService = StorageService.instance;
  String? exam;

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final mobileCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  String? gender;
  String? centre;
  String? status;
  String? category;

  String address = "";

  Uint8List? imageFile;

  bool isLoading = false;

  late AnimationController _animController;
  late Animation<double> fade;
  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();

    loadExam();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    fade = CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(_animController);

    _animController.forward();
  }

  Future<void> loadExam() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;
    setState(() {
      exam = prefs.getString("exam");
      if (exam != "GOVT" && exam != "JEE" && exam != "NEET") {
        category = null;
      }
    });
  }

  void setAddress(String? value) {
    if (!mounted) return;
    setState(() {
      centre = value;

      if (value == "Anna University") {
        address = "Guindy, Sardar Patel Road, Chennai, Tamil Nadu – 600025";
      } else if (value == "University of Madras") {
        address = "Chepauk, Triplicane, Chennai, Tamil Nadu – 600005";
      } else if (value == "SRM Institute of Science and Technology") {
        address =
            "Potheri, SRM Nagar, Kattankulathur, Chengalpattu District, Tamil Nadu – 603203";
      } else {
        address = "";
      }
      addressCtrl.text = address;
    });
  }

  Future<void> pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 700,
        maxHeight: 700,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.length > 650 * 1024) {
        if (!mounted) return;
        showFail("The selected photo is too large. Choose a smaller image.");
        return;
      }
      if (!mounted) return;

      setState(() {
        imageFile = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      showFail("Could not load the selected photo. Please try another image.");
    }
  }

  Future<void> register() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    final String name = nameCtrl.text.trim();
    final String email = emailCtrl.text.trim();
    final String age = ageCtrl.text.trim();
    final String mobile = mobileCtrl.text.trim();
    final String dob = dobCtrl.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        age.isEmpty ||
        mobile.isEmpty ||
        dob.isEmpty ||
        status == null ||
        centre == null ||
        gender == null ||
        exam == null ||
        exam!.trim().isEmpty) {
      showFail("Fill all required fields");
      return;
    }

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(email)) {
      showFail("Enter a valid email address");
      return;
    }

    if (!RegExp(r'^\d{7,15}$').hasMatch(mobile)) {
      showFail("Enter a valid mobile number (7 to 15 digits)");
      return;
    }

    if (imageFile == null) {
      showFail("Upload photo");
      return;
    }

    final parsedAge = int.tryParse(age);
    if (parsedAge == null || parsedAge < 18 || parsedAge > 100) {
      showFail("Enter a valid age (18 to 100)");
      return;
    }

    if (category == null || category!.isEmpty) {
      showFail("Select category");
      return;
    }

    // Firebase Authentication: Get the signed-in user.
    final authUser = _authService.currentUser;

    if (authUser == null) {
      showFail("Please sign in again.");
      return;
    }

    // Firebase Authentication: Verify the signed-in email.
    if (!_authService.matchesSignedInEmail(email)) {
      showFail("Use the same email address as your signed-in account.");
      return;
    }

    // Registration data remains unchanged.
    final userData = <String, dynamic>{
      "uid": authUser.uid,
      "name": name,
      "email": email,
      "exam": exam,
      "age": parsedAge,
      "mobile": mobile,
      "status": status,
      "category": category,
      "photo": base64Encode(imageFile!),
      "dob": dob,
      "gender": gender,
      "centre": centre,
      "address": address,
    };

    try {
      // Firebase Firestore registration is handled by StorageService.
      await _storageService.registerExam(authUser.uid, exam!, userData);

      if (!mounted) return;

      showSuccess("Registered Successfully!");
    } catch (error) {
      if (!mounted) return;

      if (error.toString().contains("ALREADY_REGISTERED")) {
        showFail("You have already registered for this examination.");
      } else {
        showFail("Registration failed. Please try again.");
      }
    }
  }

  void showFail(String msg) {
    if (!mounted) return;
    setState(() => isLoading = false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("Action Failed"),
        content: Text(msg),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 0, 140, 255),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void showSuccess(String msg) {
    if (!mounted) return;
    setState(() => isLoading = false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("Success"),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified, color: Colors.green, size: 25),
            SizedBox(width: 10),
            Text(msg),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 0, 140, 255),
            ),
            onPressed: () {
              Navigator.of(context).pop();

              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const StudentPage()),
                );
              }
            },
            child: const Text("OK", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void leave() {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const StudentPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bool isMobile = true;

    List<String> categoryList = [];

    if (exam == "GOVT") {
      categoryList = ["Group 1", "Group 2", "Group 4", "Group 4A"];
    } else if (exam == "JEE") {
      categoryList = ["Main", "Advance"];
    } else if (exam == "NEET") {
      categoryList = [
        "General",
        "General-EWS",
        "OBC-NCL",
        "SC (Scheduled Caste)",
        "ST (Scheduled Tribe)",
      ];
    }

    if (exam == null || !const ['JEE', 'NEET', 'GOVT'].contains(exam)) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B1020),
        appBar: AppBar(title: const Text('Registration')),
        body: const Center(
          child: Text(
            'No valid examination was selected. Return to the dashboard and choose an exam.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        title: Text("$exam Registration Form"),
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("assets/images/background.png", fit: BoxFit.cover),
          FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(15),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 500),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(198, 12, 20, 31),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          buildLeftPanel(isMobile, widget.img),
                          buildRightPanel(isMobile, categoryList),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLeftPanel(bool isMobile, String img) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 25 : 45),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(30),
          bottomLeft: isMobile ? Radius.zero : const Radius.circular(30),
          topRight: isMobile ? const Radius.circular(30) : Radius.zero,
        ),
        color: Color.fromARGB(255, 0, 140, 255),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              switch (exam) {
                'JEE' => Icons.engineering_outlined,
                'NEET' => Icons.medical_services_outlined,
                'GOVT' => Icons.account_balance_outlined,
                _ => Icons.abc_outlined,
              },
              size: isMobile ? 55 : 75,
              color: Color.fromARGB(255, 0, 140, 255),
            ),
          ),

          SizedBox(height: isMobile ? 25 : 35),

          Text(
            switch (exam) {
              'JEE' => 'register for Joint Entrance Examination.',
              'NEET' => 'register for National Eligibility cum Entrance Test.',
              'GOVT' => 'register for Government Examination',
              _ => 'Loading...',
            },
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            "Complete your registration form carefully and upload the required details for your selected examination.",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),

          SizedBox(height: isMobile ? 25 : 35),

          buildFeature(
            Icons.verified_user_outlined,
            "Secure Registration",
            isMobile,
          ),

          buildFeature(
            Icons.cloud_upload_outlined,
            "Photo Upload Support",
            isMobile,
          ),

          buildFeature(
            Icons.fact_check_outlined,
            "Easy Verification Process",
            isMobile,
          ),

          const SizedBox(height: 35),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white, width: 1.2),
              color: Color.fromARGB(255, 0, 140, 255),
              image: DecorationImage(fit: BoxFit.cover, image: AssetImage(img)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(180),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Selected Exam",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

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
                          exam ?? "Loading...",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRightPanel(bool isMobile, List<String> categoryList) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 18 : 40,
        vertical: isMobile ? 25 : 35,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fill Your Details",
            style: TextStyle(
              fontSize: isMobile ? 28 : 34,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFEAF0FF),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Please complete all required fields.",
            style: TextStyle(
              color: Color.fromARGB(255, 0, 140, 255),
              fontSize: isMobile ? 14 : 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: isMobile ? 25 : 35),

          Wrap(
            spacing: 18,
            runSpacing: 5,
            children: [
              buildResponsiveInput(
                nameCtrl,
                "Full Name",
                Icons.person_outline,
                isMobile,
              ),

              buildResponsiveInput(
                emailCtrl,
                "Email",
                Icons.email_outlined,
                isMobile,
                type: TextInputType.emailAddress,
              ),

              buildResponsiveInput(
                ageCtrl,
                "Age",
                Icons.cake_outlined,
                isMobile,
                type: TextInputType.number,
              ),

              buildResponsiveInput(
                mobileCtrl,
                "Mobile",
                Icons.phone_outlined,
                isMobile,
                type: TextInputType.phone,
              ),

              buildResponsiveInput(
                dobCtrl,
                "DOB",
                Icons.calendar_month_outlined,
                isMobile,
              ),
            ],
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 18,
            runSpacing: 10,
            children: [
              buildResponsiveDropdown(
                "Gender",
                ["Male", "Female"],
                gender,
                (v) => setState(() => gender = v),
                Icons.people_outline,
                isMobile,
              ),

              buildResponsiveDropdown(
                "Exam Centre",
                [
                  "Anna University",
                  "University of Madras",
                  "SRM Institute of Science and Technology",
                ],
                centre,
                setAddress,
                Icons.location_on_outlined,
                isMobile,
              ),

              buildResponsiveDropdown(
                "Status",
                ["12th Completed", "Graduated", "Post Graduated"],
                status,
                (v) => setState(() => status = v),
                Icons.school_outlined,
                isMobile,
              ),

              if (categoryList.isNotEmpty)
                buildResponsiveDropdown(
                  "Category",
                  categoryList,
                  category,
                  (v) => setState(() => category = v),
                  Icons.category_outlined,
                  isMobile,
                ),
            ],
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: TextField(
              controller: addressCtrl,
              readOnly: true,
              decoration: inputDecoration("Centre Address", Icons.map_outlined),
            ),
          ),

          const SizedBox(height: 25),

          Row(
            children: [
              Expanded(
                child: modernButton(
                  "Upload Photo",
                  pickImage,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 15),

              if (imageFile != null)
                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF5B67F1),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(imageFile!, fit: BoxFit.cover),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 30),

          Wrap(
            spacing: 18,
            runSpacing: 18,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: modernButton(
                  "Submit",
                  register,
                  loading: isLoading,
                  color: Color.fromARGB(255, 0, 140, 255),
                ),
              ),

              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: modernButton("Cancel", leave, color: Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildResponsiveInput(
    TextEditingController ctrl,
    String hint,
    IconData icon,
    bool isMobile, {
    TextInputType? type,
  }) {
    return SizedBox(
      width: isMobile ? double.infinity : 260,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: inputDecoration(hint, icon),
        ),
      ),
    );
  }

  Widget buildResponsiveDropdown(
    String hint,
    List<String> items,
    String? value,
    Function(String?) onChanged,
    IconData icon,
    bool isMobile,
  ) {
    return SizedBox(
      width: isMobile ? double.infinity : 260,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: items.contains(value) ? value : null,
          items: items.map((e) {
            return DropdownMenuItem<String>(
              value: e,
              child: Text(
                e,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: inputDecoration(hint, icon),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hint: Text(hint, style: TextStyle(color: Colors.white)),
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Color.fromRGBO(0, 140, 255, 0.35),
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Colors.white, width: 1.5),
      ),
    );
  }

  Widget buildFeature(IconData icon, String text, bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 18 : 22),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: Color.fromARGB(255, 0, 140, 255),
              size: isMobile ? 22 : 25,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget modernButton(
    String text,
    VoidCallback onTap, {
    Color? color,
    bool loading = false,
  }) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color ?? const Color(0xFF5B67F1),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      text == "Upload Photo" ? Icons.photo : null,
                      color: text == "Upload Photo" ? Colors.white : null,
                      size: text == "Upload Photo" ? 25 : 0,
                    ),
                    SizedBox(width: text == "Upload Photo" ? 15 : 0),
                    Text(
                      text,
                      style: TextStyle(
                        color: color ?? Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();

    nameCtrl.dispose();
    emailCtrl.dispose();
    ageCtrl.dispose();
    mobileCtrl.dispose();
    dobCtrl.dispose();
    addressCtrl.dispose();

    super.dispose();
  }
}
