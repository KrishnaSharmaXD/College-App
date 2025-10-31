import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/colors.dart';

// Modular widgets
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/particle_background.dart';
import '../shared/widgets/glowing_text_field.dart';
import '../shared/widgets/animated_gradient_button.dart';

// Auth providers and controller: import controller for the enum and state!
import '../features/auth/auth_providers.dart';
import '../features/auth/auth_controller.dart';

final themeModeProvider = StateProvider((ref) => ThemeMode.system);

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState {
  final _formKey = GlobalKey<FormState>();  // ✅ Fixed: Added <FormState>
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Correct usage: status and errorMessage
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.loading;
    final errorText = authState.errorMessage;

    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.premiumGold, AppColors.purple, AppColors.blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          const IgnorePointer(child: ParticleBackground()),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_rounded, color: AppColors.indigo, size: 48),
                      const SizedBox(height: 10),
                      Text(
                        'Silver Oak College',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.indigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Student Management System',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.grey.shade700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      GlowingTextField(
                        label: "Email",
                        hintText: "Enter your email",
                        controller: _emailController,
                        prefixIcon: Icons.email_rounded,
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Email required";
                          if (!v.contains("@")) return "Invalid email";
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      GlowingTextField(
                        label: "Password",
                        hintText: "Enter your password",
                        controller: _passwordController,
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: !_isPasswordVisible,
                        suffixIcon: _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        onSuffixTap: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Password required";
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),
                      AnimatedGradientButton(
                        text: isLoading ? "Signing In..." : "Sign In",
                        loading: isLoading,
                        icon: isLoading ? null : Icons.login_rounded,
                        onTap: isLoading
                            ? null
                            : () {
                                if (_formKey.currentState?.validate() ?? false) {
                                  final email = _emailController.text.trim();
                                  final password = _passwordController.text;
                                  ref.read(authControllerProvider.notifier).login(email, password);
                                }
                              },
                      ),
                      if (errorText != null && errorText.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          errorText,
                          style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
