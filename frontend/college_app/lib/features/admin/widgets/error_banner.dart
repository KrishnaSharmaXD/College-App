import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: AppColors.error, size: 20),
          SizedBox(width: 9),
          Expanded(child: Text(message, style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
  }
}
