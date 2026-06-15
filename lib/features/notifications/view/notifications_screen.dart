import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _notifications = [
    {
      'title': 'Booking Confirmed',
      'desc': 'Your booking with Petals & Prose for Oct 24 has been confirmed by the vendor.',
      'time': '5 minutes ago',
      'icon': Icons.check_circle_outline_rounded,
      'iconBg': Color(0xFFE3F8CC),
      'iconColor': Color(0xFF4E5F3E),
      'unread': true,
    },
    {
      'title': 'New Message',
      'desc': 'Bloom & Bashful Studios sent you a message: "The floral arrangements look p..."',
      'time': '2 hours ago',
      'icon': Icons.chat_bubble_outline_rounded,
      'iconBg': Color(0xFFFDCBCB),
      'iconColor': Color(0xFF7B5556),
      'unread': true,
    },
    {
      'title': 'Payment Processed',
      'desc': 'Your payment of \$1,295.00 for Premium Floral Arrangement has been processed.',
      'time': '1 day ago',
      'icon': Icons.payments_outlined,
      'iconBg': Color(0xFFFDCBCB),
      'iconColor': Color(0xFF654242),
      'unread': false,
    },
    {
      'title': 'Exclusive Offer',
      'desc': 'Get 20% off floral bookings this spring! Use code SPRING20 at checkout.',
      'time': '2 days ago',
      'icon': Icons.local_offer_outlined,
      'iconBg': Color(0xFFF5F0EE),
      'iconColor': Color(0xFF7B5556),
      'unread': false,
    },
    {
      'title': 'Review Reminder',
      'desc': 'How was your experience with Sweet Celebrations Cakes? Leave a review!',
      'time': '3 days ago',
      'icon': Icons.star_outline_rounded,
      'iconBg': Color(0xFFFFF3CD),
      'iconColor': Color(0xFFB8860B),
      'unread': false,
    },
    {
      'title': 'Vendor Update',
      'desc': 'Lumière Events added 3 new services to their portfolio.',
      'time': '1 week ago',
      'icon': Icons.storefront_outlined,
      'iconBg': Color(0xFFF5F0EE),
      'iconColor': Color(0xFF5F5F5F),
      'unread': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              itemCount: _notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildCard(_notifications[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: AppColors.surface.withValues(alpha: 0.7),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                    ),
                    const SizedBox(width: 16),
                    Text('Notifications', style: GoogleFonts.plusJakartaSans(
                      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.45,
                    )),
                  ]),
                  Text('Mark all read', style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary,
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> n) {
    final isUnread = n['unread'] as bool;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : const Color(0xFFF5F3F3),
        borderRadius: BorderRadius.circular(48),
        boxShadow: isUnread ? const [BoxShadow(color: Color(0x08000000), blurRadius: 20, offset: Offset(0, 4))] : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: n['iconBg'] as Color, shape: BoxShape.circle),
            child: Icon(n['icon'] as IconData, size: 20, color: n['iconColor'] as Color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(n['title'] as String, style: GoogleFonts.plusJakartaSans(
                      fontSize: 14, fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                      color: const Color(0xFF323233),
                    ))),
                    if (isUnread)
                      Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 6)],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n['desc'] as String, style: GoogleFonts.inter(
                  fontSize: 13, color: AppColors.textSecondary, height: 1.4,
                ), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text(n['time'] as String, style: GoogleFonts.inter(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: isUnread ? AppColors.primary : AppColors.textTertiary,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
