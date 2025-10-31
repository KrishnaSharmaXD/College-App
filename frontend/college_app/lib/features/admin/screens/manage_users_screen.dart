import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../../models/user_model.dart';
import '../services/admin_providers.dart';
import '../services/admin_controller.dart';
import 'edit_user_screen.dart';
import '../widgets/user_search_bar.dart';
import '../widgets/role_filter_chips.dart';
import '../widgets/user_list_card.dart';
import '../widgets/empty_users_state.dart';

class ManageUsersScreen extends ConsumerStatefulWidget {
  const ManageUsersScreen({Key? key}) : super(key: key);
  @override
  ConsumerState createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends ConsumerState<ManageUsersScreen> {
  final _searchController = TextEditingController();
  String _selectedRole = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminControllerProvider.notifier).getAllUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminControllerProvider);
    final users = _filteredUsers(adminState.users ?? []);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Manage Users',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.indigo, fontSize: 20),
        ),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Iconsax.arrow_left, color: AppColors.indigo),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.indigo.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () {
                ref.read(adminControllerProvider.notifier).getAllUsers();
              },
              icon: const Icon(Iconsax.refresh, color: AppColors.indigo, size: 20),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xfff5f7fa), Color(0xffc3cfe2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 4, offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    UserSearchBar(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.toLowerCase();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    RoleFilterChips(
                      selectedRole: _selectedRole,
                      onRoleSelected: (role) {
                        setState(() {
                          _selectedRole = role;
                        });
                        ref.read(adminControllerProvider.notifier).getAllUsers(
                              role: role == 'all' ? null : role,
                            );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildUsersList(adminState, users),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsersList(AdminState adminState, List<User> users) {
    if (adminState.status == AdminActionStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (adminState.status == AdminActionStatus.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.warning_2, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            const Text('Error loading users', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(adminState.errorMessage ?? 'Something went wrong', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(adminControllerProvider.notifier).getAllUsers();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (users.isEmpty) {
      return EmptyUsersState(hasSearchQuery: _searchQuery.isNotEmpty);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return UserListCard(
          user: user,
          onEdit: () => _editUser(user),
          onDelete: () => _deleteUser(user),
        );
      },
    );
  }

  List<User> _filteredUsers(List<User> users) {
    if (_searchQuery.isEmpty) return users;
    return users.where((user) {
      final name = user.fullName.toLowerCase();
      final email = user.email.toLowerCase();
      final enrollment = user.enrollmentNumber?.toLowerCase() ?? '';
      return name.contains(_searchQuery) || email.contains(_searchQuery) || enrollment.contains(_searchQuery);
    }).toList();
  }

  void _editUser(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditUserScreen(user: user)),
    );
  }

  void _deleteUser(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Iconsax.warning_2, color: AppColors.error, size: 24),
            SizedBox(width: 12),
            Text('Delete User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text('Are you sure you want to delete ${user.fullName}? This action cannot be undone.', style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref.read(adminControllerProvider.notifier).deleteUser(user.id);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${user.fullName} deleted successfully'), backgroundColor: AppColors.success),
                );
              } else if (mounted) {
                final adminState = ref.read(adminControllerProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed: ${adminState.errorMessage}'), backgroundColor: AppColors.error),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
