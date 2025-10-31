import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../models/user_model.dart';

class ProfileStatsRow extends StatelessWidget {
  final User user;
  const ProfileStatsRow({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('CPI', user.overallCpi?.toStringAsFixed(2) ?? 'N/A', Iconsax.award, AppColors.purple)),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard('Theory', '${user.attendanceTheory?.toStringAsFixed(1) ?? '0'}%', Iconsax.book, AppColors.blue)),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard('Lab', '${user.attendanceLab?.toStringAsFixed(1) ?? '0'}%', Iconsax.monitor, AppColors.aqua)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
