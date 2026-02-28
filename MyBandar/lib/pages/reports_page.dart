import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/complaint.dart';

class ReportsPage extends StatefulWidget {
  final List<Complaint> complaints;
  const ReportsPage({super.key,required this.complaints,});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedCategory = 'All';
  String _selectedZone = 'All';
  String _selectedFormat = 'PDF';
  bool _exporting = false;
  late List<Complaint> _allComplaints;

  @override
void initState() {
  super.initState();
  _allComplaints = widget.complaints;
}
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text('Reports & Data Export', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Generate custom reports and export complaint data', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          // Filters card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.cardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.filter_alt_rounded, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Text('Report Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 20),

                // Date range row
                Row(
                  children: [
                    Expanded(child: _buildDateField('Start Date', _startDate, (d) => setState(() => _startDate = d))),
                    const SizedBox(width: 14),
                    Expanded(child: _buildDateField('End Date', _endDate, (d) => setState(() => _endDate = d))),
                    const SizedBox(width: 14),
                    Expanded(child: _buildDropdown('Category', _selectedCategory, [
  'All',
  ..._allComplaints
      .map((c) => c.categoryMain ?? '')
      .where((c) => c.isNotEmpty)
      .toSet()
], (v) => setState(() => _selectedCategory = v!))),
                    const SizedBox(width: 14),
                    Expanded(child: _buildDropdown('Zone', _selectedZone, [
  'All',
  ..._allComplaints
      .map((c) => c.zone ?? '')
      .where((z) => z.isNotEmpty)
      .toSet()
], (v) => setState(() => _selectedZone = v!))),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: _buildDropdown('Export Format', _selectedFormat, ['PDF', 'CSV', 'Excel'], (v) => setState(() => _selectedFormat = v!))),
                    const SizedBox(width: 14),
                    const Expanded(flex: 3, child: SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _exporting ? null : _exportData,
                      icon: _exporting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.download_rounded, size: 18),
                      label: Text(_exporting ? 'Exporting...' : 'Export Data'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                          _selectedCategory = 'All';
                          _selectedZone = 'All';
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reset Filters'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.cardBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent exports
          Container(
            decoration: AppTheme.cardDecoration,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text('Recent Reports', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.cardBorder),
                _buildReportRow('Monthly Complaint Summary — Feb 2026', 'PDF', '2.3 MB', '2026-02-22'),
                _buildReportRow('Black Area Analysis Q1 2026', 'PDF', '4.1 MB', '2026-02-20'),
                _buildReportRow('Road Infrastructure Report', 'Excel', '1.8 MB', '2026-02-15'),
                _buildReportRow('Drainage & Flooding Data Export', 'CSV', '0.9 MB', '2026-02-10'),
                _buildReportRow('Annual KPI Dashboard 2025', 'PDF', '5.7 MB', '2026-01-31'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _exportData() async {
    setState(() => _exporting = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _exporting = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report exported successfully as $_selectedFormat'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Widget _buildDateField(String label, DateTime? value, ValueChanged<DateTime> onPicked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            );
            if (picked != null) onPicked(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Text(
                  value != null ? '${value.day}/${value.month}/${value.year}' : 'Select date',
                  style: TextStyle(fontSize: 13, color: value != null ? AppColors.textPrimary : AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: onChanged,
              borderRadius: BorderRadius.circular(10),
              isExpanded: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportRow(String name, String format, String size, String date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5)))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: format == 'PDF' ? AppColors.dangerLight : format == 'CSV' ? AppColors.successLight : AppColors.infoLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              format == 'PDF' ? Icons.picture_as_pdf_rounded : format == 'CSV' ? Icons.table_chart_rounded : Icons.grid_on_rounded,
              color: format == 'PDF' ? AppColors.danger : format == 'CSV' ? AppColors.success : AppColors.info,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                Text('$format • $size • $date', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          InkWell(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.download_rounded, size: 18, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
