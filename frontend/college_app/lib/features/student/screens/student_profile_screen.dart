import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../screens/auth_wrapper.dart';
import '../providers/student_providers.dart';
import '../../auth/auth_providers.dart';
import '../controllers/student_controller.dart';
import '../widgets/profile_parallax_header.dart';
import '../widgets/profile_info_section.dart';
import '../widgets/profile_stats_row.dart';
import '../widgets/settings_section.dart'; // ✅ Removed theme_switcher_card import

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.aqua)),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: currentUser.role == 'student'
            ? IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Iconsax.arrow_left, color: Colors.white),
              )
            : null,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit profile coming soon!')),
              );
            },
            icon: const Icon(Iconsax.edit, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProfileParallaxHeader(user: currentUser),
            const SizedBox(height: 20),
            if (currentUser.role == 'student') ...[
              ProfileStatsRow(user: currentUser),
              const SizedBox(height: 20),
            ],
            ProfileInfoSection(user: currentUser),
            const SizedBox(height: 20),
            // ✅ REMOVED: const ThemeSwitcherCard(),
            // ✅ REMOVED: const SizedBox(height: 20),
            SettingsSection(onLogout: () => _showLogoutDialog(context, ref)),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Iconsax.logout, color: AppColors.error, size: 24),
            SizedBox(width: 12),
            Text('Logout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text('Are you sure you want to logout?', style: TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Row(
                      children: [
                        SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white))),
                        SizedBox(width: 12),
                        Text('Logging out...'),
                      ],
                    ),
                    backgroundColor: AppColors.aqua,
                    duration: Duration(seconds: 1),
                  ),
                );
              }

              await Future.delayed(const Duration(milliseconds: 500));
              try {
                ref.read(studentControllerProvider.notifier).resetState();
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (route) => false);
                }
              } catch (e) {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const AuthWrapper()),
                    (route) => false,
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
