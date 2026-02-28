// lib/models/complaint.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Complaint {
  final String id;
  final String? categoryMain;
  final String? categorySub;
  final String? zone;
  final String submittedDate;
  final DateTime createdAt;
  final String? priority;
  final String status;
  final String assignedOfficer;
  final double lat;
  final double lng;
  final String description;
  final String photoUrl;
  final String aiStatus;
  final bool isVerifiedByAuthority;

  final String? aiAnalysis;
  final String? aiPriorityReason;
  final String aiVerificationStatus;
  final String rejectionReason;

  const Complaint({
    required this.id,
    this.categoryMain,
    this.categorySub,
    this.zone,
    required this.submittedDate,
    required this.createdAt,
    this.priority,
    required this.status,
    required this.assignedOfficer,
    required this.lat,
    required this.lng,
    this.description = '',
    this.photoUrl = '',
    this.aiAnalysis,
    this.aiPriorityReason,
    this.isVerifiedByAuthority = false,
    this.aiVerificationStatus = 'Pending',
    this.rejectionReason = '',
    this.aiStatus = 'Pending',
  });

  factory Complaint.fromMap(Map<String, dynamic> map, String docId) {
    DateTime createdAtDate = DateTime.now();
    String submittedDate = "Processing...";

    if (map['createdAt'] is Timestamp) {
      final Timestamp ts = map['createdAt'] as Timestamp;
      createdAtDate = ts.toDate();
      submittedDate = DateFormat('yyyy-MM-dd').format(createdAtDate);
    }

    return Complaint(
      id: map['id'] ?? docId,
      categoryMain: map['categoryMain'] as String?,
      categorySub: map['categorySub'] as String?,
      zone: map['zone'] as String?,
      submittedDate: submittedDate,
      createdAt: createdAtDate,
      priority: map['priority'] as String?,
      status: map['status'] ?? 'Pending',
      assignedOfficer: map['assignedOfficer'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      description: map['description'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      aiAnalysis: map['aiAnalysis'] as String?,
      aiPriorityReason: map['aiPriorityReason'] as String?,
      isVerifiedByAuthority: map['isVerifiedByAuthority'] ?? false,
      aiVerificationStatus: map['aiVerificationStatus'] ?? 'Pending',
      rejectionReason: map['rejectionReason'] ?? '',
      aiStatus: map['aiStatus'] as String? ?? 'Pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryMain': categoryMain,
      'categorySub': categorySub,
      'zone': zone,
      'createdAt': FieldValue.serverTimestamp(),
      'priority': priority,
      'status': status,
      'assignedOfficer': assignedOfficer,
      'lat': lat,
      'lng': lng,
      'description': description,
      'photoUrl': photoUrl,
      'aiAnalysis': aiAnalysis,
      'aiPriorityReason': aiPriorityReason,
      'isVerifiedByAuthority': isVerifiedByAuthority,
      'aiVerificationStatus': aiVerificationStatus,
      'rejectionReason': rejectionReason,
      'aiStatus': aiStatus,
    };
  }
}
