import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';

import '../../../core/theme/colors.dart';
import '../../../models/user_model.dart';
import '../../../shared/widgets/modern_text_field.dart';
import '../services/admin_providers.dart';
import '../services/admin_controller.dart';
import '../widgets/user_form_glass_panel.dart';
import '../widgets/edit_user_header_card.dart';
import '../widgets/gradient_submit_button.dart';
import '../widgets/delete_confirmation_dialog.dart';

class EditUserScreen extends ConsumerStatefulWidget {
  final User user;
  const EditUserScreen({Key? key, required this.user}) : super(key: key);
  @override
  ConsumerState createState() => _EditUserScreenState();
}

class _EditUserScreenState extends ConsumerState<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _enrollmentController;
  late final TextEditingController _phoneController;
  late final TextEditingController _courseController;
  late final TextEditingController _yearController;
  late final TextEditingController _semesterController;
  late final TextEditingController _theoryAttendanceController;
  late final TextEditingController _labAttendanceController;
  late final TextEditingController _cpiController;
  late String _selectedRole;
  late String _selectedFeeStatus;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user.email);
    _passwordController = TextEditingController();
    _fullNameController = TextEditingController(text: widget.user.fullName);
    _enrollmentController = TextEditingController(text: widget.user.enrollmentNumber ?? '');
    _phoneController = TextEditingController(text: widget.user.phoneNumber ?? '');
    _courseController = TextEditingController(text: widget.user.course ?? '');
    _yearController = TextEditingController(text: widget.user.year?.toString() ?? '');
    _semesterController = TextEditingController(text: widget.user.semester?.toString() ?? '');
    _theoryAttendanceController = TextEditingController(text: widget.user.attendanceTheory?.toString() ?? '');
    _labAttendanceController = TextEditingController(text: widget.user.attendanceLab?.toString() ?? '');
    _cpiController = TextEditingController(text: widget.user.overallCpi?.toString() ?? '');
    _selectedRole = widget.user.role;
    _selectedFeeStatus = widget.user.feeStatus ?? 'Paid';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _enrollmentController.dispose();
    _phoneController.dispose();
    _courseController.dispose();
    _yearController.dispose();
    _semesterController.dispose();
    _theoryAttendanceController.dispose();
    _labAttendanceController.dispose();
    _cpiController.dispose();
    super.dispose();
  }

  Future<void> _updateUser() async {
    if (!_formKey.currentState!.validate()) return;
    ref.read(adminControllerProvider.notifier).resetState();
    final success = await ref.read(adminControllerProvider.notifier).updateUser(
      userId: widget.user.id,
      email: _emailController.text.trim(),
      fullName: _fullNameController.text.trim(),
      role: _selectedRole,
      enrollmentNumber: _selectedRole == 'student' && _enrollmentController.text.isNotEmpty ? _enrollmentController.text.trim() : null,
      phoneNumber: _selectedRole == 'student' && _phoneController.text.isNotEmpty ? _phoneController.text.trim() : null,
      course: _selectedRole == 'student' && _courseController.text.isNotEmpty ? _courseController.text.trim() : null,
      year: _selectedRole == 'student' && _yearController.text.isNotEmpty ? int.tryParse(_yearController.text) : null,
      semester: _selectedRole == 'student' && _semesterController.text.isNotEmpty ? int.tryParse(_semesterController.text) : null,
      attendanceTheory: _selectedRole == 'student' && _theoryAttendanceController.text.isNotEmpty ? double.tryParse(_theoryAttendanceController.text) : null,
      attendanceLab: _selectedRole == 'student' && _labAttendanceController.text.isNotEmpty ? double.tryParse(_labAttendanceController.text) : null,
      feeStatus: _selectedRole == 'student' ? _selectedFeeStatus : null,
      overallCpi: _selectedRole == 'student' && _cpiController.text.isNotEmpty ? double.tryParse(_cpiController.text) : null,
      password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.tick_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('${_fullNameController.text} updated successfully!', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      Navigator.pop(context);
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => DeleteConfirmationDialog(
        userName: widget.user.fullName,
        onConfirm: () async {
          Navigator.pop(context);
          final success = await ref.read(adminControllerProvider.notifier).deleteUser(widget.user.id);
          if (success && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${widget.user.fullName} deleted successfully'), backgroundColor: AppColors.success),
            );
            Navigator.pop(context);
          } else if (mounted) {
            final adminState = ref.read(adminControllerProvider);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed: ${adminState.errorMessage}'), backgroundColor: AppColors.error),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminControllerProvider);
    final isLoading = adminState.status == AdminActionStatus.loading;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Edit User', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.collegeRed, fontSize: 20)),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Iconsax.arrow_left, color: AppColors.collegeRed),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.error.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _showDeleteConfirmation,
              icon: const Icon(Iconsax.trash, color: AppColors.error, size: 20),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 32),
            child: UserFormGlassPanel(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      EditUserHeaderCard(userName: widget.user.fullName),
                      const SizedBox(height: 16),
                      ModernTextField(controller: _fullNameController, label: 'Full Name', hintText: 'Enter full name', prefixIcon: Iconsax.user),
                      const SizedBox(height: 12),
                      ModernTextField(controller: _emailController, label: 'Email Address', hintText: 'Enter email address', prefixIcon: Iconsax.sms, keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 12),
                      ModernTextField(controller: _passwordController, label: 'New Password (Optional)', hintText: 'Leave empty to keep current', prefixIcon: Iconsax.lock, obscureText: true),
                      const SizedBox(height: 14),
                      _buildRoleDropdown(),
                      if (_selectedRole == 'student') ...[
                        const SizedBox(height: 18),
                        _buildStudentDetails(),
                      ],
                      const SizedBox(height: 36),
                      GradientSubmitButton(
                        text: isLoading ? 'Updating User...' : 'Update User',
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _updateUser,
                        icon: Iconsax.tick_circle,
                      ),
                      if (adminState.status == AdminActionStatus.error) ...[
                        const SizedBox(height: 15),
                        _buildErrorBanner(adminState.errorMessage ?? 'Something went wrong'),
                      ]
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedRole,
      items: const ['student', 'teacher', 'admin'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) => setState(() => _selectedRole = v!),
      decoration: InputDecoration(
        labelText: 'Role',
        prefixIcon: const Icon(Iconsax.user_tag),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.77),
      ),
      isExpanded: true,
    );
  }

  Widget _buildStudentDetails() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: ModernTextField(controller: _enrollmentController, label: 'Enrollment Number', hintText: 'e.g., CSE2021001', prefixIcon: Iconsax.card)),
            const SizedBox(width: 12),
            Expanded(child: ModernTextField(controller: _phoneController, label: 'Phone Number', hintText: 'Enter phone number', prefixIcon: Iconsax.call, keyboardType: TextInputType.phone)),
          ],
        ),
        const SizedBox(height: 12),
        ModernTextField(controller: _courseController, label: 'Course', hintText: 'e.g., Computer Science Engineering', prefixIcon: Iconsax.book),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: ModernTextField(controller: _yearController, label: 'Year', hintText: 'e.g., 2', prefixIcon: Iconsax.calendar_1, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: ModernTextField(controller: _semesterController, label: 'Semester', hintText: 'e.g., 3', prefixIcon: Iconsax.book, keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: ModernTextField(controller: _theoryAttendanceController, label: 'Theory Attendance (%)', hintText: 'e.g., 87.5', prefixIcon: Iconsax.chart, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: ModernTextField(controller: _labAttendanceController, label: 'Lab Attendance (%)', hintText: 'e.g., 82.3', prefixIcon: Iconsax.chart_square, keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: ModernTextField(controller: _cpiController, label: 'Overall CPI', hintText: 'e.g., 8.2', prefixIcon: Iconsax.award, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Fee Status',
                  prefixIcon: const Icon(Iconsax.money),
                  filled: true,
                  fillColor: Colors.white.withAlpha(84),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                value: _selectedFeeStatus,
                items: const ['Paid', 'Pending', 'Overdue'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (s) => setState(() => _selectedFeeStatus = s as String),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.warning_2, color: AppColors.error, size: 16),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(color: AppColors.error, fontSize: 14))),
        ],
      ),
    );
  }
}
