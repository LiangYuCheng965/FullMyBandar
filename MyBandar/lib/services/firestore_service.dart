import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/complaint.dart';



class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // =========================================================
  // COMPLAINTS CRUD
  // =========================================================

  /// Get all complaints (with optional filters)
Future<List<Complaint>> getComplaints({
  String? status,
  String? zone,
  String? category,
  String? priority,
}) async {
  Query query = _db
      .collection('complaints')
      .orderBy('createdAt', descending: true);

  if (status != null && status != 'All') {
    query = query.where('status', isEqualTo: status);
  }

  if (zone != null && zone != 'All') {
    query = query.where('zone', isEqualTo: zone);
  }

  if (category != null && category != 'All') {
    query = query.where('categoryMain', isEqualTo: category);
  }

  if (priority != null && priority != 'All') {
    query = query.where('priority', isEqualTo: priority);
  }

  final snapshot = await query.get();

  return snapshot.docs
      .map((doc) =>
          Complaint.fromMap(doc.data() as Map<String, dynamic>, doc.id))
      .toList();
}

  /// Stream complaints (real-time)
/// Stream complaints (real-time)
Stream<List<Complaint>> streamComplaints() {
  return _db
      .collection('complaints')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => Complaint.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList());
}

  /// Add a new complaint
 /// Add a new complaint
Future<void> addComplaint(Complaint complaint) async {
  await _db
      .collection('complaints')
      .doc(complaint.id)
      .set(complaint.toMap());
}

  /// Update an existing complaint
Future<void> updateComplaint(
    String id, Map<String, dynamic> updates) async {
  await _db.collection('complaints').doc(id).update(updates);
}

  /// Verify & Approve (AI verification)
  Future<void> verifyComplaint(String id) async {
    await updateComplaint(id, {'isVerifiedByAuthority': true});
  }

  /// Unverify (revert AI verification)
  Future<void> unverifyComplaint(String id) async {
    await updateComplaint(id, {'isVerifiedByAuthority': false});
  }

  /// Delete a complaint
Future<void> deleteComplaint(String id) async {
  await _db.collection('complaints').doc(id).delete();
}

  // =========================================================
  // KPI AGGREGATION
  // =========================================================

Future<Map<String, dynamic>> getKpiSummary() async {
  final snap = await _db.collection('complaints').get();

  final docs = snap.docs.map((d) => d.data()).toList();

  final total = docs.length;
  final pending =
      docs.where((d) => d['status'] == 'Pending').length;
  final inProgress =
      docs.where((d) => d['status'] == 'In Progress').length;
  final resolved =
      docs.where((d) => d['status'] == 'Resolved').length;
  final urgent =
      docs.where((d) => d['priority'] == 'Urgent').length;

  return {
    'totalComplaints': total,
    'pending': pending,
    'inProgress': inProgress,
    'resolved': resolved,
    'urgent': urgent,

    // You can calculate these later properly
    'avgResponseTime': 'N/A',
    'blackAreas': 0,
  };
}
  // =========================================================


  // =========================================================
  // ANALYTICS DATA
  // =========================================================

Future<Map<String, double>> getStatusBreakdown() async {
  final snap = await _db.collection('complaints').get();

  final Map<String, double> result = {};

  for (var doc in snap.docs) {
    final data = doc.data() as Map<String, dynamic>;
    final status = data['status'] as String? ?? 'Unknown';

    result[status] = (result[status] ?? 0) + 1;
  }

  return result;
}
  // =========================================================


  // =========================================================

}