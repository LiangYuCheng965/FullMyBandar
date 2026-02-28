import 'package:flutter/material.dart';
import '../theme.dart';

import '../constants/councils.dart';
class AdvancedFilters extends StatelessWidget {
  final String selectedCategory;
  final String selectedZone;
  final String selectedTimeframe;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onZoneChanged;
  final ValueChanged<String?> onTimeframeChanged;

  const AdvancedFilters({
    super.key,
    required this.selectedCategory,
    required this.selectedZone,
    required this.selectedTimeframe,
    required this.onCategoryChanged,
    required this.onZoneChanged,
    required this.onTimeframeChanged,
  });

  static const List<String> categories = [
    'All',
    'Road',
    'Drainage',
    'Streetlight',
    'Garbage',
    'Infrastructure',
    'Overgrown Grass',
  ];

  static const List<String> timeframes = [
    'All Time',
    'Last 24h',
    '7 Days',
    'This Month',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildDropdown(
          icon: Icons.category_rounded,
          label: 'Category',
          value: selectedCategory,
          items: categories,
          onChanged: onCategoryChanged,
        ),
        const SizedBox(width: 10),
        _buildDropdown(
          icon: Icons.location_city_rounded,
          label: 'Zone',
          value: selectedZone,
          items: ['All', ...Councils.list],
          onChanged: onZoneChanged,
        ),
        const SizedBox(width: 10),
        _buildDropdown(
          icon: Icons.schedule_rounded,
          label: 'Timeframe',
          value: selectedTimeframe,
          items: timeframes,
          onChanged: onTimeframeChanged,
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required IconData icon,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: value != items.first
              ? AppColors.accent.withValues(alpha: 0.3)
              : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          e == items.first ? '$label: All' : e,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: value == e
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: onChanged,
              borderRadius: BorderRadius.circular(10),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: AppColors.textMuted),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}
