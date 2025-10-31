// lib/features/student/screens/unit_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/colors.dart';
import '../widgets/course/unit_header_card.dart';
import '../widgets/course/topic_card.dart';
import '../widgets/course/topic_detail_dialog.dart';

class UnitDetailScreen extends StatelessWidget {
  final Map<String, dynamic> unit;
  final int unitNumber;
  
  const UnitDetailScreen({
    Key? key,
    required this.unit,
    required this.unitNumber,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final topics = List<Map<String, dynamic>>.from(unit['topics'] ?? []);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Unit $unitNumber',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18.sp),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.primary),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UnitHeaderCard(unit: unit, unitNumber: unitNumber),
            SizedBox(height: 32.h),
            Text('📚 Topics Covered', style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w900, color: AppColors.textMain)),
            SizedBox(height: 4.h),
            Text('Click on any topic to see details', style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary)),
            SizedBox(height: 20.h),
            ...topics.asMap().entries.map((entry) {
              return TopicCard(
                topic: entry.value,
                topicNumber: entry.key + 1,
                onTap: () => showTopicDetailDialog(context, entry.value, entry.key + 1),
              );
            }).toList(),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}
