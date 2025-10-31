import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../widgets/gradient_glass_header.dart';
import '../widgets/animated_action_card.dart';
import '../widgets/stat_block.dart';
import '../widgets/error_banner.dart';
import '../../auth/auth_providers.dart';
import 'create_user_screen.dart';
import 'manage_courses_screen.dart';
import 'manage_users_screen.dart';
import '../services/admin_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminControllerProvider);
    final String errorMessage = adminState.errorMessage ?? '';
    final hasError = errorMessage.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Oak College Admin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade900,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.grey.shade900),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'Logout',
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully.'),
                  backgroundColor: Colors.red,
                ),
              );
            },
          ),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header Card
            GradientGlassHeader(
              title: 'Admin Dashboard',
              subtitle: 'Manage your college system efficiently',
              icon: Icons.dashboard_rounded,
            ),
            
            SizedBox(height: 24),
            
            // Error Banner
            if (hasError) ErrorBanner(message: errorMessage),
            
            // Stats Section
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.analytics_rounded, color: Color(0xFF6366F1), size: 24),
                      SizedBox(width: 10),
                      Text(
                        'System Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: StatBlock(
                          label: 'Total Students',
                          value: '0',
                          icon: Icons.person_rounded,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 60,
                        color: Colors.grey.shade200,
                      ),
                      Expanded(
                        child: StatBlock(
                          label: 'Total Teachers',
                          value: '0',
                          icon: Icons.school_rounded,
                          color: Color(0xFF8B5CF6),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 60,
                        color: Colors.grey.shade200,
                      ),
                      Expanded(
                        child: StatBlock(
                          label: 'Active Courses',
                          value: '0',
                          icon: Icons.book_rounded,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 28),
            
            // Quick Actions Header
            Row(
              children: [
                Icon(Icons.flash_on_rounded, color: Color(0xFFF59E0B), size: 24),
                SizedBox(width: 8),
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16),
            
            // Action Cards - Only 3 cards in a Column
            Column(
              children: [
                AnimatedActionCard(
                  title: 'Create User',
                  subtitle: 'Add students & teachers',
                  icon: Icons.person_add_alt_1_rounded,
                  color: Color(0xFF10B981),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateUserScreen()),
                  ),
                ),
                SizedBox(height: 14),
                AnimatedActionCard(
                  title: 'Manage Users',
                  subtitle: 'View, edit & delete',
                  icon: Icons.people_alt_rounded,
                  color: Color(0xFF3B82F6),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
                  ),
                ),
                SizedBox(height: 14),
                AnimatedActionCard(
                  title: 'Manage Courses',
                  subtitle: 'List & add courses',
                  icon: Icons.book_rounded,
                  color: Color(0xFF8B5CF6),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ManageCoursesScreen()),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
