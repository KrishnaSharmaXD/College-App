import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

class RoleFilterChips extends StatelessWidget {
  final String selectedRole;
  final ValueChanged<String> onRoleSelected;
  const RoleFilterChips({super.key, required this.selectedRole, required this.onRoleSelected});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Filter by Role:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMain)),
        const SizedBox(width: 12),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['all', 'student', 'teacher', 'admin'].map((role) => _buildFilterChip(role)).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String role) {
    final isSelected = selectedRole == role;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          role == 'all' ? 'All' : role.toUpperCase(),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textMain),
        ),
        selected: isSelected,
        onSelected: (selected) => onRoleSelected(role),
        backgroundColor: Colors.grey[100],
        selectedColor: AppColors.indigo,
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
