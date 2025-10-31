import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import 'event_type_badge.dart';
import 'featured_badge.dart';
import 'event_info_row.dart';
import 'rsvp_button.dart';

class EventCard extends StatelessWidget {
  final Map<String, dynamic> event;
  final VoidCallback onRSVP;

  const EventCard({
    super.key,
    required this.event,
    required this.onRSVP,
  });

  @override
  Widget build(BuildContext context) {
    final title = event['title'] ?? event['event_title'] ?? 'Untitled Event';
    final description = event['description'] ?? '';
    final eventType = event['event_type'] ?? 'General';
    final date = event['event_date'] ?? '';
    final time = event['event_time'] ?? '';
    final location = event['location'] ?? 'TBA';
    final isFeatured = event['is_featured'] == true || event['is_featured'] == 1;
    final hasRSVPed = event['has_rsvp'] == true || event['has_rsvp'] == 1;
    final rsvpStatus = event['user_rsvp_status']; // Get RSVP status from backend

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isFeatured
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.border,
          width: isFeatured ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isFeatured
                ? AppColors.primary.withValues(alpha: 0.15)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: isFeatured ? 20.r : 10.r,
            offset: Offset(0, isFeatured ? 8.h : 4.h),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _getGradientColors(eventType),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        EventTypeBadge(eventType: eventType),
                        const Spacer(),
                        if (isFeatured) const FeaturedBadge(),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Details
              Container(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    if (date.isNotEmpty) EventInfoRow(icon: Iconsax.calendar, text: date),
                    if (time.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      EventInfoRow(icon: Iconsax.clock, text: time),
                    ],
                    if (location.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      EventInfoRow(icon: Iconsax.location, text: location),
                    ],
                    SizedBox(height: 16.h),
                    RSVPButton(
                      hasRSVPed: hasRSVPed,
                      rsvpStatus: rsvpStatus, 
                      onPressed: onRSVP,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getGradientColors(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'academic':
        return [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
      case 'sports':
        return [const Color(0xFFEF4444), const Color(0xFFF97316)];
      case 'cultural':
        return [const Color(0xFFEC4899), const Color(0xFFF43F5E)];
      case 'workshop':
        return [const Color(0xFF10B981), const Color(0xFF14B8A6)];
      case 'tech':
        return [const Color(0xFF3B82F6), const Color(0xFF06B6D4)];
      default:
        return [const Color(0xFF6366F1), const Color(0xFF3B82F6)];
    }
  }
}
