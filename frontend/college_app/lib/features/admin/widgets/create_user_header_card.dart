import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class CreateUserHeaderCard extends StatelessWidget {
  const CreateUserHeaderCard({super.key});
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
          children: const [
            Icon(Iconsax.user_add, color: Colors.redAccent, size: 38),
            SizedBox(height: 8),
            Text('Add New User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87)),
            SizedBox(height: 3),
            Text('Fill in the details to create a new account', style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
