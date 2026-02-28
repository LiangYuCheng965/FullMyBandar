import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSeeder {
  static Future<void> seedComplaints() async {
    final firestore = FirebaseFirestore.instance;
    final random = Random();

    final zones = [
      'DBKL',
      'MBPJ',
      'MBSA',
      'MBSJ',
      'MPAJ',
      'MPK',
      'MPS',
      'MPKj',
      'MPSepang',
      'MPHS',
      'MDKL',
      'MDSB'
    ];

    final categories = {
      'Road': ['Pothole', 'Crack'],
      'Drainage': ['Blocked Drain', 'Flooding'],
      'Streetlight': ['Not Working', 'Flickering'],
      'Garbage': ['Illegal Dumping', 'Uncollected Waste'],
      'Infrastructure': ['Broken Sidewalk', 'Guardrail Damaged'],
    };

    final priorities = ['Urgent', 'High', 'Medium', 'Low'];
    final statuses = ['Pending', 'In Progress', 'Resolved'];

    final now = DateTime.now();

    for (int i = 0; i < 50; i++) {
      // Random month within last 6 months
      final monthsAgo = random.nextInt(6);
      final daysAgo = random.nextInt(30);

      final createdAt = now.subtract(
        Duration(days: monthsAgo * 30 + daysAgo),
      );

      final zone = zones[random.nextInt(zones.length)];

      final mainCategory =
          categories.keys.elementAt(random.nextInt(categories.length));

      final subCategory =
          categories[mainCategory]![random.nextInt(
              categories[mainCategory]!.length)];

      final priority = priorities[random.nextInt(priorities.length)];
      final status = statuses[random.nextInt(statuses.length)];

      await firestore.collection('complaints').add({
        'categoryMain': mainCategory,
        'categorySub': subCategory,
        'zone': zone,
        'priority': priority,
        'status': status,
        'assignedOfficer': 'Auto Assigned',
        'lat': 3.10 + random.nextDouble() * 0.1,
        'lng': 101.60 + random.nextDouble() * 0.1,
        'description': 'Auto-generated test complaint for $mainCategory.',
        'photoUrl': '',
        'aiAnalysis': 'AI detected $subCategory issue in $zone zone.',
        'aiPriorityReason': 'Classified as $priority due to risk assessment.',
        'aiStatus': 'Analyzed',
        'isVerifiedByAuthority': false,
        'aiVerificationStatus': 'Approved',
        'rejectionReason': '',
        'createdAt': Timestamp.fromDate(createdAt),
      });
    }

    print("✅ 50 fake complaints inserted successfully.");
  }
}