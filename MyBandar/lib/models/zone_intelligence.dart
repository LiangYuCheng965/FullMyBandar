import 'package:google_maps_flutter/google_maps_flutter.dart';

class ZoneIntelligence {
  final String zone;
  final double score;
  final LatLng center;
  final int complaintCount;

  final String topMainCategory;
  final String topSubCategory;

  final double trendPercentage;
  final bool isIncreasing;

  final int urgentCount;
  final int pendingCount;

  ZoneIntelligence({
    required this.zone,
    required this.score,
    required this.center,
    required this.complaintCount,
    required this.topMainCategory,
    required this.topSubCategory,
    required this.trendPercentage,
    required this.isIncreasing,
    required this.urgentCount,
    required this.pendingCount,
  });
}