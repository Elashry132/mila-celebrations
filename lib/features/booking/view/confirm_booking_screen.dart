import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';

class ConfirmBookingScreen extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const ConfirmBookingScreen({super.key, required this.bookingData});

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  final TextEditingController _notesController = TextEditingController();

  Map<String, dynamic> get data => widget.bookingData;

  String get serviceName => data['service_name'] ?? 'Service';
  String get vendorName => data['vendor_name'] ?? 'Vendor';
  String get date => data['date'] ?? '';
  String get time => data['time'] ?? '';
  double get price => (data['price'] ?? 0).toDouble();
  String get priceDisplay => data['price_display'] ?? '\$${price.toStringAsFixed(0)}';
  String get duration => data['duration'] ?? '';

  double get platformFee => (price * 0.036).roundToDouble(); // ~3.6% platform fee
  double get totalAmount => price + platformFee;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onConfirmAndPay() {
    Navigator.of(context).pushNamed(
      AppRoutes.paymentMethod,
      arguments: {
        ...data,
        'notes': _notesController.text,
        'platform_fee': platformFee,
        'total_amount': totalAmount,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 96, 24, 28),
            child: Column(
              children: [
                _buildProgressIndicator(),
                const SizedBox(height: 40),
                _buildHeroSection(),
                const SizedBox(height: 40),
                _buildScheduleSummary(),
                const SizedBox(height: 40),
                _buildNotesField(),
                const SizedBox(height: 40),
                _buildPriceBreakdown(),
                const SizedBox(height: 48),
                _buildConfirmButton(context),
                const SizedBox(height: 16),
                _buildTermsText(),
              ],
            ),
          ),
          _buildHeader(context),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48, height: 6,
              decoration: BoxDecoration(
                color: AppColors.primary, borderRadius: BorderRadius.circular(9999),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48, height: 6,
              decoration: BoxDecoration(
                color: AppColors.primary, borderRadius: BorderRadius.circular(9999),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48, height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFE3E2E2), borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'STEP 2 OF 3',
          style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        // Hero image
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: SizedBox(
            height: 192, width: double.infinity,
            child: Image.asset('assets/images/confirm_hero.png', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Service details card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                serviceName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233), height: 1.33,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  SvgPicture.asset('assets/icons/vendor_badge.svg', width: 13, height: 12),
                  const SizedBox(width: 8),
                  Text(
                    vendorName,
                    style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (duration.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DURATION', style: GoogleFonts.inter(
                        fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5,
                      )),
                      Text(duration, style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
                      )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SCHEDULE SUMMARY', style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
          )),
          const SizedBox(height: 24),
          // Date
          Row(
            children: [
              SvgPicture.asset('assets/icons/calendar_date.svg', width: 42, height: 44),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Scheduled Date', style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                    )),
                    Text(date, style: GoogleFonts.inter(
                      fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                    )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Time
          Row(
            children: [
              SvgPicture.asset('assets/icons/clock_time.svg', width: 44, height: 44),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Arrival Time', style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                  )),
                  Text(time, style: GoogleFonts.inter(
                    fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                  )),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text('NOTES FOR THE VENDOR', style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
          )),
        ),
        const SizedBox(height: 12),
        Stack(
          children: [
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 120),
              decoration: BoxDecoration(
                color: const Color(0xFFE9E8E7), borderRadius: BorderRadius.circular(32),
              ),
              child: TextField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'E.g., Please enter through the garden gate...',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  contentPadding: const EdgeInsets.fromLTRB(20, 19, 20, 30),
                  border: InputBorder.none,
                ),
                style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF323233)),
              ),
            ),
            Positioned(
              bottom: 16, right: 16,
              child: Text('Optional', style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.textSecondary.withValues(alpha: 0.4),
              )),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceBreakdown() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(48),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INVESTMENT DETAILS', style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
          )),
          const SizedBox(height: 24),
          _priceRow('Service Fee', '\$${price.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          _priceRow('Platform Service Fee', '\$${platformFee.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          // Divider
          Container(
            width: double.infinity, height: 1,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: const Color(0xFFB2B2B1).withValues(alpha: 0.3),
                  width: 1,
                  style: BorderStyle.solid,
                ),
              ),
            ),
          ),
          const SizedBox(height: 17),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Amount Due', style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                  )),
                  Text(
                    '\$${totalAmount.toStringAsFixed(2)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -1.5,
                    ),
                  ),
                ],
              ),
              Text('Incl. all taxes', style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
        )),
        Text(amount, style: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
        )),
      ],
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return GestureDetector(
      onTap: _onConfirmAndPay,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)]),
          borderRadius: BorderRadius.circular(9999),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Confirm & Pay', style: GoogleFonts.inter(
              fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
            )),
            const SizedBox(width: 12),
            SvgPicture.asset('assets/icons/lock_icon.svg', width: 13, height: 13),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary.withValues(alpha: 0.7), height: 1.625,
          ),
          children: [
            const TextSpan(text: 'By clicking "Confirm & Pay", you agree to the '),
            TextSpan(
              text: 'Mila Celebrations Terms of Service',
              style: GoogleFonts.inter(
                fontSize: 12, fontWeight: FontWeight.w400, decoration: TextDecoration.underline,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
            const TextSpan(text: ' and the vendor\'s individual cancellation policy.'),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Positioned(
      top: 0, left: 0, right: 0,
      child: ClipRect(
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
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: SvgPicture.asset('assets/icons/back_chevron.svg', width: 16, height: 16),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('Confirm Booking', style: GoogleFonts.plusJakartaSans(
                      fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.5,
                    )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
