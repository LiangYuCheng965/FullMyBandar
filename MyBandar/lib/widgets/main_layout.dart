import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/complaint.dart';
import '../widgets/sidebar.dart';
import '../widgets/incident_drawer.dart';
import '../widgets/complaint_form.dart';
import '../pages/dashboard_page.dart';
import '../pages/complaints_page.dart';
import '../pages/black_area_page.dart';
import '../pages/settings_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  List<Complaint> _allComplaints = [];
  Complaint? _selectedComplaint;
  bool _drawerOpen = false;
  String? _complaintsInitialFilter;
  String? _complaintsPriorityFilter;

  void _openDrawer(Complaint c) {
    setState(() {
      _selectedComplaint = c;
      _drawerOpen = true;
    });
  }

  void _closeDrawer() {
    setState(() => _drawerOpen = false);
  }

 void _refresh() {
  setState(() {
    // Just rebuild UI
  });
}
  /// Navigate to Complaints tab with an optional status or priority filter
  void _navigateToComplaints(String filter) {
    setState(() {
      _selectedIndex = 1;
      // If filter starts with 'priority:', treat as priority filter
      if (filter.startsWith('priority:')) {
        _complaintsInitialFilter = null;
        _complaintsPriorityFilter = filter.replaceFirst('priority:', '');
      } else {
        _complaintsInitialFilter = filter;
        _complaintsPriorityFilter = null;
      }
      _closeDrawer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Sidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: (i) => setState(() {
              _selectedIndex = i;
              _complaintsInitialFilter = null;
              _complaintsPriorityFilter = null;
              _closeDrawer();
            }),
          ),
          // Main content
          Expanded(
            child: Stack(
              children: [
                _buildPage(),
                // Scrim
                if (_drawerOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closeDrawer,
                      child: Container(color: Colors.black.withValues(alpha: 0.3)),
                    ),
                  ),
                // Drawer
                IncidentDrawer(
                  complaint: _selectedComplaint,
                  isOpen: _drawerOpen,
                  onClose: _closeDrawer,
                  onUpdated: _refresh,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: (_selectedIndex == 1 && !_drawerOpen)
          ? FloatingActionButton.extended(
              onPressed: () => ComplaintForm.showAdd(context, onSaved: _refresh),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('New Complaint'),
            )
          : null,
    );
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
  return DashboardPage(
    onComplaintTap: _openDrawer,
    onNavigateToComplaints: _navigateToComplaints,
    onComplaintsLoaded: (complaints) {
      _allComplaints = complaints;
    },
  );
      case 1:
        final filter = _complaintsInitialFilter;
        final priorityFilter = _complaintsPriorityFilter;
        _complaintsInitialFilter = null; // consume once
        _complaintsPriorityFilter = null;
        return ComplaintsPage(
          onComplaintTap: _openDrawer,
          onEditComplaint: (c) => ComplaintForm.showEdit(context, complaint: c, onSaved: _refresh),
          initialStatusFilter: filter,
          initialPriorityFilter: priorityFilter,
        );
      case 2:
        return  BlackAreaPage();
      case 3:
        return const SettingsPage();
      default:
        return DashboardPage(
          onComplaintTap: _openDrawer,
          onNavigateToComplaints: _navigateToComplaints,
        );
    }
  }
}
