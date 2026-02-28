import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_bandar/utils/zone_utils.dart';
import 'package:my_bandar/utils/officer_assigner.dart';

class VerifyReportScreen extends StatefulWidget {
  const VerifyReportScreen({super.key});

  @override
  State<VerifyReportScreen> createState() => _VerifyReportScreenState();
}

class _VerifyReportScreenState extends State<VerifyReportScreen> {
  late Map<String, dynamic> _args;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
  }

  Future<void> _approveReport() async {
    final lat = _args['lat'];
    final lng = _args['lng'];
    final address = _args['address'];
    final description = _args['description'];
    final photoUrl = _args['photoUrl'];
    final aiResult = _args['aiResult'];

    final zone = ZoneUtils.determineZone(lat, lng, address);
    final assignedOfficer = OfficerAssigner.assignOfficer(zone);

    try {
      await FirebaseFirestore.instance.collection('complaints').add({
        'lat': lat,
        'lng': lng,
        'address': address,
        'description': description,
        'photoUrl': photoUrl ?? '',
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
        'resolvedAt': null,
        'isVerifiedByAuthority': false,
        'zone': zone,
        'assignedOfficer': assignedOfficer,
        'categoryMain': aiResult['categoryMain'],
        'categorySub': aiResult['categorySub'],
        'priority': aiResult['priority'],
        'aiAnalysis': aiResult['aiAnalysis'],
        'aiPriorityReason': aiResult['aiPriorityReason'],
        'confidence': aiResult['confidence'],
        'aiStatus': 'Analyzed',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully!')),
      );

      Navigator.of(context)
          .popUntil((route) => route.settings.name == '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiResult = _args['aiResult'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Report'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "AI Analysis",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Text("Category: ${aiResult['categoryMain']}"),
            const SizedBox(height: 8),

            Text("Subcategory: ${aiResult['categorySub']}"),
            const SizedBox(height: 8),

            Text("Priority: ${aiResult['priority']}"),
            const SizedBox(height: 8),

            Text("Confidence: ${aiResult['confidence']}"),
            const SizedBox(height: 16),

            Text("Analysis: ${aiResult['aiAnalysis']}"),
            const SizedBox(height: 12),

            Text("Reason: ${aiResult['aiPriorityReason']}"),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _approveReport,
                child: const Text("Approve & Submit"),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}