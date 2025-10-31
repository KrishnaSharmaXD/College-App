import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_repository.dart';
import 'admin_controller.dart';

// Provides repository instance
final adminRepositoryProvider = Provider((ref) => AdminRepository());

// Provides controller instance (with types for best practice)
final adminControllerProvider = StateNotifierProvider<AdminController, AdminState>(
  (ref) => AdminController(ref.watch(adminRepositoryProvider)),
);
