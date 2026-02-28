import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme.dart';
import '../models/complaint.dart';
import '../services/firestore_service.dart';

/// Off-canvas sidebar drawer for incident details with AI verification
class IncidentDrawer extends StatefulWidget {
  final Complaint? complaint;
  final bool isOpen;
  final VoidCallback onClose;
  final VoidCallback? onUpdated;

  const IncidentDrawer({
    super.key,
    required this.complaint,
    required this.isOpen,
    required this.onClose,
    this.onUpdated,
  });

  @override
  State<IncidentDrawer> createState() => _IncidentDrawerState();
}

class _IncidentDrawerState extends State<IncidentDrawer> {
  final _service = FirestoreService();
  bool _verifying = false;
  bool _updatingStatus = false;
  late bool _verified;
  late bool _rejected;
  late String _rejectionReason;
  String? _address;
  bool _loadingAddress = false;

  @override
  void didUpdateWidget(covariant IncidentDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.complaint != oldWidget.complaint) {
      final c = widget.complaint;
      _verified = (c?.isVerifiedByAuthority ?? false) || c?.status == 'In Progress' || c?.status == 'Resolved';
      _rejected = c?.aiVerificationStatus == 'Rejected';
      _rejectionReason = c?.rejectionReason ?? '';
      _address = null;
      if (widget.complaint != null) _fetchAddress(widget.complaint!);
    }
  }

  @override
  void initState() {
    super.initState();
    final c = widget.complaint;
    _verified = (c?.isVerifiedByAuthority ?? false) || c?.status == 'In Progress' || c?.status == 'Resolved';
    _rejected = c?.aiVerificationStatus == 'Rejected';
    _rejectionReason = c?.rejectionReason ?? '';
    if (widget.complaint != null) _fetchAddress(widget.complaint!);
  }

  Future<void> _fetchAddress(Complaint c) async {
    setState(() => _loadingAddress = true);
    try {
      final url = 'https://maps.googleapis.com/maps/api/geocode/json?latlng=${c.lat},${c.lng}&key=AIzaSyBXvPWz80HJWrAd74AH2GRnddfLoXUFHeQ';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && (data['results'] as List).isNotEmpty) {
          setState(() => _address = data['results'][0]['formatted_address']);
        } else {
          setState(() => _address = 'Address not available');
        }
      } else {
        setState(() => _address = 'Address not available');
      }
    } catch (e) {
      setState(() => _address = 'Address not available');
    }
    setState(() => _loadingAddress = false);
  }

  Future<void> _openInGoogleMaps(double lat, double lng) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      top: 0,
      bottom: 0,
      right: widget.isOpen ? 0 : -420,
      width: 420,
      child: Material(
        elevation: 16,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(left: BorderSide(color: AppColors.cardBorder, width: 1)),
          ),
          child: widget.complaint == null ? const SizedBox.shrink() : _buildContent(widget.complaint!),
        ),
      ),
    );
  }

  Widget _buildContent(Complaint c) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _statusColor(c.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.report_rounded, color: _statusColor(c.status), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Incident Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text(c.id, style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              InkWell(
                onTap: widget.onClose,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),

        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo placeholder
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                 child: c.photoUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                        c.photoUrl,   
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera_rounded,
                             size: 36, color: AppColors.textMuted),
                        const SizedBox(height: 8),
                        const Text(
                          'No photo',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                     ],
                    ),
                ),
                const SizedBox(height: 16),

                // Status & Priority row
                Row(
                  children: [
                    _buildBadge(c.status, _statusColor(c.status)),
                    const SizedBox(width: 8),
                    _buildBadge(c.priority ?? 'Not analyzed', _priorityColor(c.priority)),
                    const Spacer(),
                    // Verification badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _verified ? AppColors.successLight : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _verified ? Icons.verified_rounded : Icons.psychology_rounded,
                            size: 14,
                            color: _verified ? AppColors.success : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _verified ? 'Verified' : 'AI Generated',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _verified ? AppColors.success : const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // AI Analysis section
                if ((c.aiAnalysis ??'').isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCD34D).withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.psychology_rounded, size: 16, color: Color(0xFFD97706)),
                            SizedBox(width: 6),
                            Text('AI Analysis', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF92400E), letterSpacing: 0.3)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(c.aiAnalysis??'', style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.5)),
                        if ((c.aiPriorityReason ??'').isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.gavel_rounded, size: 14, color: Color(0xFFB45309)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    c.aiPriorityReason ??'',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF92400E), height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Description
                const Text('Reporter Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    c.description.isNotEmpty ? c.description : 'No description provided.',
                    style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),

                // Details grid
                _buildDetailRow(Icons.category_rounded, 'Category', '${c.categoryMain ?? 'Not analyzed'} — ${c.categorySub ?? '-'}'),
                _buildDetailRow(Icons.location_city_rounded, 'Zone / Council',  c.zone ?? 'Unknown'),
                _buildDetailRow(Icons.calendar_today_rounded, 'Submitted', c.submittedDate),
                _buildDetailRow(Icons.person_rounded, 'Assigned Officer', c.assignedOfficer),
                const SizedBox(height: 12),

                // Coordinates + Address
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.gps_fixed_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            '${c.lat.toStringAsFixed(4)}, ${c.lng.toStringAsFixed(4)}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Reverse-geocoded address
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.location_on_rounded, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _loadingAddress
                                ? const Text('Loading address...', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic))
                                : Text(_address ?? 'Address not available', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Clickable Google Maps link
                      InkWell(
                        onTap: () => _openInGoogleMaps(c.lat, c.lng),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.accent),
                              SizedBox(width: 6),
                              Text('View on Google Maps', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Footer actions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.cardBorder))),
          child: Column(
            children: [
              // Verification section — 3 states: Rejected / Approved / Pending
              SizedBox(
                width: double.infinity,
                child: _rejected
                    // ── REJECTED STATE ──
                    ? Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.cancel_rounded, size: 18, color: AppColors.danger),
                                    SizedBox(width: 8),
                                    Text(
                                      'AI Report Rejected',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.danger),
                                    ),
                                  ],
                                ),
                                if (_rejectionReason.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.format_quote_rounded, size: 14, color: AppColors.textMuted),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            _rejectionReason,
                                            style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B), fontStyle: FontStyle.italic, height: 1.4),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _verifying ? null : () async {
                                setState(() => _verifying = true);
                                try {
                                  await _service.updateComplaint(c.id, {
                                    'isVerifiedByAuthority': false,
                                    'aiVerificationStatus': 'Pending',
                                    'rejectionReason': '',
                                  });
                                  if (mounted) {
                                    setState(() { _verified = false; _rejected = false; _rejectionReason = ''; });
                                    widget.onUpdated?.call();
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Reset failed: ${e.toString()}'), backgroundColor: Colors.red),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _verifying = false);
                                }
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 14, color: AppColors.textMuted),
                              label: Text(
                                _verifying ? 'Resetting...' : 'Reset to Pending',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                        ],
                      )
                    : _verified
                        // ── APPROVED STATE ──
                        ? Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.verified_rounded, size: 18, color: AppColors.success),
                                    SizedBox(width: 8),
                                    Text(
                                      'AI Report Verified & Approved',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: _verifying ? null : () async {
                                    setState(() => _verifying = true);
                                    try {
                                      await _service.updateComplaint(c.id, {
                                        'isVerifiedByAuthority': false,
                                        'aiVerificationStatus': 'Pending',
                                        'status': 'Pending',
                                      });
                                      if (mounted) {
                                        setState(() => _verified = false);
                                        widget.onUpdated?.call();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Verification reverted — status reset to Pending'), backgroundColor: Colors.orange),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Unverify failed: ${e.toString()}'), backgroundColor: Colors.red),
                                        );
                                      }
                                    } finally {
                                      if (mounted) setState(() => _verifying = false);
                                    }
                                  },
                                  icon: const Icon(Icons.undo_rounded, size: 14, color: AppColors.textMuted),
                                  label: Text(
                                    _verifying ? 'Processing...' : 'Undo Verification',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ),
                            ],
                          )
                        // ── PENDING STATE: Approve + Reject row ──
                        : Row(
                            children: [
                              // Approve button
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _verifying ? null : () async {
                                    setState(() => _verifying = true);
                                    try {
                                      await _service.updateComplaint(c.id, {
                                        'isVerifiedByAuthority': true,
                                        'aiVerificationStatus': 'Approved',
                                      });
                                      if (mounted) {
                                        setState(() => _verified = true);
                                        widget.onUpdated?.call();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('✅ AI Report Approved!'),
                                            backgroundColor: Color(0xFF10B981),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Approval failed: ${e.toString()}'), backgroundColor: Colors.red),
                                        );
                                      }
                                    } finally {
                                      if (mounted) setState(() => _verifying = false);
                                    }
                                  },
                                  icon: _verifying
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.verified_rounded, size: 16),
                                  label: Text(_verifying ? 'Processing...' : 'Approve AI'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Reject button
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _verifying ? null : () => _showRejectDialog(c),
                                  icon: const Icon(Icons.cancel_rounded, size: 16),
                                  label: const Text('Reject AI'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(color: AppColors.danger),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                            ],
                          ),
              ),
              const SizedBox(height: 10),
              // Edit + Update Status row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Edit handled by parent
                      },
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.cardBorder),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _updatingStatus ? null : () => _showStatusUpdate(c),
                      icon: const Icon(Icons.update_rounded, size: 16),
                      label: const Text('Update Status'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showRejectDialog(Complaint c) {
    final reasonCtrl = TextEditingController();
    String reasonText = '';
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (_, setInner) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: Row(
                children: [
                  Icon(Icons.cancel_rounded, size: 20, color: AppColors.danger),
                  const SizedBox(width: 8),
                  const Text('Reject AI Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Please provide a reason for rejecting the AI analysis. This is mandatory.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 3,
                    onChanged: (val) => setInner(() => reasonText = val),
                    decoration: InputDecoration(
                      labelText: 'Reason for Rejection (Required)',
                      labelStyle: const TextStyle(fontSize: 13),
                      hintText: 'e.g. AI misclassified the category...',
                      hintStyle: TextStyle(fontSize: 12, color: AppColors.textMuted.withValues(alpha: 0.5)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: reasonText.trim().isEmpty
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          setState(() => _verifying = true);
                          try {
                            await _service.updateComplaint(c.id, {
                              'isVerifiedByAuthority': true,
                              'aiVerificationStatus': 'Rejected',
                              'rejectionReason': reasonText.trim(),
                            });
                            if (mounted) {
                              setState(() {
                                _rejected = true;
                                _rejectionReason = reasonText.trim();
                              });
                              widget.onUpdated?.call();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('❌ AI Report Rejected'),
                                  backgroundColor: Color(0xFFDC2626),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Rejection failed: ${e.toString()}'), backgroundColor: Colors.red),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _verifying = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.danger.withValues(alpha: 0.3),
                  ),
                  child: const Text('Confirm Rejection'),
                ),
              ],
            );
          },
        );
      },
    );
  }
 

  void _showStatusUpdate(Complaint c) {
    const statuses = ['Pending', 'In Progress', 'Resolved'];
    showDialog(
      context: context,
      builder: (ctx) {
        String newStatus = c.status;
        bool dialogVerified = _verified;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Update Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          content: StatefulBuilder(
            builder: (_, setInner) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Gatekeeper warning when unverified
                  if (!dialogVerified) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_rounded, size: 16, color: Color(0xFFD97706)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Must verify AI report before updating status to In Progress or Resolved.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Inline verify button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await _service.verifyComplaint(c.id);
                          setState(() => _verified = true);
                          setInner(() => dialogVerified = true);
                          widget.onUpdated?.call();
                        },
                        icon: const Icon(Icons.verified_rounded, size: 16),
                        label: const Text('Verify & Approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    const SizedBox(height: 4),
                  ],
                  // Status options
                  
                  ...statuses.map((s) {
                    final isSelected = s == newStatus;
                    // Gate: block In Progress / Resolved when not verified
                    final isLocked = !dialogVerified && (s == 'In Progress' || s == 'Resolved');
                    return Tooltip(
                      message: isLocked ? 'Verify AI report first' : '',
                      child: InkWell(
                        onTap: isLocked ? null : () => setInner(() => newStatus = s),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isLocked
                                        ? AppColors.textMuted.withValues(alpha: 0.3)
                                        : (isSelected ? AppColors.primary : AppColors.textMuted),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected && !isLocked
                                    ? Center(
                                        child: Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                s,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isLocked ? AppColors.textMuted.withValues(alpha: 0.5) : AppColors.textPrimary,
                                ),
                              ),
                              if (isLocked) ...[
                                const Spacer(),
                                Icon(Icons.lock_rounded, size: 14, color: AppColors.textMuted.withValues(alpha: 0.4)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                setState(() => _updatingStatus = true);
                await _service.updateComplaint(c.id, {'status': newStatus});
                setState(() => _updatingStatus = false);
                widget.onUpdated?.call();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 10),
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Color _statusColor(String status) {
    switch (status) { case 'Pending': return AppColors.warning; case 'In Progress': return AppColors.info; case 'Resolved': return AppColors.success; default: return AppColors.textMuted; }
  }

  Color _priorityColor(String? priority) {
  switch (priority) {
    case 'Urgent':
      return AppColors.danger;
    case 'High':
      return const Color(0xFFF97316);
    case 'Medium':
      return AppColors.warning;
    case 'Low':
      return AppColors.success;
    default:
      return AppColors.textMuted;
  }
}
}
