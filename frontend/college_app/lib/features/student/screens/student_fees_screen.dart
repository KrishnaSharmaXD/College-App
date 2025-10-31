import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/colors.dart';
import '../providers/student_providers.dart';

class StudentFeesScreen extends ConsumerWidget {
  const StudentFeesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feeDetails = ref.watch(studentFeeDetailsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
        ),
        title: Text(
          'Fees',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 20.sp,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fee receipt download coming soon!')),
              );
            },
            icon: Icon(
              Iconsax.document_download,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      body: feeDetails == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 16.h),
                  Text(
                    'Loading fee details...',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fee Overview Card
                  _buildFeeOverviewCard(feeDetails),
                  SizedBox(height: 20.h),

                  // Payment Progress
                  _buildPaymentProgress(feeDetails),
                  SizedBox(height: 20.h),

                  // Last Payment Info
                  if (feeDetails['lastPayment'] != null)
                    _buildLastPaymentCard(feeDetails['lastPayment']),
                  SizedBox(height: 20.h),

                  // Payment Actions
                  _buildPaymentActions(context, feeDetails),
                ],
              ),
            ),
    );
  }

  Widget _buildFeeOverviewCard(Map<dynamic, dynamic> feeDetails) {
    final totalFee = feeDetails['totalFee']?.toDouble() ?? 0.0;
    final paidAmount = feeDetails['paidAmount']?.toDouble() ?? 0.0;
    final pendingAmount = feeDetails['pendingAmount']?.toDouble() ?? 0.0;
    final status = feeDetails['status']?.toString() ?? 'Unknown';

    Color statusColor;
    IconData statusIcon;
    switch (status.toLowerCase()) {
      case 'paid':
        statusColor = AppColors.success;
        statusIcon = Iconsax.tick_circle;
        break;
      case 'partial':
        statusColor = Colors.orange;
        statusIcon = Iconsax.clock;
        break;
      default:
        statusColor = AppColors.error;
        statusIcon = Iconsax.warning_2;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            statusColor,
            statusColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  statusIcon,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fee Status',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFeeItem('Total Fee', '₹${totalFee.toStringAsFixed(0)}'),
              _buildFeeItem('Paid', '₹${paidAmount.toStringAsFixed(0)}'),
              _buildFeeItem('Pending', '₹${pendingAmount.toStringAsFixed(0)}'),
            ],
          ),
          if (feeDetails['dueDate'] != null) ...[
            SizedBox(height: 16.h),
            Row(
              children: [
                Icon(
                  Iconsax.calendar_1,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Due Date: ${feeDetails['dueDate']}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeeItem(String label, String amount) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          amount,
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentProgress(Map<dynamic, dynamic> feeDetails) {
    final totalFee = feeDetails['totalFee']?.toDouble() ?? 0.0;
    final paidAmount = feeDetails['paidAmount']?.toDouble() ?? 0.0;
    final progress = totalFee > 0 ? paidAmount / totalFee : 0.0;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Progress',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textMain,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(progress * 100).toInt()}% Completed',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              Text(
                '₹${paidAmount.toStringAsFixed(0)} / ₹${totalFee.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 8.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastPaymentCard(Map<dynamic, dynamic> lastPayment) {
    final amount = lastPayment['amount']?.toDouble() ?? 0.0;
    final date = lastPayment['date']?.toString() ?? 'Unknown';
    final method = lastPayment['method']?.toString() ?? 'Unknown';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Iconsax.tick_circle,
                  color: AppColors.success,
                  size: 16.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'Last Payment',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMain,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Paid on $date',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  method,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentActions(BuildContext context, Map<dynamic, dynamic> feeDetails) {
    final pendingAmount = feeDetails['pendingAmount']?.toDouble() ?? 0.0;
    final hasPending = pendingAmount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textMain,
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            if (hasPending)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Payment gateway coming soon!')),
                    );
                  },
                  icon: Icon(
                    Iconsax.wallet_3,
                    size: 18.sp,
                    color: Colors.white,
                  ),
                  label: Text(
                    'Pay Now',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            if (hasPending) SizedBox(width: 12.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Payment history coming soon!')),
                  );
                },
                icon: Icon(
                  Iconsax.receipt_1,
                  size: 18.sp,
                  color: AppColors.info,
                ),
                label: Text(
                  'View History',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.info,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.info),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
