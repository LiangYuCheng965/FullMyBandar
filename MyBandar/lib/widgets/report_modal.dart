import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../theme.dart';
import '../models/complaint.dart';
import '../services/zone_intelligence_service.dart';
import '../models/zone_intelligence.dart';

class ReportModal extends StatefulWidget {
  final List<Complaint> complaints;

  const ReportModal({
    super.key,
    required this.complaints,
  });

static void show(BuildContext context, List<Complaint> complaints) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (context) => ReportModal(complaints: complaints),
  );
}

  @override
  State<ReportModal> createState() => _ReportModalState();
}

class _ReportModalState extends State<ReportModal> {
  late final List<ZoneIntelligence> _zones;

@override
void initState() {
  super.initState();
  _zones = ZoneIntelligenceService.calculate(widget.complaints);
}
  String _selectedFormat = 'PDF';
  String _dateRange = 'Last 30 Days';
  bool _includeHeatmap = true;
  bool _includeTable = true;
  bool _isGenerating = false;
  
  static const _klangValley = LatLng(3.1390, 101.6869);

  Set<Circle> _buildPreviewCircles() {
    return _zones.map((z) {
      final isHighRisk = z.complaintCount > 30;
      return Circle(
        circleId: CircleId(z.zone),
        center: z.center,
        radius: z.complaintCount * 30.0,
        fillColor: isHighRisk ? Colors.red.withValues(alpha: 0.35) : Colors.orange.withValues(alpha: 0.3),
        strokeColor: isHighRisk ? Colors.red.withValues(alpha: 0.6) : Colors.orange.withValues(alpha: 0.5),
        strokeWidth: 2,
      );
    }).toSet();
  }

  /// Generate AI advice for a specific zone based on complaints data
// --- AI Advice Method ---
String _generateAiAdvice(ZoneIntelligence zone) {
  final buffer = StringBuffer();

  buffer.writeln(
      'ZONE RISK LEVEL: ${zone.isIncreasing ? "Escalating" : "Stabilising"} (${zone.trendPercentage.toStringAsFixed(1)}% trend change).');

  buffer.writeln(
      'Total complaints recorded: ${zone.complaintCount}.');

  buffer.writeln(
      'Primary issue cluster: ${zone.topMainCategory} - ${zone.topSubCategory}.');

  if (zone.urgentCount > 0) {
    buffer.writeln(
        'ALERT: ${zone.urgentCount} urgent case(s) require immediate intervention.');
  }

  if (zone.pendingCount > 0) {
    buffer.writeln(
        'Pending workload: ${zone.pendingCount} case(s) awaiting resolution.');
  }

  if (zone.isIncreasing) {
    buffer.writeln(
        'RECOMMENDATION: Increase manpower allocation and initiate rapid response task force for this zone.');
  } else {
    buffer.writeln(
        'RECOMMENDATION: Maintain monitoring and preventive maintenance operations.');
  }

  return buffer.toString();
}

  Future<void> _generateAndDownloadPdf() async {
    setState(() => _isGenerating = true);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (context) {
          return [
            // Header
            pw.Container(
              padding: pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#1E3A5F'),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('MyBandar -- Black Area Intelligence Report',
                      style: pw.TextStyle(color: PdfColors.white, fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text('Generated: ${DateTime.now().toString().substring(0, 16)} | Range: $_dateRange',
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary stats
            pw.Text('Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _pdfStatBox('Total Zones', '${_zones.length}'),
                _pdfStatBox('Total Complaints', '${_zones.fold<int>(0, (sum, z) => sum + z.complaintCount)}'),
                _pdfStatBox('Highest Risk', _zones.first.zone),
              ],
            ),
            pw.SizedBox(height: 20),

            // Data table
            if (_includeTable) ...[
              pw.Text('High-Risk Zone Data', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.white),
                headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#1E3A5F')),
                cellStyle: pw.TextStyle(fontSize: 10),
                cellPadding: pw.EdgeInsets.all(6),
                headers: ['#', 'Zone', 'Complaints', 'Top Issue', 'Trend'],
                data: _zones.asMap().entries.map((e) {
                  final z = e.value;
                  return [
                    '${e.key + 1}',
                    z.zone,
                    '${z.complaintCount}',
                    '${z.topMainCategory} - ${z.topSubCategory}',
                    '${z.isIncreasing ? "[UP]" : "[DOWN]"} ${z.trendPercentage.toStringAsFixed(1)}%',
                  ];
                }).toList(),
              ),
            ],
            pw.SizedBox(height: 24),

            // AI-Generated Advice per Zone
            pw.Text('AI-Generated Recommendations', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text('Actionable insights generated by analysing all cases per high-risk zone.',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            pw.SizedBox(height: 12),

            ..._zones.asMap().entries.map((entry) {
              final i = entry.key;
              final zone = entry.value;
              final advice = _generateAiAdvice(zone);

              return pw.Container(
                margin: pw.EdgeInsets.only(bottom: 14),
                padding: pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(6),
                  color: i < 2 ? PdfColor.fromHex('#FEF2F2') : PdfColor.fromHex('#FFFBEB'),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      children: [
                        pw.Text('${i + 1}. ${zone.zone}',
                            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        pw.Spacer(),
                        pw.Text(
                          '${zone.isIncreasing ? "[UP]" : "[DOWN]"} ${zone.trendPercentage}%',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: zone.isIncreasing ? PdfColors.red : PdfColors.green,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text('${zone.complaintCount} complaints | Top Issue: ${zone.topMainCategory} - ${zone.topSubCategory}',
                        style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.SizedBox(height: 8),
                    pw.Text(advice, style: pw.TextStyle(fontSize: 10, lineSpacing: 3)),
                  ],
                ),
              );
            }),

            pw.SizedBox(height: 16),

            // Footer note
            pw.Container(
              padding: pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#FEF3C7'),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                'This report is auto-generated by MyBandar Admin Dashboard. Data is based on citizen-reported complaints and AI analysis. Recommendations are AI-generated and should be reviewed by officers before action.',
                style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#92400E')),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'MyBandar_BlackArea_Report.pdf');

    if (mounted) {
      setState(() => _isGenerating = false);
      Navigator.pop(context);
    }
  }

  pw.Widget _pdfStatBox(String label, String value) {
    return pw.Container(
      width: 150,
      padding: pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          pw.Text(value, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 2),
          pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 700,
        constraints: const BoxConstraints(maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.cardBorder),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.assessment_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generate Black Area Report',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Export heatmap snapshot and high-risk zone data',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Heatmap preview — real Google Map
                    const Text(
                      'Heatmap Preview',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: GoogleMap(
                        initialCameraPosition: const CameraPosition(target: _klangValley, zoom: 11),
                        circles: _buildPreviewCircles(),
                        markers: _zones.map((z) {
                          return Marker(
                            markerId: MarkerId(z.zone),
                            position: z.center,
                            infoWindow: InfoWindow(
                            title: z.zone,
                            snippet: '${z.complaintCount} complaints',
                          ),
                        );
                      }).toSet(),
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Top 5 zones table
                    const Text(
                      'Top 5 High-Risk Zones',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          // Header row
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10)),
                            ),
                            child: const Row(
                              children: [
                                SizedBox(width: 36, child: Text('#', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                                Expanded(flex: 3, child: Text('Zone', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                                Expanded(flex: 1, child: Text('Count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                                Expanded(flex: 2, child: Text('Top Issue', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                                Expanded(flex: 1, child: Text('Trend', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
                              ],
                            ),
                          ),
                          ..._zones
                              .asMap()
                              .entries
                              .map((entry) {
                            final i = entry.key;
                            final z = entry.value;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                border: Border(top: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5))),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 36, child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
                                  Expanded(flex: 3, child: Text(z.zone, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
                                  Expanded(flex: 1, child: Text('${z.complaintCount}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                                  Expanded(flex: 2, child: Text('${z.topMainCategory} - ${z.topSubCategory}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                                  Expanded(
                                    flex: 1,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          z.isIncreasing ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                          size: 12,
                                          color: z.isIncreasing ? AppColors.danger : AppColors.success,
                                        ),
                                        Text(
                                          '${z.trendPercentage}%',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: z.isIncreasing ? AppColors.danger : AppColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Report options
                    const Text(
                      'Report Options',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOptionDropdown(
                            'Date Range',
                            _dateRange,
                            ['Last 7 Days', 'Last 30 Days', 'Last 90 Days', 'Custom'],
                            (v) => setState(() => _dateRange = v!),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildOptionDropdown(
                            'Format',
                            _selectedFormat,
                            ['PDF', 'CSV', 'Excel'],
                            (v) => setState(() => _selectedFormat = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildToggle(
                      'Include Heatmap Snapshot',
                      _includeHeatmap,
                      (v) => setState(() => _includeHeatmap = v),
                    ),
                    const SizedBox(height: 8),
                    _buildToggle(
                      'Include Data Table',
                      _includeTable,
                      (v) => setState(() => _includeTable = v),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.cardBorder),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.cardBorder),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _generateAndDownloadPdf,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                        _isGenerating ? 'Generating...' : 'Generate & Download'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: onChanged,
              borderRadius: BorderRadius.circular(10),
              isExpanded: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 24,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
