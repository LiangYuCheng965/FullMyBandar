import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../theme.dart';
import '../models/complaint.dart';
import '../models/zone_intelligence.dart';
import '../services/firestore_service.dart';
import '../services/zone_intelligence_service.dart';
import '../widgets/report_modal.dart';

class BlackAreaPage extends StatefulWidget {
  const BlackAreaPage({super.key});

  @override
  State<BlackAreaPage> createState() => _BlackAreaPageState();
}

class _BlackAreaPageState extends State<BlackAreaPage> {
  GoogleMapController? _mapController;
  late Stream<List<Complaint>> _complaintsStream;

  static const _klangValley = LatLng(3.1390, 101.6869);

  @override
  void initState() {
    super.initState();
    _complaintsStream = FirestoreService().streamComplaints();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Complaint>>(
      stream: _complaintsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final complaints = snapshot.data!;
        final zones =
            ZoneIntelligenceService.calculate(complaints);

        if (zones.isEmpty) {
          return const Center(
            child: Text("No black areas detected yet."),
          );
        }

        return _buildContent(context, zones, complaints);
      },
    );
  }

  // =========================================================
  // MAIN CONTENT
  // =========================================================

  Widget _buildContent(
      BuildContext context,
      List<ZoneIntelligence> zones,
      List<Complaint> complaints) {

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // HEADER
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Black Area Intelligence',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'High-risk zone analysis based on complaint density',
                    style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    ReportModal.show(context, complaints),
                icon: const Icon(
                    Icons.assessment_rounded,
                    size: 18),
                label: const Text('Generate Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // KPI ROW
          _buildKpiRow(zones, complaints),

          const SizedBox(height: 24),

          // MAIN SECTION
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _buildLeaderboard(zones, complaints),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: _buildMap(zones),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // KPI CARDS
  // =========================================================

  Widget _buildKpiRow(
      List<ZoneIntelligence> zones,
      List<Complaint> complaints) {

    final topZone = zones.first;

    final issueCounts = <String, int>{};
    for (final z in zones) {
      final issue =
          '${z.topMainCategory} - ${z.topSubCategory}';
      issueCounts[issue] =
          (issueCounts[issue] ?? 0) + z.complaintCount;
    }

    final topIssue = issueCounts.entries
        .reduce((a, b) => a.value >= b.value ? a : b);

    final blackAreaComplaints = complaints.where((c) {
      return zones.any((z) =>
          (c.lat - z.center.latitude).abs() +
                  (c.lng - z.center.longitude).abs() <
              0.05);
    }).toList();

    final resolved = blackAreaComplaints
        .where((c) => c.status == 'Resolved')
        .length;

    final resolutionRate =
        blackAreaComplaints.isNotEmpty
            ? (resolved /
                    blackAreaComplaints.length *
                    100)
                .toStringAsFixed(0)
            : '0';

    return Row(
      children: [
        _BlackAreaKpiCard(
          title: 'Active Zones',
          value: '${zones.length}',
          subtitle: 'Top 5 Risk Clusters',
          icon: Icons.warning_amber_rounded,
          iconColor: AppColors.danger,
        ),
        const SizedBox(width: 14),
        _BlackAreaKpiCard(
          title: 'Highest Volume',
          value: topZone.zone,
          subtitle:
              '${topZone.complaintCount} complaints',
          icon: Icons.location_city_rounded,
          iconColor: AppColors.warning,
        ),
        const SizedBox(width: 14),
        _BlackAreaKpiCard(
          title: 'Top Issue',
          value: topIssue.key,
          subtitle:
              '${topIssue.value} total cases',
          icon: Icons.auto_awesome_rounded,
          iconColor: const Color(0xFF7C3AED),
        ),
        const SizedBox(width: 14),
        _BlackAreaKpiCard(
          title: 'Resolution Rate',
          value: '$resolutionRate%',
          subtitle: 'Across black areas',
          icon: Icons.task_alt_rounded,
          iconColor: AppColors.success,
        ),
      ],
    );
  }

  // =========================================================
  // LEADERBOARD
  // =========================================================

  Widget _buildLeaderboard(
      List<ZoneIntelligence> zones,
      List<Complaint> complaints) {

    return Container(
      decoration: AppTheme.cardDecoration,
      child: ListView.builder(
        shrinkWrap: true,
        physics:
            const NeverScrollableScrollPhysics(),
        itemCount: zones.length,
        itemBuilder: (context, index) {
          final zone = zones[index];
          return _buildRankedItem(
              index + 1, zone, complaints);
        },
      ),
    );
  }

  Widget _buildRankedItem(
      int rank,
      ZoneIntelligence zone,
      List<Complaint> complaints) {

    final isTop = rank <= 2;

    return ListTile(
      onTap: () =>
          _showZoneAnalytics(zone, complaints),
      leading: CircleAvatar(
        backgroundColor:
            isTop ? AppColors.danger : AppColors.warning,
        child: Text(
          '#$rank',
          style:
              const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(zone.zone),
      subtitle: Text(
          '${zone.complaintCount} complaints\n'
          '${zone.topMainCategory} - ${zone.topSubCategory}'),
      trailing: Text(
        '${zone.trendPercentage.toStringAsFixed(1)}%',
        style: TextStyle(
          color: zone.isIncreasing
              ? AppColors.danger
              : AppColors.success,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // =========================================================
  // MAP
  // =========================================================

  Widget _buildMap(
      List<ZoneIntelligence> zones) {

    return Container(
      height: 500,
      decoration: AppTheme.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: GoogleMap(
        initialCameraPosition:
            const CameraPosition(
                target: _klangValley,
                zoom: 11),
        onMapCreated: (controller) =>
            _mapController = controller,
        circles: zones.map((zone) {
          final intensity =
              (zone.complaintCount / 50.0)
                  .clamp(0.2, 0.6);
          return Circle(
            circleId:
                CircleId(zone.zone),
            center: zone.center,
            radius:
                zone.complaintCount * 30.0,
            fillColor: Colors.red
                .withOpacity(intensity),
            strokeColor: Colors.red
                .withOpacity(intensity + 0.1),
            strokeWidth: 2,
          );
        }).toSet(),
        markers: zones.map((zone) {
          return Marker(
            markerId:
                MarkerId(zone.zone),
            position: zone.center,
            infoWindow: InfoWindow(
              title: zone.zone,
              snippet:
                  '${zone.complaintCount} complaints',
            ),
          );
        }).toSet(),
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
      ),
    );
  }

  // =========================================================
  // ANALYTICS POPUP
  // =========================================================

  void _showZoneAnalytics(
      ZoneIntelligence zone,
      List<Complaint> complaints) {

    final zoneComplaints = complaints.where((c) {
      return (c.lat - zone.center.latitude)
                  .abs() +
              (c.lng - zone.center.longitude)
                  .abs() <
          0.05;
    }).toList();

    final total = zoneComplaints.length;
    final resolved = zoneComplaints
        .where((c) => c.status == 'Resolved')
        .length;

    final resolutionRate =
        total > 0 ? (resolved / total * 100) : 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(zone.zone),
        content: Text(
            'Total: $total\n'
            'Resolved: $resolved\n'
            'Resolution Rate: ${resolutionRate.toStringAsFixed(1)}%\n\n'
            'Top Issue: ${zone.topMainCategory} - ${zone.topSubCategory}'),
      ),
    );
  }
}

// =========================================================
// KPI CARD WIDGET
// =========================================================

class _BlackAreaKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const _BlackAreaKpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.cardDecoration,
        child: Row(
          children: [
            Icon(icon,
                color: iconColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 11,
                          color:
                              AppColors.textMuted)),
                  const SizedBox(height: 4),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11,
                          color:
                              AppColors.textSecondary)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}