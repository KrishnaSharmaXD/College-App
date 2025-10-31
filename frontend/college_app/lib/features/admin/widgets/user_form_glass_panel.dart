import 'dart:ui';
import 'package:flutter/material.dart';

class UserFormGlassPanel extends StatelessWidget {
  final Widget child;
  const UserFormGlassPanel({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.13),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 36, offset: Offset(0, 10)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
