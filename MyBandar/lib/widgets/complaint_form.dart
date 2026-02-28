import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import '../theme.dart';
import '../models/complaint.dart';
import '../services/firestore_service.dart';
import '../constants/complaint_constants.dart';

/// Reusable complaint form for Add / Edit
class ComplaintForm extends StatefulWidget {
  final Complaint? complaint; // null = Add mode, non-null = Edit mode
  final VoidCallback onSaved;

  const ComplaintForm({super.key, this.complaint, required this.onSaved});

  static void showAdd(BuildContext context, {required VoidCallback onSaved}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => ComplaintForm(onSaved: onSaved),
    );
  }

  static void showEdit(BuildContext context, {required Complaint complaint, required VoidCallback onSaved}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (_) => ComplaintForm(complaint: complaint, onSaved: onSaved),
    );
  }

  @override
  State<ComplaintForm> createState() => _ComplaintFormState();
}

class _ComplaintFormState extends State<ComplaintForm> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirestoreService();
  bool _saving = false;
  bool _fetchingLocation = false;
  String? _imageName;

  late String _categoryMain;
  late String _categorySub;
  late String _zone;
  late String _priority;
  late String _status;
  late TextEditingController _descCtrl;
  late TextEditingController _officerCtrl;
  late TextEditingController _addressCtrl;

  // Hidden lat/lng state
  double _lat = 3.1390;
  double _lng = 101.6869;
  GoogleMapController? _mapController;

  bool get isEdit => widget.complaint != null;

  static const String _geocodeApiKey = 'AIzaSyBXvPWz80HJWrAd74AH2GRnddfLoXUFHeQ';

  @override
  void initState() {
    super.initState();
    final c = widget.complaint;
    _categoryMain = c?.categoryMain ?? ComplaintConstants.categories.first;
    _categorySub = c?.categorySub ?? (ComplaintConstants.subCategories[_categoryMain]?.first ?? '');
    _zone = c?.zone ?? ComplaintConstants.councils.first;
    _priority = c?.priority ?? 'Medium';
    _status = c?.status ?? 'Pending';
    _descCtrl = TextEditingController(text: c?.description ?? '');
    _officerCtrl = TextEditingController(text: c?.assignedOfficer ?? '');
    _addressCtrl = TextEditingController();

    if (c != null) {
      _lat = c.lat;
      _lng = c.lng;
      // Reverse geocode to get address for existing complaint
      _reverseGeocode(c.lat, c.lng);
    } else {
      // Auto-fetch location for new complaints
      _fetchBrowserLocation();
    }
  }

  void _fetchBrowserLocation() {
    setState(() => _fetchingLocation = true);
    try {
      web.window.navigator.geolocation.getCurrentPosition(
        ((web.GeolocationPosition pos) {
          if (mounted) {
            final lat = pos.coords.latitude;
            final lng = pos.coords.longitude;
            setState(() {
              _lat = lat;
              _lng = lng;
              _fetchingLocation = false;
            });
            _reverseGeocode(lat, lng);
            _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
          }
        }).toJS,
        ((web.GeolocationPositionError err) {
          if (mounted) setState(() => _fetchingLocation = false);
        }).toJS,
      );
    } catch (_) {
      if (mounted) setState(() => _fetchingLocation = false);
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final url = 'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$_geocodeApiKey';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && (data['results'] as List).isNotEmpty) {
          if (mounted) {
            setState(() => _addressCtrl.text = data['results'][0]['formatted_address']);
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _geocodeAddress(String address) async {
    if (address.isEmpty) return;
    setState(() => _fetchingLocation = true);
    try {
      final url = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$_geocodeApiKey';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && (data['results'] as List).isNotEmpty) {
          final loc = data['results'][0]['geometry']['location'];
          if (mounted) {
            setState(() {
              _lat = loc['lat'].toDouble();
              _lng = loc['lng'].toDouble();
              _fetchingLocation = false;
            });
            _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(_lat, _lng)));
          }
          return;
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _fetchingLocation = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() => _imageName = image.name);
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _officerCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final id = isEdit ? widget.complaint!.id : 'CMP-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}';

    // Simulate AI analysis for new complaints
    final aiAnalysis = isEdit
        ? widget.complaint!.aiAnalysis
        : _generateAiAnalysis(_categoryMain, _categorySub, _descCtrl.text);
    final aiReason = isEdit
        ? widget.complaint!.aiPriorityReason
        : _generateAiPriorityReason(_categoryMain, _categorySub, _priority);

    final complaint = Complaint(
      id: id,
      categoryMain: _categoryMain,
      categorySub: _categorySub,
      zone: _zone,
      submittedDate: isEdit ? widget.complaint!.submittedDate : dateStr,
      createdAt: isEdit 
        ? widget.complaint!.createdAt 
        : DateTime.now(),
      priority: _priority,
      status: isEdit ? _status : 'Pending', // New complaints always start as Pending
      assignedOfficer: _officerCtrl.text,
      lat: _lat,
      lng: _lng,
      description: _descCtrl.text,
      aiAnalysis: aiAnalysis,
      aiPriorityReason: aiReason,
      isVerifiedByAuthority: isEdit ? widget.complaint!.isVerifiedByAuthority : false,
    );

    if (isEdit) {
      await _service.updateComplaint(id, complaint.toMap());
    } else {
      await _service.addComplaint(complaint);
    }

    setState(() => _saving = false);
    widget.onSaved();
    if (mounted) Navigator.pop(context);
  }

  String _generateAiAnalysis(String cat, String sub, String desc) {
    if (cat == 'Overgrown Grass') {
      switch (sub) {
        case 'Blocking Sightline':
          return 'AI Detected: Dense vegetation blocking traffic sightlines. Stagnant water pooling risk — dengue hazard.';
        case 'Encroaching Walkway':
          return 'AI Detected: Grass extending onto walkway/drain. Concealed drain creates trip hazard.';
        default:
          return 'AI Detected: Overgrown grass on vacant lot. Minor pest habitat. No structural encroachment.';
      }
    }
    return 'AI Analysis: Incident reported — $cat ($sub). Awaiting image-based hazard assessment. $desc';
  }

  String _generateAiPriorityReason(String cat, String sub, String priority) {
    if (cat == 'Overgrown Grass') {
      switch (sub) {
        case 'Blocking Sightline':
          return 'AI Priority URGENT: Traffic sightline blocked + dengue water pooling detected.';
        case 'Encroaching Walkway':
          return 'AI Priority MEDIUM: Walkway partially blocked. Concealed drain hazard.';
        default:
          return 'AI Priority LOW: Vacant lot, aesthetic issue primarily.';
      }
    }
    return 'Classified $priority based on AI assessment of $cat — $sub.';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: isEdit ? null : AppColors.primaryGradient,
                      color: isEdit ? AppColors.warning.withValues(alpha: 0.1) : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_rounded : Icons.add_rounded,
                      color: isEdit ? AppColors.warning : Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Edit Complaint' : 'Add New Complaint',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        Text(
                          isEdit ? widget.complaint!.id : 'Submit a new civic report',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category row
                      Row(
                        children: [
                          Expanded(child: _buildDropdownField('Category', _categoryMain,ComplaintConstants.categories, (v) {
                            setState(() {
                              _categoryMain = v!;
                              _categorySub = ComplaintConstants.subCategories[v]?.first ?? '';
                              if (v == 'Overgrown Grass') {
                                if (_categorySub == 'Blocking Sightline') {
                                  _priority = 'Urgent';
                                } else if (_categorySub == 'Encroaching Walkway') {
                                  _priority = 'Medium';
                                } else {
                                  _priority = 'Low';
                                }
                              }
                            });
                          })),
                          const SizedBox(width: 14),
                          Expanded(child: _buildDropdownField('Sub-Category', _categorySub,
                              ComplaintConstants.subCategories[_categoryMain] ?? [], (v) {
                            setState(() {
                              _categorySub = v!;
                              if (_categoryMain == 'Overgrown Grass') {
                                if (v == 'Blocking Sightline') {
                                  _priority = 'Urgent';
                                } else if (v == 'Encroaching Walkway') {
                                  _priority = 'Medium';
                                } else {
                                  _priority = 'Low';
                                }
                              }
                            });
                          })),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Zone + Priority (no Status dropdown for new complaints)
                      Row(
                        children: [
                          Expanded(child: _buildDropdownField('Zone / Council', _zone, ComplaintConstants.councils, (v) => setState(() => _zone = v!))),
                          const SizedBox(width: 14),
                          Expanded(child: _buildDropdownField('Priority', _priority, ComplaintConstants.priorities, (v) => setState(() => _priority = v!))),
                          if (isEdit) ...[
                            const SizedBox(width: 14),
                            Expanded(child: _buildDropdownField('Status', _status, ComplaintConstants.statuses, (v) => setState(() => _status = v!))),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      _buildLabel('Description'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 3,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        decoration: _inputDecoration('Describe the issue...'),
                      ),
                      const SizedBox(height: 16),

                      // Assigned Officer
                      _buildLabel('Assigned Officer'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _officerCtrl,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        decoration: _inputDecoration('Officer name'),
                      ),
                      const SizedBox(height: 16),

                      // Image Upload
                      _buildLabel('Photo Evidence'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pickImage,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.cardBorder, style: BorderStyle.solid),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                _imageName != null ? Icons.check_circle_rounded : Icons.cloud_upload_rounded,
                                size: 28,
                                color: _imageName != null ? AppColors.success : AppColors.textMuted,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _imageName ?? 'Tap to upload a photo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _imageName != null ? AppColors.textPrimary : AppColors.textMuted,
                                  fontWeight: _imageName != null ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Address input with auto-locate
                      Row(
                        children: [
                          _buildLabel('Address'),
                          const SizedBox(width: 8),
                          if (_fetchingLocation)
                            const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _addressCtrl,
                              decoration: _inputDecoration('Enter address or use auto-locate'),
                              onFieldSubmitted: (v) => _geocodeAddress(v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Auto-locate button
                          InkWell(
                            onTap: _fetchBrowserLocation,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                              ),
                              child: const Icon(Icons.my_location_rounded, size: 18, color: AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Search address button
                          InkWell(
                            onTap: () => _geocodeAddress(_addressCtrl.text),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                              ),
                              child: const Icon(Icons.search_rounded, size: 18, color: AppColors.accent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Coordinates display (read-only)
                      Text(
                        'Lat: ${_lat.toStringAsFixed(4)}, Lng: ${_lng.toStringAsFixed(4)}',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 10),

                      // Mini Google Map preview
                      Container(
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(target: LatLng(_lat, _lng), zoom: 15),
                          onMapCreated: (controller) => _mapController = controller,
                          markers: {
                            Marker(
                              markerId: const MarkerId('location'),
                              position: LatLng(_lat, _lng),
                            ),
                          },
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          mapToolbarEnabled: false,
                          liteModeEnabled: false,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // AI note for Overgrown Grass
                      if (_categoryMain == 'Overgrown Grass')
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFCD34D)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.psychology_rounded, color: Color(0xFFD97706), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'AI Auto-Priority: $_categorySub → $_priority\n${_generateAiPriorityReason(_categoryMain, _categorySub, _priority)}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.cardBorder),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 18),
                    label: Text(_saving ? 'Saving...' : (isEdit ? 'Save Changes' : 'Submit Complaint')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  Widget _buildDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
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
              value: items.contains(value) ? value : items.first,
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

  Widget _buildLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.3));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
