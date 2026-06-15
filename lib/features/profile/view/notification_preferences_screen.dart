import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  bool _bookingUpdates = true;
  bool _messages = true;
  bool _promotions = false;
  bool _vendorUpdates = true;
  bool _paymentAlerts = true;
  bool _emailNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                _buildSection('Push Notifications', [
                  _buildToggle('Booking Updates', 'Get notified about booking status changes', _bookingUpdates, (v) => setState(() => _bookingUpdates = v)),
                  _buildToggle('Messages', 'New messages from vendors', _messages, (v) => setState(() => _messages = v)),
                  _buildToggle('Promotions & Offers', 'Exclusive deals and seasonal offers', _promotions, (v) => setState(() => _promotions = v)),
                  _buildToggle('Vendor Updates', 'New services from saved vendors', _vendorUpdates, (v) => setState(() => _vendorUpdates = v)),
                  _buildToggle('Payment Alerts', 'Payment confirmations and receipts', _paymentAlerts, (v) => setState(() => _paymentAlerts = v)),
                ]),
                const SizedBox(height: 32),
                _buildSection('Email Notifications', [
                  _buildToggle('Weekly Newsletter', 'Curated event inspiration and tips', _emailNotifications, (v) => setState(() => _emailNotifications = v)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Text('Notifications', style: GoogleFonts.plusJakartaSans(
                    fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.45,
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.plusJakartaSans(
          fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
        )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildToggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233),
                )),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primaryLight,
          ),
        ],
      ),
    );
  }
}
