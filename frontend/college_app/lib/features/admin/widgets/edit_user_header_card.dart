import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class EditUserHeaderCard extends StatelessWidget {
  final String userName;
  const EditUserHeaderCard({super.key, required this.userName});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withAlpha(220),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          children: [
            const Icon(Iconsax.edit, color: Colors.blueAccent, size: 38),
            const SizedBox(height: 8),
            Text('Edit $userName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87)),
            const SizedBox(height: 3),
            const Text('Update user information', style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
