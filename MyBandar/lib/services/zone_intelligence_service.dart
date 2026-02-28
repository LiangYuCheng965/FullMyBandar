import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/zone_intelligence.dart';
import '../models/complaint.dart';

class ZoneIntelligenceService {
  static List<ZoneIntelligence> calculate(List<Complaint> complaints) {
    final now = DateTime.now();
    final last30 = now.subtract(const Duration(days: 30));
    final previous30 = now.subtract(const Duration(days: 60));

    final valid = complaints
        .where((c) => c.lat != 0 && c.lng != 0 && c.zone != null)
        .toList();

    Map<String, double> zoneScores = {};
    Map<String, List<Complaint>> zoneAllComplaints = {};
    Map<String, List<Complaint>> zoneRecent = {};
    Map<String, List<Complaint>> zonePrevious = {};

    // ---------- GROUPING ----------
    for (var c in valid) {
      final zone = c.zone ?? "Unknown";

      zoneAllComplaints.putIfAbsent(zone, () => []);
      zoneAllComplaints[zone]!.add(c);

      // Score weighting
      double weight = 1;
      if (c.priority == 'Urgent') weight = 3;
      else if (c.status == 'Pending') weight = 2;

      zoneScores[zone] = (zoneScores[zone] ?? 0) + weight;

      // Time split
      final created = c.createdAt;

      if (created.isAfter(last30)) {
        zoneRecent.putIfAbsent(zone, () => []);
        zoneRecent[zone]!.add(c);
      } else if (created.isAfter(previous30) && created.isBefore(last30)) {
        zonePrevious.putIfAbsent(zone, () => []);
        zonePrevious[zone]!.add(c);
      }
    }

    final sorted = zoneScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // ---------- BUILD TOP 5 ----------
    return sorted.take(5).map((entry) {
      final zone = entry.key;
      final complaintsInZone = zoneAllComplaints[zone]!;

      // ---- CENTROID ----
      double avgLat = complaintsInZone
              .map((c) => c.lat)
              .reduce((a, b) => a + b) /
          complaintsInZone.length;

      double avgLng = complaintsInZone
              .map((c) => c.lng)
              .reduce((a, b) => a + b) /
          complaintsInZone.length;

      // ---- TOP CATEGORY PAIR ----
      Map<String, _PairStats> pairStats = {};

      for (var c in complaintsInZone) {
        if (c.categoryMain == null || c.categorySub == null) continue;

        final key = "${c.categoryMain}|${c.categorySub}";

        pairStats.putIfAbsent(key, () => _PairStats());

        pairStats[key]!.total += 1;

        if (c.priority == 'Urgent') {
          pairStats[key]!.urgent += 1;
        }
      }

      String topMainCategory = "Unknown";
      String topSubCategory = "Unknown";

      if (pairStats.isNotEmpty) {
        final topEntry = pairStats.entries.reduce((a, b) {
          if (a.value.total > b.value.total) return a;
          if (a.value.total < b.value.total) return b;

          if (a.value.urgent > b.value.urgent) return a;
          if (a.value.urgent < b.value.urgent) return b;

          return a;
        });

        final parts = topEntry.key.split('|');
        topMainCategory = parts[0];
        topSubCategory = parts[1];
      }

      // ---- TREND ----
      final recentCount = zoneRecent[zone]?.length ?? 0;
      final previousCount = zonePrevious[zone]?.length ?? 0;

      double trendPercentage = 0;
      bool isIncreasing = false;

      if (previousCount > 0) {
        trendPercentage =
            ((recentCount - previousCount) / previousCount) * 100;
        isIncreasing = trendPercentage > 0;
      }

      // ---- URGENT & PENDING ----
      final urgentCount =
          complaintsInZone.where((c) => c.priority == 'Urgent').length;

      final pendingCount =
          complaintsInZone.where((c) => c.status == 'Pending').length;

      return ZoneIntelligence(
        zone: zone,
        score: entry.value,
        center: LatLng(avgLat, avgLng),
        complaintCount: complaintsInZone.length,
        topMainCategory: topMainCategory,
        topSubCategory: topSubCategory,
        trendPercentage: trendPercentage.abs(),
        isIncreasing: isIncreasing,
        urgentCount: urgentCount,
        pendingCount: pendingCount,
      );
    }).toList();
  }
}

class _PairStats {
  int total = 0;
  int urgent = 0;
}