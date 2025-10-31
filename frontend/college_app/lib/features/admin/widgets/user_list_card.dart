import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../models/user_model.dart';

class UserListCard extends StatelessWidget {
  final User user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const UserListCard({super.key, required this.user, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withAlpha(51)),
              boxShadow: [
                BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getRoleColor(user.role).withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_getRoleIcon(user.role), color: _getRoleColor(user.role), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(user.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                                ),
                                _buildRoleBadge(user.role),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(user.email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            if (user.enrollmentNumber != null) ...[
                              const SizedBox(height: 4),
                              Text('Enrollment: ${user.enrollmentNumber}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (user.role == 'student' && user.course != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          if (user.course != null) ...[
                            const Icon(Iconsax.book, color: AppColors.textSecondary, size: 14),
                            const SizedBox(width: 6),
                            Expanded(child: Text(user.course!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                          ],
                          if (user.overallCpi != null) ...[
                            const SizedBox(width: 12),
                            const Icon(Iconsax.award, color: AppColors.indigo, size: 14),
                            const SizedBox(width: 4),
                            Text('CPI: ${user.overallCpi}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.indigo)),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Iconsax.edit, size: 16, color: AppColors.info),
                          label: const Text('Edit', style: TextStyle(fontSize: 13, color: AppColors.info)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.info),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(Iconsax.trash, size: 16, color: AppColors.error),
                          label: const Text('Delete', style: TextStyle(fontSize: 13, color: AppColors.error)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.error),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: _getRoleColor(role), borderRadius: BorderRadius.circular(12)),
      child: Text(role.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.error;
      case 'teacher':
        return AppColors.info;
      case 'student':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Iconsax.crown;
      case 'teacher':
        return Iconsax.teacher;
      case 'student':
        return Iconsax.user;
      default:
        return Iconsax.user;
    }
  }
}
