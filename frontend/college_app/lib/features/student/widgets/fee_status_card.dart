import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';
import '../screens/student_fees_screen.dart';

class FeeStatusCard extends ConsumerWidget {
  const FeeStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feeDetails = ref.watch(studentFeeDetailsProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentFeesScreen())),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [const Color(0xFFFFD700).withOpacity(0.15), const Color(0xFFFF8C00).withOpacity(0.15)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
              boxShadow: [
                BoxShadow(color: const Color(0xFFFFD700).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8)),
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
                      colors: [Colors.white.withOpacity(0.7), Colors.white.withOpacity(0.5)],
                    ),
                  ),
                  child: feeDetails == null
                      ? _buildLoadingState()
                      : _buildFeeContent(feeDetails),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Row(
      children: const [
        SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.warning)),
        SizedBox(width: 16),
        Text('Loading fee status...', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildFeeContent(Map<String, dynamic> feeDetails) {
    final status = feeDetails['status'] ?? 'Unknown';
    final amount = feeDetails['amount_due'] ?? 0;
    final isPaid = status.toLowerCase() == 'paid';

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isPaid ? AppColors.success.withOpacity(0.15) : AppColors.warning.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(isPaid ? Iconsax.tick_circle : Iconsax.warning_2, color: isPaid ? AppColors.success : AppColors.warning, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fee Status', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(status, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isPaid ? AppColors.success : AppColors.warning)),
              if (!isPaid) Text('₹${amount.toStringAsFixed(2)} due', style: const TextStyle(fontSize: 12, color: AppColors.error)),
            ],
          ),
        ),
        const Icon(Iconsax.arrow_right_3, color: AppColors.textSecondary, size: 20),
      ],
    );
  }
}
