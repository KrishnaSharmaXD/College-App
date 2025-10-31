import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../models/user_model.dart';

class ProfileInfoSection extends StatelessWidget {
  final User user;
  const ProfileInfoSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.7)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Personal Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain)),
                  const SizedBox(height: 16),
                  _buildInfoRow(Iconsax.user, 'Full Name', user.fullName, AppColors.aqua),
                  _buildDivider(),
                  _buildInfoRow(Iconsax.sms, 'Email', user.email, AppColors.blue),
                  if (user.enrollmentNumber != null) ...[
                    _buildDivider(),
                    _buildInfoRow(Iconsax.card, 'Enrollment', user.enrollmentNumber!, AppColors.purple),
                  ],
                  if (user.phoneNumber != null) ...[
                    _buildDivider(),
                    _buildInfoRow(Iconsax.call, 'Phone', user.phoneNumber!, AppColors.collegeRed),
                  ],
                  if (user.course != null) ...[
                    _buildDivider(),
                    _buildInfoRow(Iconsax.book_1, 'Course', user.course!, AppColors.indigo),
                  ],
                  if (user.year != null && user.semester != null) ...[
                    _buildDivider(),
                    _buildInfoRow(Iconsax.calendar, 'Academic', 'Year ${user.year} - Sem ${user.semester}', AppColors.warning),
                  ],
                  if (user.feeStatus != null) ...[
                    _buildDivider(),
                    _buildInfoRow(Iconsax.wallet, 'Fee Status', user.feeStatus!, user.feeStatus == 'Paid' ? AppColors.success : AppColors.error),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // ✅ Added to align at top
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded( // ✅ This prevents overflow
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label, 
                  style: const TextStyle(
                    fontSize: 12, 
                    color: AppColors.textSecondary, 
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value, 
                  style: const TextStyle(
                    fontSize: 15, 
                    color: AppColors.textMain, 
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 3, // ✅ Allow up to 3 lines
                  overflow: TextOverflow.ellipsis, // ✅ Add ellipsis if too long
                  softWrap: true, // ✅ Allow text to wrap
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: AppColors.border.withOpacity(0.3), height: 1);
  }
}
