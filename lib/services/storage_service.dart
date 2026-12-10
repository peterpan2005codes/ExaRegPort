import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Load Student Profile
  Future<Map<String, dynamic>> loadProfile(String? uid) async {
    if (uid == null) return {};

    final snapshot = await _firestore.collection('users').doc(uid).get();

    return snapshot.data() ?? {};
  }

  // Delete Student Firestore Data
  Future<void> deleteUserData(String uid) async {
    // STEP 2: Get the student's profile document.
    final userDoc = _firestore.collection('users').doc(uid);

    // STEP 3: Delete all nested exam registrations.
    final examsSnapshot = await userDoc.collection('exams').get();

    for (int start = 0; start < examsSnapshot.docs.length; start += 400) {
      final end = (start + 400 < examsSnapshot.docs.length)
          ? start + 400
          : examsSnapshot.docs.length;

      final batch = _firestore.batch();

      for (final exam in examsSnapshot.docs.sublist(start, end)) {
        batch.delete(exam.reference);
      }

      await batch.commit();
    }

    // STEP 4: Get and delete the student's applications.
    final applicationsSnapshot = await _firestore
        .collection('applications')
        .where('uid', isEqualTo: uid)
        .get();

    for (
      int start = 0;
      start < applicationsSnapshot.docs.length;
      start += 400
    ) {
      final end = (start + 400 < applicationsSnapshot.docs.length)
          ? start + 400
          : applicationsSnapshot.docs.length;

      final batch = _firestore.batch();

      for (final application in applicationsSnapshot.docs.sublist(start, end)) {
        batch.delete(application.reference);
      }

      await batch.commit();
    }

    // STEP 5: Delete the student's profile.
    await userDoc.delete();
  }

  //store registered storage data
  Future<void> registerExam(
    String uid,
    String exam,
    Map<String, dynamic> userData,
  ) async {
    final examRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('exams')
        .doc(exam.toUpperCase());

    final registrationData = <String, dynamic>{
      ...userData,
      "applicationNo": "APP-${examRef.id}-${uid.substring(0, 6).toUpperCase()}",
      "createdAt": FieldValue.serverTimestamp(),
    };

    // Preserve the original Firestore transaction and duplicate check.
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(examRef);

      if (existing.exists) {
        throw Exception("ALREADY_REGISTERED");
      }

      transaction.set(examRef, registrationData);
    });
  }

  //delete the selected student's exam registration details from account storage
  CollectionReference<Map<String, dynamic>> _examCollection(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('exams');
  }

  /// Real-time stream of the logged-in candidate's examinations.
  Stream<QuerySnapshot<Map<String, dynamic>>> examStream(String userId) {
    return _examCollection(userId).snapshots();
  }

  /// Deletes only the selected examination registration.
  Future<void> deleteRegistration(String userId, String examName) {
    return _examCollection(userId).doc(examName).delete();
  }
}
