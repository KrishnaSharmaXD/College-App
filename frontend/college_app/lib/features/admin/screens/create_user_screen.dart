import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../shared/widgets/modern_text_field.dart';
import '../services/admin_controller.dart';
import '../services/admin_providers.dart';
import '../widgets/create_user_header_card.dart';
import '../widgets/user_form_glass_panel.dart';
import '../widgets/gradient_submit_button.dart';

class CreateUserScreen extends ConsumerStatefulWidget {
  const CreateUserScreen({Key? key}) : super(key: key);

  @override
  ConsumerState createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends ConsumerState {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _enrollmentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _theoryAttendanceController = TextEditingController();
  final _labAttendanceController = TextEditingController();
  final _cpiController = TextEditingController();
  final _yearController = TextEditingController();
  final _semesterController = TextEditingController();

  String _selectedRole = 'student';
  String _selectedFeeStatus = 'Paid';
  String? _selectedCourse;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(adminControllerProvider.notifier).getAllCourses());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _enrollmentController.dispose();
    _phoneController.dispose();
    _theoryAttendanceController.dispose();
    _labAttendanceController.dispose();
    _cpiController.dispose();
    _yearController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _emailController.clear();
    _passwordController.clear();
    _fullNameController.clear();
    _enrollmentController.clear();
    _phoneController.clear();
    _theoryAttendanceController.clear();
    _labAttendanceController.clear();
    _cpiController.clear();
    _yearController.clear();
    _semesterController.clear();
    setState(() {
      _selectedRole = 'student';
      _selectedFeeStatus = 'Paid';
      _selectedCourse = null;
    });
  }

  Future<void> _createUser() async {
    if (!_formKey.currentState!.validate()) return;

    ref.read(adminControllerProvider.notifier).resetState();
    final success = await ref.read(adminControllerProvider.notifier).createUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      role: _selectedRole,
      enrollmentNumber: (_selectedRole == 'student' && _enrollmentController.text.isNotEmpty)
          ? _enrollmentController.text.trim() : null,
      phoneNumber: (_selectedRole == 'student' && _phoneController.text.isNotEmpty)
          ? _phoneController.text.trim() : null,
      course: (_selectedRole == 'student' && _selectedCourse != null) ? _selectedCourse : null,
      year: (_selectedRole == 'student' && _yearController.text.isNotEmpty)
          ? int.tryParse(_yearController.text) : null,
      semester: (_selectedRole == 'student' && _semesterController.text.isNotEmpty)
          ? int.tryParse(_semesterController.text) : null,
      attendanceTheory: (_selectedRole == 'student' && _theoryAttendanceController.text.isNotEmpty)
          ? double.tryParse(_theoryAttendanceController.text) : null,
      attendanceLab: (_selectedRole == 'student' && _labAttendanceController.text.isNotEmpty)
          ? double.tryParse(_labAttendanceController.text) : null,
      feeStatus: _selectedRole == 'student' ? _selectedFeeStatus : null,
      overallCpi: (_selectedRole == 'student' && _cpiController.text.isNotEmpty)
          ? double.tryParse(_cpiController.text) : null,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.tick_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('${_fullNameController.text} created successfully!',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              )),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      _clearControllers();
      _formKey.currentState!.reset();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminControllerProvider);
    final courses = adminState.courses ?? [];
    final isLoading = adminState.status == AdminActionStatus.loading;

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA), // ✅ Clean light grey-blue background
      appBar: AppBar(
        title: Text(
          'Create User',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade900, // ✅ Dark text
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Iconsax.arrow_left, color: Colors.grey.shade900), // ✅ Dark back button
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: UserFormGlassPanel(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const CreateUserHeaderCard(),
                    const SizedBox(height: 16),
                    ModernTextField(
                      controller: _fullNameController,
                      label: 'Full Name',
                      hintText: 'Enter full name',
                      prefixIcon: Iconsax.user,
                    ),
                    const SizedBox(height: 12),
                    ModernTextField(
                      controller: _emailController,
                      label: 'Email Address',
                      hintText: 'Enter email address',
                      prefixIcon: Iconsax.sms,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    ModernTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: 'Enter password',
                      prefixIcon: Iconsax.lock,
                      obscureText: true,
                    ),
                    const SizedBox(height: 14),
                    _buildRoleDropdown(),
                    if (_selectedRole == 'student') ...[
                      const SizedBox(height: 18),
                      _buildStudentDetails(courses),
                    ],
                    const SizedBox(height: 36),
                    GradientSubmitButton(
                      text: isLoading ? 'Creating User...' : 'Create User',
                      isLoading: isLoading,
                      onPressed: isLoading ? null : _createUser,
                      icon: Iconsax.user_add,
                    ),
                    if (adminState.status == AdminActionStatus.error) ...[
                      const SizedBox(height: 15),
                      _buildErrorBanner(adminState.errorMessage ?? 'Something went wrong'),
                    ],
                  ],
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
      items: const ['student', 'teacher'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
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

  Widget _buildStudentDetails(List courses) {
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
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: 'Course',
            prefixIcon: const Icon(Iconsax.book),
            filled: true,
            fillColor: Colors.white.withAlpha(84),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          value: _selectedCourse,
          items: courses.map((dynamic c) => DropdownMenuItem(value: c.name.toString(), child: Text(c.name.toString()))).toList(),
          onChanged: (c) => setState(() => _selectedCourse = c),
          validator: (value) { if (value == null) return 'Please select a course'; return null; },
          isExpanded: true,
        ),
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
