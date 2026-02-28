import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smart_city_dashboard/models/zone_intelligence.dart';
import '../theme.dart';
import '../models/complaint.dart';

class MapSection extends StatefulWidget {
  final List<Complaint> complaints;
  final ValueChanged<Complaint>? onMarkerTap;
  final List<ZoneIntelligence> zones;

const MapSection({
  super.key,
  required this.complaints,
  required this.zones,
  this.onMarkerTap,
});
  @override
  State<MapSection> createState() => _MapSectionState();
}

class _MapSectionState extends State<MapSection> {
  GoogleMapController? _controller;
  bool showHeatmap = false;
  Set<String> activeFilters = {'Pending', 'Urgent'};

  // Center on Klang Valley
  static const _klangValley = LatLng(3.1390, 101.6869);

  Set<Marker> _buildGoogleMarkers() {
  final filtered = widget.complaints.where((c) {
    if (activeFilters.contains(c.status)) return true;
    if (activeFilters.contains('Urgent') && c.priority == 'Urgent') return true;
    return false;
  }).toList();

  return filtered
      .where((c) => c.lat != 0 && c.lng != 0)
      .map((c) {
    double hue;

    if (c.priority == 'Urgent') {
      hue = BitmapDescriptor.hueRed;
    } else if (c.status == 'Pending') {
      hue = BitmapDescriptor.hueOrange;
    } else if (c.status == 'In Progress') {
      hue = BitmapDescriptor.hueAzure;
    } else {
      hue = BitmapDescriptor.hueGreen;
    }

    return Marker(
      markerId: MarkerId(c.id),
      position: LatLng(c.lat, c.lng),
      icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      infoWindow: InfoWindow(
        title: '${c.categoryMain ?? "Unknown"} — ${c.categorySub ?? "-"}',
        snippet: '${c.zone ?? "Unknown"} • ${c.status} • ${c.priority ?? "-"}',
      ),
      onTap: () => widget.onMarkerTap?.call(c),
    );
  }).toSet();
}

Set<Circle> _buildHeatCircles() {
  return widget.zones.map((zone) {

    // Scale intensity based on score
    final intensity = (zone.score / 20).clamp(0.25, 0.65);

    // Scale radius based on complaint count
    final radius = 200 + (zone.complaintCount * 30);

    return Circle(
      circleId: CircleId("zone_${zone.zone}"),
      center: zone.center,
      radius: radius.toDouble(),
      fillColor: Colors.red.withOpacity(intensity),
      strokeWidth: 0,
    );
  }).toSet();
}

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.map_rounded, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text('Complaint Map Monitoring', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          _buildToggle('Markers', !showHeatmap, () => setState(() => showHeatmap = false)),
                          _buildToggle('Heatmap', showHeatmap, () => setState(() => showHeatmap = true)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => _controller?.animateCamera(CameraUpdate.newLatLngZoom(_klangValley, 12)),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.center_focus_strong_rounded, size: 18, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Status filter chips
          if (!showHeatmap)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const Text('Show:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    _buildFilterChip('Urgent', AppColors.danger),
                    const SizedBox(width: 6),
                    _buildFilterChip('Pending', AppColors.warning),
                    const SizedBox(width: 6),
                    _buildFilterChip('In Progress', AppColors.info),
                    const SizedBox(width: 6),
                    _buildFilterChip('Resolved', AppColors.success),
                  ],
                ),
              ),
            ),

          // Google Map
          SizedBox(
            height: 400,
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(target: _klangValley, zoom: 12),
              onMapCreated: (controller) => _controller = controller,
              markers: showHeatmap ? {} : _buildGoogleMarkers(),
              circles: showHeatmap ? _buildHeatCircles() : {},
              mapType: MapType.normal,
              zoomControlsEnabled: true,
              myLocationButtonEnabled: false,
              mapToolbarEnabled: false,
              style: _mapStyle,
            ),
          ),

          // Marker color legend
          if (!showHeatmap)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  const Text('Legend:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                  const SizedBox(width: 10),
                  _buildLegendItem(Colors.red, 'Urgent'),
                  const SizedBox(width: 12),
                  _buildLegendItem(Colors.orange, 'Pending'),
                  const SizedBox(width: 12),
                  _buildLegendItem(Colors.blue, 'In Progress'),
                  const SizedBox(width: 12),
                  _buildLegendItem(Colors.green, 'Resolved'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String status, Color color) {
    final isActive = activeFilters.contains(status);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isActive) {
            activeFilters.remove(status);
          } else {
            activeFilters.add(status);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.12) : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? color.withValues(alpha: 0.4) : AppColors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: isActive ? color : AppColors.textMuted.withValues(alpha: 0.3), shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(status, style: TextStyle(fontSize: 11, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, color: isActive ? color : AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isActive ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 3)],
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  // Subtle gray map styling
  static const String _mapStyle = '''[
    {"featureType":"administrative","elementType":"labels.text.fill","stylers":[{"color":"#6b7280"}]},
    {"featureType":"landscape","elementType":"geometry.fill","stylers":[{"color":"#f3f4f6"}]},
    {"featureType":"poi","elementType":"labels","stylers":[{"visibility":"off"}]},
    {"featureType":"poi.park","elementType":"geometry.fill","stylers":[{"color":"#d1fae5"}]},
    {"featureType":"road.highway","elementType":"geometry.fill","stylers":[{"color":"#e5e7eb"}]},
    {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#d1d5db"}]},
    {"featureType":"road.arterial","elementType":"geometry.fill","stylers":[{"color":"#f9fafb"}]},
    {"featureType":"road.local","elementType":"geometry.fill","stylers":[{"color":"#ffffff"}]},
    {"featureType":"transit","stylers":[{"visibility":"off"}]},
    {"featureType":"water","elementType":"geometry.fill","stylers":[{"color":"#dbeafe"}]},
    {"featureType":"water","elementType":"labels","stylers":[{"visibility":"off"}]}
  ]''';
}
