class ZoneUtils {

  static String determineZone(
    double lat,
    double lng,
    String? address,
  ) {

    // 1️⃣ Try address first
    if (address != null && address.isNotEmpty) {
      final zoneFromAddress = _zoneFromAddress(address);
      if (zoneFromAddress != "Unknown") {
        return zoneFromAddress;
      }
    }

    // 2️⃣ Fallback to lat/lng
    return _zoneFromLatLng(lat, lng);
  }

  static String _zoneFromAddress(String address) {
    final lower = address.toLowerCase();

    if (lower.contains("kuala lumpur")) return "DBKL";
    if (lower.contains("petaling jaya")) return "MBPJ";
    if (lower.contains("shah alam")) return "MBSA";
    if (lower.contains("subang") || lower.contains("puchong")) return "MBSJ";
    if (lower.contains("ampang")) return "MPAJ";
    if (lower.contains("kajang")) return "MPKj";
    if (lower.contains("klang")) return "MPK";
    if (lower.contains("sepang") || lower.contains("cyberjaya")) return "MPSepang";
    if (lower.contains("hulu selangor")) return "MPHS";
    if (lower.contains("kuala langat")) return "MDKL";
    if (lower.contains("sabak bernam")) return "MDSB";

    return "Unknown";
  }

static String _zoneFromLatLng(double lat, double lng) {

  // ───────────── KLANG (MPK) ─────────────
  if (lat >= 2.90 && lat <= 3.15 &&
      lng >= 101.25 && lng <= 101.45) {
    return "MPK";
  }

  // ───────────── SEPANG ─────────────
  if (lat >= 2.60 && lat <= 2.95 &&
      lng >= 101.55 && lng <= 101.75) {
    return "MPSepang";
  }

  // ───────────── KUALA LANGAT ─────────────
  if (lat >= 2.70 && lat <= 3.00 &&
      lng >= 101.35 && lng <= 101.60) {
    return "MDKL";
  }

  // ───────────── KAJANG ─────────────
  if (lat >= 2.95 && lat <= 3.15 &&
      lng >= 101.70 && lng <= 101.90) {
    return "MPKj";
  }

  // ───────────── AMPANG JAYA ─────────────
  if (lat >= 3.10 && lat <= 3.25 &&
      lng >= 101.65 && lng <= 101.85) {
    return "MPAJ";
  }

  // ───────────── PETALING JAYA ─────────────
  if (lat >= 3.05 && lat <= 3.20 &&
      lng >= 101.55 && lng <= 101.70) {
    return "MBPJ";
  }

  // ───────────── SUBANG JAYA ─────────────
  if (lat >= 3.00 && lat <= 3.15 &&
      lng >= 101.50 && lng <= 101.65) {
    return "MBSJ";
  }

  // ───────────── SHAH ALAM ─────────────
  if (lat >= 3.00 && lat <= 3.25 &&
      lng >= 101.35 && lng <= 101.60) {
    return "MBSA";
  }
  // ───────────── KUALA LUMPUR (DBKL) ─────────────
  if (lat >= 3.00 && lat <= 3.25 &&
      lng >= 101.60 && lng <= 101.75) {
    return "DBKL";
}

  // ───────────── SELAYANG ─────────────
  if (lat >= 3.20 && lat <= 3.40 &&
      lng >= 101.55 && lng <= 101.75) {
    return "MPS";
  }

  // ───────────── HULU SELANGOR ─────────────
  if (lat >= 3.30 && lat <= 3.70 &&
      lng >= 101.45 && lng <= 101.75) {
    return "MPHS";
  }

  // ───────────── SABAK BERNAM ─────────────
  if (lat >= 3.40 && lat <= 3.80 &&
      lng >= 100.90 && lng <= 101.30) {
    return "MDSB";
  }

  return "Unknown";
}
}
