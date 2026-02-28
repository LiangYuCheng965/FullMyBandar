import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart'; // Make sure this points to your model file

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── COMPLAINTS STREAM ───
  // This replaces MockData.complaints in the ComplaintsPage
  Stream<List<Complaint>> getComplaints() {
    return _db.collection('complaints').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // This uses the .fromMap factory your friend already wrote!
        return Complaint.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // ─── DASHBOARD STATS STREAM ───
  // This will feed the numbers for the Dashboard KPIs and Charts
  Stream<Map<String, dynamic>> getDashboardStats() {
    return _db
        .collection('aggregations')
        .doc('dashboard_stats')
        .snapshots()
        .map((doc) => doc.data() ?? {});
  }
}