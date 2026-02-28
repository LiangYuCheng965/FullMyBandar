import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/complaint.dart';

class KpiCardsRow extends StatelessWidget {
  final List<Complaint> complaints;

  const KpiCardsRow({
    super.key,
    required this.complaints,
    this.onKpiTap,
  });

  final Function(String filter)? onKpiTap;
  @override
  Widget build(BuildContext context) {
    // Compute KPI values dynamically from actual complaints data
    
    final total = complaints.length;
    final pending = complaints.where((c) => c.status == 'Pending').length;
    final inProgress = complaints.where((c) => c.status == 'In Progress').length;
    final resolved = complaints.where((c) => c.status == 'Resolved').length;
    final urgent = complaints.where((c) => c.priority == 'Urgent').length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _KpiCard(
              icon: Icons.description_rounded,
              iconBgColor: const Color(0xFFDBEAFE),
              iconColor: const Color(0xFF3B82F6),
              value: '$total',
              label: 'Total Complaints',
              sublabel: 'February 2026',
              trend: '+8.2%',
              trendUp: true,
              onTap: () => onKpiTap?.call('All'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KpiCard(
              icon: Icons.pending_actions_rounded,
              iconBgColor: const Color(0xFFFEF3C7),
              iconColor: const Color(0xFFD97706),
              value: '$pending',
              label: 'Pending Cases',
              trend: '-3.1%',
              trendUp: false,
              onTap: () => onKpiTap?.call('Pending'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KpiCard(
              icon: Icons.warning_rounded,
              iconBgColor: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFEF4444),
              value: '$urgent',
              label: 'Urgent Cases',
              trend: '+2',
              trendUp: true,
              onTap: () => onKpiTap?.call('priority:Urgent'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KpiCard(
              icon: Icons.engineering_rounded,
              iconBgColor: const Color(0xFFE0E7FF),
              iconColor: const Color(0xFF6366F1),
              value: '$inProgress',
              label: 'In Progress',
              trend: '+5.4%',
              trendUp: true,
              onTap: () => onKpiTap?.call('In Progress'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KpiCard(
              icon: Icons.check_circle_rounded,
              iconBgColor: const Color(0xFFD1FAE5),
              iconColor: const Color(0xFF10B981),
              value: '$resolved',
              label: 'Resolved Cases',
              trend: '+12.5%',
              trendUp: true,
              onTap: () => onKpiTap?.call('Resolved'),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatefulWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String value;
  final String label;
  final String? sublabel;
  final String? trend;
  final bool? trendUp;
  final VoidCallback? onTap;

  const _KpiCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.value,
    required this.label,
    this.sublabel,
    this.trend,
    this.trendUp,
    this.onTap,
  });

  @override
  State<_KpiCard> createState() => _KpiCardState();
}

class _KpiCardState extends State<_KpiCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _hovering ? AppColors.primary.withValues(alpha: 0.3) : AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: _hovering ? AppColors.primary.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                blurRadius: _hovering ? 16 : 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: widget.iconBgColor, borderRadius: BorderRadius.circular(8)),
                    child: Icon(widget.icon, color: widget.iconColor, size: 20),
                  ),
                  if (widget.trend != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: widget.trendUp == true
                            ? (widget.label.contains('Pending') ? AppColors.successLight : AppColors.dangerLight)
                            : AppColors.successLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.trendUp == true ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                            size: 12,
                            color: widget.trendUp == true
                                ? (widget.label.contains('Pending') ? AppColors.success : AppColors.danger)
                                : AppColors.success,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            widget.trend!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: widget.trendUp == true
                                  ? (widget.label.contains('Pending') ? AppColors.success : AppColors.danger)
                                  : AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text(widget.label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  if (widget.sublabel != null)
                    Text(widget.sublabel!, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
