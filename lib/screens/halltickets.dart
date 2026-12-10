import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class HallTicketsPage extends StatefulWidget {
  const HallTicketsPage({super.key});

  @override
  State<HallTicketsPage> createState() {
    return _HallTicketsPageState();
  }
}

class _HallTicketsPageState extends State<HallTicketsPage> {
  final authUser = AuthService.instance.currentUser;

  // --------------------------------------------------
  // BUILD PAGE
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (authUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Registrations')),
        body: const Center(child: Text('Please login first.')),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: const Color(0xFF0B1020),

      appBar: AppBar(
        title: const Text(
          'My Registrations',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/background.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),

          SafeArea(
            child: StreamBuilder(
              stream: StorageService.instance.examStream(authUser!.uid),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.blueAccent),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Unable to load your registrations.',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final exams = snapshot.data?.docs ?? [];

                if (exams.isEmpty) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151D32),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            color: Colors.blueAccent,
                            size: 65,
                          ),

                          SizedBox(height: 20),

                          Text(
                            'No Registrations Found',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            'You have not registered for any examination yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Display all registered examinations
                return ListView(
                  padding: const EdgeInsets.all(16),

                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151D32),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Registered Examinations',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'You have registered for ${exams.length} examination(s). '
                            'Download your hall tickets or cancel individual registrations.',
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    ...exams.map((doc) {
                      final data = doc.data();

                      return buildExamCard(doc.id, data);
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EXAMINATION CARD
  // --------------------------------------------------

  Widget buildExamCard(String examName, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: const Color.fromARGB(225, 21, 29, 50),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Exam heading
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),

                decoration: BoxDecoration(
                  color: const Color(0xFF5B67F1).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: const Icon(
                  Icons.confirmation_number,
                  color: Colors.blueAccent,
                  size: 30,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$examName HALL TICKET',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Registration Successful',
                      style: TextStyle(color: Colors.greenAccent, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.verified, color: Colors.greenAccent, size: 25),
            ],
          ),

          const SizedBox(height: 22),

          const Divider(color: Colors.white24),

          const SizedBox(height: 12),

          // Candidate details
          buildDetailRow('Candidate Name', data['name']),

          buildDetailRow('Application Number', data['applicationNo']),

          buildDetailRow('Email', data['email']),

          buildDetailRow('Mobile', data['mobile']),

          buildDetailRow('Date of Birth', data['dob']),

          buildDetailRow('Gender', data['gender']),

          buildDetailRow('Category', data['category']),

          buildDetailRow('Examination', examName),

          buildDetailRow('Examination Centre', data['centre']),

          buildDetailRow('Address', data['address']),

          buildDetailRow('Status', data['status']),

          const SizedBox(height: 20),

          // DOWNLOAD BUTTON
          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: () {
                generateHallTicket(examName, data);
              },

              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),

              label: const Text(
                'Download Hall Ticket PDF',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // CANCEL BUTTON
          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              onPressed: () {
                cancelRegistration(examName);
              },

              icon: const Icon(Icons.cancel_outlined),

              label: const Text(
                'Cancel Registration',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // DISPLAY CANDIDATE DETAILS
  // --------------------------------------------------

  Widget buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 125,

            child: Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ),

          const Text(': ', style: TextStyle(color: Colors.white)),

          Expanded(
            child: Text(
              value?.toString() ?? '-',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // GENERATE PDF HALL TICKET
  // --------------------------------------------------

  Future<void> generateHallTicket(
    String examName,
    Map<String, dynamic> data,
  ) async {
    try {
      final pdf = pw.Document();

      // Decode the candidate photograph stored as a base64 string.
      Uint8List? imageBytes;
      if (data['photo'] != null) {
        try {
          imageBytes = base64Decode(data['photo'].toString());
        } catch (_) {
          imageBytes = null;
        }
      }

      final examinationDate =
          data['examDate'] ?? data['examinationDate'] ?? data['date'];

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(22),
          build: (context) {
            return pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.black, width: 1.3),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // Examination heading.
                  pw.Container(
                    color: PdfColors.blue,
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'NATIONAL TESTING AGENCY (NTA)',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 15,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          '$examName EXAMINATION HALL TICKET',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 7),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'Applied through ',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontStyle: pw.FontStyle.italic,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.TextSpan(
                            text: 'Exa',
                            style: pw.TextStyle(
                              color: PdfColors.blue,
                              fontSize: 10,
                              fontStyle: pw.FontStyle.italic,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.TextSpan(
                            text: 'Reg',
                            style: pw.TextStyle(
                              color: PdfColors.black,
                              fontSize: 10,
                              fontStyle: pw.FontStyle.italic,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.TextSpan(
                            text: 'Port',
                            style: pw.TextStyle(
                              color: PdfColors.blue,
                              fontSize: 10,
                              fontStyle: pw.FontStyle.italic,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.Center(
                    child: pw.Text(
                      'CANDIDATE DETAILS',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 7),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pdfRow('Candidate Name', data['name']),
                            pdfRow('Application Number', data['applicationNo']),
                            pdfRow('Email', data['email']),
                            pdfRow('Mobile', data['mobile']),
                            pdfRow('Date of Birth', data['dob']),
                            pdfRow('Age', data['age']),
                            pdfRow('Gender', data['gender']),
                            pdfRow('Category', data['category']),
                            pdfRow('Examination', examName),
                            pdfRow('Status', data['status']),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 82,
                            height: 92,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: PdfColors.black),
                            ),
                            child: imageBytes != null
                                ? pw.Image(
                                    pw.MemoryImage(imageBytes),
                                    fit: pw.BoxFit.cover,
                                  )
                                : pw.Center(
                                    child: pw.Text(
                                      'PHOTO',
                                      style: const pw.TextStyle(fontSize: 9),
                                    ),
                                  ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Container(
                            width: 82,
                            height: 28,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: PdfColors.black),
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                'Signature',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 7),
                  pw.Divider(),
                  pw.Text(
                    'EXAMINATION DATE & VENUE',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pdfRow('Examination Date', examinationDate),
                  pdfRow('Examination Centre', data['centre']),
                  pdfRow('Venue Address', data['address']),
                  pw.Divider(),
                  pw.Expanded(
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          width: 94,
                          child: pw.Column(
                            children: [
                              pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data:
                                    'Application:${data['applicationNo']}, '
                                    'Name:${data['name']}, Exam:$examName',
                                width: 72,
                                height: 72,
                              ),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                'Candidate Verification QR Code',
                                textAlign: pw.TextAlign.center,
                                style: const pw.TextStyle(fontSize: 7),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 10),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'EXAMINATION HALL INSTRUCTIONS',
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 4),
                              ...[
                                'Carry this hall ticket to the examination hall.',
                                'Bring valid ID proof.',
                                'Reach the examination centre 30 minutes early.',
                                'Follow the examination authority instructions.',
                                'Malpractice is strictly prohibited.',
                              ].map(
                                (rule) => pw.Padding(
                                  padding: const pw.EdgeInsets.only(bottom: 2),
                                  child: pw.Bullet(
                                    text: rule,
                                    style: const pw.TextStyle(fontSize: 8),
                                  ),
                                ),
                              ),
                              pw.SizedBox(height: 3),
                              pw.Text(
                                'PROHIBITED ITEMS',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.Text(
                                'Mobile phones • Smart watches • Unauthorized '
                                'calculators • Notes or papers',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 7),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 115,
                            height: 22,
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide()),
                            ),
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Candidate Signature',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ],
                      ),
                      pw.Column(
                        children: [
                          pw.Container(
                            width: 115,
                            height: 22,
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide()),
                            ),
                          ),
                          pw.SizedBox(height: 3),
                          pw.Text(
                            'Authority Signature',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Center(
                    child: pw.Text(
                      'Application No: ${data['applicationNo']}',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // Open the PDF print/save interface.
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: '${examName}_Hall_Ticket.pdf',
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to generate hall ticket: $error',
            style: TextStyle(color: Colors.red),
          ),
          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
      );
    }
  }

  // Compact PDF detail row used by the one-page hall ticket.
  pw.Widget pdfRow(String label, dynamic value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 112,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
            ),
          ),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 8)),
          pw.Expanded(
            child: pw.Text(
              value?.toString() ?? '-',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> cancelRegistration(String examName) async {
    // Confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF151D32),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text(
            'Cancel Registration?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),

          content: Text(
            'Are you sure you want to cancel your $examName examination registration? '
            'This action will permanently delete your registration document.',
            style: const TextStyle(color: Colors.white70),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text('No', style: TextStyle(color: Colors.white70)),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text(
                'Yes, Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      // Delete only the selected examination document
      await StorageService.instance.deleteRegistration(authUser!.uid, examName);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$examName registration cancelled successfully.',
            style: TextStyle(color: Colors.green),
          ),

          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          duration: const Duration(seconds: 5),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
      );

      // StreamBuilder automatically refreshes the page.
    } on FirebaseException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cancellation failed: ${error.message ?? error.code}',
            style: TextStyle(color: Colors.red),
          ),

          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong while cancelling registration.',
            style: TextStyle(color: Colors.red),
          ),

          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
      );
    }
  }
}
