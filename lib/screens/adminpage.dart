import 'dart:ui';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() {
    return _AdminPageState();
  }
}

class _AdminPageState extends State<AdminPage>
    with SingleTickerProviderStateMixin {
  List data = [];
  List filteredData = [];

  String search = "";
  String examFilter = "";
  String statusFilter = "";

  final TextEditingController searchCtrl = TextEditingController();

  late AnimationController _controller;
  late Animation<double> fadeAnim;
  late Animation<Offset> slideAnim;

  @override
  void initState() {
    super.initState();
    loadData();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    searchCtrl.addListener(() {
      setState(() {
        search = searchCtrl.text.toLowerCase();
        filterData();
      });
    });
  }

  Future<void> loadData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collectionGroup('exams')
          .get();

      final list = snapshot.docs.map((doc) {
        final parentUser = doc.reference.parent.parent;
        return {
          ...doc.data(),
          'documentId': doc.id,
          'userId': parentUser?.id ?? '',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        data = list;
        filterData();
      });
    } catch (e) {
      debugPrint("Error loading registrations: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load registrations: $e")),
      );
    }
  }

  void filterData() {
    final results = data.where((d) {
      String name = (d['name'] ?? '').toString().toLowerCase();
      String email = (d['email'] ?? '').toString().toLowerCase();
      String mobile = (d['mobile'] ?? '').toString().toLowerCase();

      String exam = (d['exam'] ?? '').toString().toUpperCase();
      String status = (d['status'] ?? '').toString().toLowerCase();

      bool matchSearch =
          name.contains(search) ||
          email.contains(search) ||
          mobile.contains(search);

      bool matchExam = examFilter.isEmpty || exam == examFilter.toUpperCase();

      bool matchStatus =
          statusFilter.isEmpty || status == statusFilter.toLowerCase();

      return matchSearch && matchExam && matchStatus;
    }).toList();

    filteredData = results;
  }

  Future<void> exportExcel() async {
    try {
      List<List<dynamic>> rows = [
        [
          "Candidate UID",
          "Name",
          "Email",
          "Application No",
          "Age",
          "Mobile",
          "Status",
          "Exam",
          "Category",
        ],
      ];

      for (var d in filteredData) {
        rows.add([
          d['userId'] ?? '',
          d['name'] ?? '',
          d['email'] ?? '',
          d['applicationNo'] ?? '',
          d['age'] ?? '',
          d['mobile'] ?? '',
          d['status'] ?? '',
          d['exam'] ?? '',
          d['category'] ?? '',
        ]);
      }

      // Convert rows into CSV format
      String csvData = const CsvEncoder().convert(rows);

      // Convert CSV string into bytes
      final bytes = utf8.encode('\uFEFF$csvData');

      // Share/save the CSV file using Android's share sheet
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'text/csv')],
          fileNameOverrides: ['students_data.csv'],
          subject: 'Student Registration Data',
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('CSV export failed: $e')));
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to sign out: $e')));
    }
  }

  Widget buildTable(bool isMobile) {
    if (filteredData.isEmpty) {
      return const Center(
        child: Text(
          "No Data Found",
          style: TextStyle(
            color: Color(0xFF9BA8C2),
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: isMobile ? 1050 : 1400),
        child: DataTable(
          headingRowHeight: 58,
          dataRowMinHeight: 55,
          dataRowMaxHeight: 65,
          columnSpacing: isMobile ? 20 : 35,
          headingRowColor: WidgetStateProperty.all(const Color(0xFF202B45)),
          dataRowColor: WidgetStateProperty.all(const Color(0xFF151D32)),
          border: TableBorder(
            horizontalInside: BorderSide(color: Colors.white12),
          ),
          columns: const [
            DataColumn(
              label: Text(
                "Name",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Email",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Application No",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text("Age", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                "Mobile",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Status",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Exam",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                "Category",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: filteredData.map<DataRow>((d) {
            return DataRow(
              cells: [
                DataCell(Text(d['name'] ?? "")),
                DataCell(Text(d['email'] ?? "")),
                DataCell(Text(d['applicationNo'] ?? "")),
                DataCell(Text(d['age'].toString())),
                DataCell(Text(d['mobile'].toString())),
                DataCell(Text(d['status'] ?? "")),
                DataCell(Text(d['exam'] ?? "")),
                DataCell(Text(d['category'] ?? "")),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _sidebarInfo(IconData icon, String title, String value) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9BA8C2)),
      prefixIcon: Icon(icon, color: const Color(0xFF9BA8C2)),
      filled: true,
      fillColor: const Color(0xFF0B1020),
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
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 0, 140, 255),
          width: 1.5,
        ),
      ),
    );
  }

  Widget buildFeature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: const Color.fromARGB(255, 0, 140, 255),
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget modernButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color.fromARGB(255, 0, 140, 255), Color(0xFF5B67F1)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.file_download_outlined, color: Colors.white),
            SizedBox(width: 10),
            Text(
              "Export CSV",
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLeftPanel(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 0, 140, 255),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(32),
          topRight: Radius.circular(isMobile ? 32 : 0),
          bottomLeft: Radius.circular(isMobile ? 0 : 32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Color.fromARGB(255, 0, 140, 255),
                  size: 42,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  "Exam Registration Portal",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text(
            "Welcome, Administrator!",
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "Manage student registrations, review application records, filter information and export reports from one place.",
            style: TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30),
          _sidebarInfo(
            Icons.people_alt_outlined,
            "Student Registrations",
            data.length.toString(),
          ),
          const SizedBox(height: 18),
          _sidebarInfo(
            Icons.file_download_outlined,
            "Report Export",
            "CSV Ready",
          ),
          const SizedBox(height: 28),
          buildFeature(
            Icons.manage_search_rounded,
            "Search student records by name, email or mobile number.",
          ),
          buildFeature(
            Icons.filter_alt_outlined,
            "Filter registrations by examination and education status.",
          ),
          buildFeature(
            Icons.table_chart_outlined,
            "View registration details in the dashboard table.",
          ),
          buildFeature(
            Icons.download_done_outlined,
            "Export the registration records as a CSV file.",
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRightPanel(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 28),
      decoration: BoxDecoration(
        color: const Color.fromARGB(203, 48, 64, 84),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(isMobile ? 0 : 32),
          bottomLeft: Radius.circular(isMobile ? 32 : 0),
          bottomRight: const Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Student Registrations",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFFEAF0FF),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "${filteredData.length} Records Found",
            style: const TextStyle(
              color: Color.fromARGB(255, 0, 140, 255),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            "Manage Applications",
            style: TextStyle(
              color: Color(0xFFEAF0FF),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: inputDecoration(
              "Search by name/email/mobile",
              Icons.search,
            ),
          ),
          const SizedBox(height: 15),
          if (isMobile) ...[
            DropdownButtonFormField<String>(
              initialValue: examFilter.isEmpty ? null : examFilter,
              dropdownColor: const Color(0xFF151D32),
              style: const TextStyle(color: Colors.white),
              decoration: inputDecoration(
                "All Exams",
                Icons.menu_book_outlined,
              ),
              items: [
                "JEE",
                "NEET",
                "GOVT",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                setState(() {
                  examFilter = v ?? "";
                  filterData();
                });
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              initialValue: statusFilter.isEmpty ? null : statusFilter,
              dropdownColor: const Color(0xFF151D32),
              style: const TextStyle(color: Colors.white),
              decoration: inputDecoration(
                "All Status",
                Icons.filter_alt_outlined,
              ),
              items: [
                "12th Completed",
                "Graduated",
                "Post Graduated",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                setState(() {
                  statusFilter = v ?? "";
                  filterData();
                });
              },
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: modernButton("Export CSV", exportExcel),
            ),
          ] else
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: 190,
                  child: DropdownButtonFormField<String>(
                    initialValue: examFilter.isEmpty ? null : examFilter,
                    dropdownColor: const Color(0xFF151D32),
                    style: const TextStyle(color: Colors.white),
                    decoration: inputDecoration(
                      "All Exams",
                      Icons.menu_book_outlined,
                    ),
                    items: ["JEE", "NEET", "GOVT"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        examFilter = v ?? "";
                        filterData();
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String>(
                    initialValue: statusFilter.isEmpty ? null : statusFilter,
                    dropdownColor: const Color(0xFF151D32),
                    style: const TextStyle(color: Colors.white),
                    decoration: inputDecoration(
                      "All Status",
                      Icons.filter_alt_outlined,
                    ),
                    items: ["12th Completed", "Graduated", "Post Graduated"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        statusFilter = v ?? "";
                        filterData();
                      });
                    },
                  ),
                ),
                modernButton("Export CSV", exportExcel),
              ],
            ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 10 : 16),
            decoration: BoxDecoration(
              color: const Color(0xFF151D32),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 8, 8, 16),
                  child: Text(
                    "Registration Records",
                    style: TextStyle(
                      color: Color(0xFFEAF0FF),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 430, child: buildTable(isMobile)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isMobile = size.width < 900;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: const Color(0xFF0B1020),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset("assets/images/background.png", fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.18)),
          FadeTransition(
            opacity: fadeAnim,
            child: SlideTransition(
              position: slideAnim,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 12 : 24),
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 1500),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(203, 48, 64, 84),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: isMobile
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                buildLeftPanel(true),
                                buildRightPanel(true),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 340,
                                  child: buildLeftPanel(false),
                                ),
                                Expanded(child: buildRightPanel(false)),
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

  @override
  void dispose() {
    _controller.dispose();
    searchCtrl.dispose();
    super.dispose();
  }
}
