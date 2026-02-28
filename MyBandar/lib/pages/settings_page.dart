import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _auth = AuthService();

  bool _notifyUrgent = true;
  bool _notifyAiFlag = true;
  bool _notifyNewComplaints = false;
  bool _notifyResolutions = true;
  bool _darkMode = false;
  bool _soundAlerts = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Manage your dashboard preferences', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          // Profile Section
          _buildSection(
            'Profile',
            Icons.person_rounded,
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.accent,
                    child: Text(
                      _auth.currentUserName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_auth.currentUserName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        const SizedBox(height: 4),
                        Text(_auth.currentUserEmail, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                          child: const Text('Administrator', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Notifications Section
          _buildSection(
            'Notifications',
            Icons.notifications_rounded,
            Column(
              children: [
                _buildSwitch('Urgent Case Alerts', 'Get notified when new urgent cases are filed', _notifyUrgent, (v) => setState(() => _notifyUrgent = v)),
                _buildSwitch('AI-Flagged Case Alerts', 'Alerts for AI-detected high-priority incidents', _notifyAiFlag, (v) => setState(() => _notifyAiFlag = v)),
                _buildSwitch('New Complaint Notifications', 'Notify on every new complaint submission', _notifyNewComplaints, (v) => setState(() => _notifyNewComplaints = v)),
                _buildSwitch('Resolution Notifications', 'Notify when cases are resolved', _notifyResolutions, (v) => setState(() => _notifyResolutions = v)),
                _buildSwitch('Sound Alerts', 'Play sound for critical notifications', _soundAlerts, (v) => setState(() => _soundAlerts = v)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Appearance
          _buildSection(
            'Appearance',
            Icons.palette_rounded,
            Column(
              children: [
                _buildSwitch('Dark Mode', 'Switch to dark color scheme', _darkMode, (v) => setState(() => _darkMode = v)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // User Management
          _buildSection(
            'User Management',
            Icons.group_rounded,
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildUserRow('Officer Admin', 'admin@mbjb.gov.my', 'Administrator', true),
                  _buildUserRow('Ahmad Razali', 'ahmad.r@mbjb.gov.my', 'Field Officer', true),
                  _buildUserRow('Siti Aminah', 'siti.a@mbjb.gov.my', 'Field Officer', true),
                  _buildUserRow('Mohd Faizal', 'faizal@mbjb.gov.my', 'Field Officer', false),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.person_add_rounded, size: 18),
                      label: const Text('Add New Officer'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Data & System
          _buildSection(
            'Data & System',
            Icons.storage_rounded,
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildActionRow('Seed Firestore Data', 'Populate Firestore with sample data', Icons.cloud_upload_rounded, AppColors.info, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Seeding Firestore...'),
                        backgroundColor: AppColors.info,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  }),
                  _buildActionRow('Clear Cache', 'Remove locally cached data', Icons.delete_sweep_rounded, AppColors.warning, () {}),
                  _buildActionRow('Export All Data', 'Download complete dataset as CSV', Icons.download_rounded, AppColors.success, () {}),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget content) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          content,
        ],
      ),
    );
  }

  Widget _buildSwitch(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  Widget _buildUserRow(String name, String email, String role, bool active) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(name.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                Text(email, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(20)),
            child: Text(role, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(color: active ? AppColors.success : AppColors.textMuted, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
