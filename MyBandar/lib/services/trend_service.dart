import '../models/complaint.dart';

class TrendService {

  static Map<String, double> calculateMonthlyTrend(
      List<Complaint> complaints) {

    Map<String, double> monthly = {};

    for (var c in complaints) {
      final month =
          "${c.createdAt.year}-${c.createdAt.month.toString().padLeft(2, '0')}";

      monthly[month] = (monthly[month] ?? 0) + 1;
    }

    final sorted = Map.fromEntries(
      monthly.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key)),
    );

    return sorted;
  }
}