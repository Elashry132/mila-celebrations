import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> bookingResult;

  const PaymentSuccessScreen({super.key, required this.bookingResult});

  String get serviceName => bookingResult['service_name'] ?? 'Service';
  String get date => bookingResult['date'] ?? '';
  String get time => bookingResult['time'] ?? '';
  String get totalDisplay => bookingResult['total_display'] ?? '\$0.00';
  String get bookingNumber => bookingResult['booking_number'] ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background blurs
          Positioned(
            top: -96, right: -96,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2), shape: BoxShape.circle,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: const SizedBox(),
              ),
            ),
          ),
          Positioned(
            bottom: -96, left: -96,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.2), shape: BoxShape.circle,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: const SizedBox(),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  // Success animation
                  Container(
                    width: 128, height: 128,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, size: 64, color: Color(0xFF4E5F3E)),
                  ),
                  const SizedBox(height: 40),
                  Text('Booking Confirmed!', style: GoogleFonts.plusJakartaSans(
                    fontSize: 30, fontWeight: FontWeight.w800, color: const Color(0xFF323233), letterSpacing: -0.75,
                  )),
                  const SizedBox(height: 12),
                  Text(
                    'Your celebration is being prepared.\nWe\'ll notify you once the vendor confirms.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 40),
                  // Booking summary card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
                    ),
                    child: Column(
                      children: [
                        if (bookingNumber.isNotEmpty) ...[
                          _infoRow('Booking #', bookingNumber),
                          const SizedBox(height: 16),
                        ],
                        _infoRow('Service', serviceName),
                        const SizedBox(height: 16),
                        _infoRow('Date', date),
                        const SizedBox(height: 16),
                        _infoRow('Time', time),
                        const SizedBox(height: 16),
                        Container(height: 1, color: AppColors.divider.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Paid', style: GoogleFonts.inter(
                              fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
                            )),
                            Text(totalDisplay, style: GoogleFonts.plusJakartaSans(
                              fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.6,
                            )),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Buttons
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.myBookings, (r) => r.settings.name == AppRoutes.home),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)]),
                        borderRadius: BorderRadius.circular(9999),
                        boxShadow: [
                          BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 25, offset: const Offset(0, 20), spreadRadius: -5),
                        ],
                      ),
                      child: Center(
                        child: Text('View My Bookings', style: GoogleFonts.inter(
                          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                        )),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3F3),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Center(
                        child: Text('Back to Home', style: GoogleFonts.inter(
                          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                        )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
        Flexible(
          child: Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF323233)),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
