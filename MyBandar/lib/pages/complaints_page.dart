import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/complaint.dart';
import '../widgets/advanced_filters.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ComplaintsPage extends StatefulWidget {
  final Function(Complaint)? onComplaintTap;
  final Function(Complaint)? onEditComplaint;
  final String? initialStatusFilter;
  final String? initialPriorityFilter;

  const ComplaintsPage({super.key, this.onComplaintTap, this.onEditComplaint, this.initialStatusFilter, this.initialPriorityFilter});

  @override
  State<ComplaintsPage> createState() => _ComplaintsPageState();
}

class _ComplaintsPageState extends State<ComplaintsPage> {
  String _searchQuery = '';
  late String _statusFilter;
  String _priorityFilter = 'All';
  String _categoryFilter = 'All';
  String _zoneFilter = 'All';
  String _timeframeFilter = 'All Time';
  List<Complaint> _allComplaints = [];

  @override
  
  void initState() {
    super.initState();

    _statusFilter = widget.initialStatusFilter ?? 'All';
    _priorityFilter = widget.initialPriorityFilter ?? 'All';
    FirebaseFirestore.instance
        .collection('complaints')
        .snapshots()
        .listen((snapshot) {
      final complaints = snapshot.docs.map((doc) {
        return Complaint.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();

      setState(() {
        _allComplaints = complaints;
      });
    });
  }
  


  @override
  void didUpdateWidget(covariant ComplaintsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialStatusFilter != null && widget.initialStatusFilter != oldWidget.initialStatusFilter) {
      _statusFilter = widget.initialStatusFilter!;
    }
    if (widget.initialPriorityFilter != null && widget.initialPriorityFilter != oldWidget.initialPriorityFilter) {
      _priorityFilter = widget.initialPriorityFilter!;
    }
  }

  List<Complaint> get _filteredComplaints {
    print("All complaints length: ${_allComplaints.length}");
    return _allComplaints.where((c) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
          if (!c.id.toLowerCase().contains(q) &&
              !(c.categoryMain?.toLowerCase().contains(q) ?? false) &&
              !(c.categorySub?.toLowerCase().contains(q) ?? false) &&
              !(c.zone?.toLowerCase().contains(q) ?? false) &&
              !c.assignedOfficer.toLowerCase().contains(q) &&
              !c.description.toLowerCase().contains(q)) {
            return false;
          }
      }
      if (_statusFilter != 'All' && c.status != _statusFilter) return false;
      if (_priorityFilter != 'All' && c.priority != _priorityFilter) return false;
      if (_categoryFilter != 'All' && c.categoryMain != _categoryFilter) return false;
      if (_zoneFilter != 'All' && c.zone != _zoneFilter) return false;
      return true;
    }).toList();
  }

  // ──────────────────────────────────────────
  //  FLEX RATIOS — single source of truth
  // ──────────────────────────────────────────
  static const int _flexId       = 2;
  static const int _flexCategory = 3;
  static const int _flexZone     = 2;
  static const int _flexDate     = 2;
  static const int _flexPriority = 2;
  static const int _flexStatus   = 2;
  static const int _flexAi       = 3;
  static const int _flexOfficer  = 3;
  static const int _flexAction   = 2;

  @override
  Widget build(BuildContext context) {
    final complaints = _filteredComplaints;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Complaint Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  SizedBox(height: 4),
                  Text('Manage and track all citizen complaints across Klang Valley', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search + status/priority dropdowns
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'Search complaints...',
                          hintStyle: const TextStyle(color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildMiniDropdown('Status', _statusFilter, ['All', 'Pending', 'In Progress', 'Resolved'], (v) => setState(() => _statusFilter = v!)),
                    const SizedBox(width: 8),
                    _buildMiniDropdown('Priority', _priorityFilter, ['All', 'Urgent', 'High', 'Medium', 'Low'], (v) => setState(() => _priorityFilter = v!)),
                  ],
                ),
                const SizedBox(height: 12),
                AdvancedFilters(
                  selectedCategory: _categoryFilter,
                  selectedZone: _zoneFilter,
                  selectedTimeframe: _timeframeFilter,
                  onCategoryChanged: (v) => setState(() => _categoryFilter = v ?? 'All'),
                  onZoneChanged: (v) => setState(() => _zoneFilter = v ?? 'All'),
                  onTimeframeChanged: (v) => setState(() => _timeframeFilter = v ?? 'All'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ════════════════════════════════════════
          //  CUSTOM FLEX TABLE
          // ════════════════════════════════════════
          Container(
            decoration: AppTheme.cardDecoration,
            child: Column(
              children: [
                // ── HEADER ROW ──
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Row(
                    children: [
                      _headerCell('Complaint ID', _flexId),
                      _headerCell('Category', _flexCategory),
                      _headerCell('Zone', _flexZone),
                      _headerCell('Submitted', _flexDate),
                      _headerCell('Priority', _flexPriority),
                      _headerCell('Status', _flexStatus),
                      _headerCell('AI Verification', _flexAi),
                      _headerCell('Assigned Officer', _flexOfficer),
                      // Action header — right-aligned
                      Expanded(
                        flex: _flexAction,
                        child: const Align(
                          alignment: Alignment.centerRight,
                          child: Text('Action', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.5)),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── DATA ROWS ──
                ...complaints.map((c) {
                  return InkWell(
                    onTap: () => widget.onComplaintTap?.call(c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5))),
                      ),
                      child: Row(
                        children: [
                          // Complaint ID
                          Expanded(
                            flex: _flexId,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(c.id, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent)),
                            ),
                          ),

                          // Category
                          Expanded(
                            flex: _flexCategory,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.categoryMain ?? 'Not analyzed', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                                  Text(c.categorySub ?? '-', style: const TextStyle(fontSize: 11, color: AppColors.textMuted), overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          ),

                          // Zone
                          Expanded(
                            flex: _flexZone,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                                child: Text(c.zone ?? 'Unknown', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                              ),
                            ),
                          ),

                          // Submitted
                          Expanded(
                            flex: _flexDate,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(c.submittedDate, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            ),
                          ),

                          // Priority
                          Expanded(
                            flex: _flexPriority,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _buildPriorityBadge(c.priority),
                            ),
                          ),

                          // Status
                          Expanded(
                            flex: _flexStatus,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _buildStatusBadge(c.status),
                            ),
                          ),

                          // AI Verification
                          Expanded(
                            flex: _flexAi,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _buildAiVerificationBadge(c.isVerifiedByAuthority, c.status, c.aiVerificationStatus),
                            ),
                          ),

                          // Assigned Officer
                          Expanded(
                            flex: _flexOfficer,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    child: Text(
                                      c.assignedOfficer.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(),
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(c.assignedOfficer, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ),
                          ),

                          // Action — right-aligned
                          Expanded(
                            flex: _flexAction,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () => widget.onComplaintTap?.call(c),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                                      child: const Icon(Icons.visibility_rounded, size: 16, color: AppColors.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  InkWell(
                                    onTap: () => widget.onEditComplaint?.call(c),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                                      child: const Icon(Icons.edit_rounded, size: 16, color: AppColors.textSecondary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                // Record count footer
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  child: Row(
                    children: [
                      Text('Showing ${complaints.length} complaints', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  //  HELPERS
  // ──────────────────────────────────────────

  /// Reusable header cell — all left-aligned
  Widget _headerCell(String label, int flex) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.5)),
      ),
    );
  }

  Widget _buildMiniDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text('$label: $e', style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String? priority) {
  // If AI has not analyzed yet
  if (priority == null) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: const Text(
        'Not analyzed',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Color color;

  switch (priority) {
    case 'Urgent':
      color = AppColors.danger;
      break;
    case 'High':
      color = const Color(0xFFF97316);
      break;
    case 'Medium':
      color = AppColors.warning;
      break;
    case 'Low':
      color = AppColors.success;
      break;
    default:
      color = Colors.grey;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(
      priority,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

  Widget _buildStatusBadge(String status) {
    Color color;
    IconData icon;
    switch (status) {
      case 'Pending': color = AppColors.warning; icon = Icons.schedule_rounded; break;
      case 'In Progress': color = AppColors.info; icon = Icons.autorenew_rounded; break;
      case 'Resolved': color = AppColors.success; icon = Icons.check_circle_rounded; break;
      default: color = AppColors.textMuted; icon = Icons.circle; break;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }

  Widget _buildAiVerificationBadge(bool isVerified, String status, String aiVerificationStatus) {
    // Rejected state
    if (aiVerificationStatus == 'Rejected') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cancel_rounded, size: 13, color: AppColors.danger),
            SizedBox(width: 4),
            Text('Rejected', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.danger)),
          ],
        ),
      );
    }
    // Rule 2: In Progress / Resolved → always Verified
    // Rule 1: Pending → check isVerifiedByAuthority
    if (isVerified || status == 'In Progress' || status == 'Resolved') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.successLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_rounded, size: 13, color: AppColors.success),
            SizedBox(width: 4),
            Text('Verified', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success)),
          ],
        ),
      );
    }

    // Rule 1b: Pending + unverified → Pending AI
    const badgeColor = Color(0xFF7C3AED);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.psychology_rounded, size: 13, color: badgeColor),
          SizedBox(width: 4),
          Text('Pending AI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: badgeColor)),
        ],
      ),
    );
  }
}
