import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/colors.dart';

class EmptyUsersState extends StatelessWidget {
  final bool hasSearchQuery;
  const EmptyUsersState({super.key, this.hasSearchQuery = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.user_search, color: AppColors.textSecondary, size: 48),
          const SizedBox(height: 16),
          const Text('No users found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain)),
          const SizedBox(height: 8),
          Text(
            hasSearchQuery ? 'Try adjusting your search criteria' : 'No users match the selected filters',
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
