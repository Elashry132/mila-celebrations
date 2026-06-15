import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';
import 'package:mila_celebrations/services/api_service.dart';

class PaymentMethodScreen extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const PaymentMethodScreen({super.key, required this.bookingData});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  int _selectedMethod = 0; // 0=card, 1=bank, 2=deposit, 3=apple
  bool _isLoading = false;

  Map<String, dynamic> get data => widget.bookingData;

  double get totalAmount => (data['total_amount'] ?? 0).toDouble();
  String get serviceName => data['service_name'] ?? 'Service';
  String get date => data['date'] ?? '';
  String get time => data['time'] ?? '';

  Future<void> _onCompletePayment() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.post('bookings', {
        'vendor_id': data['vendor_id'],
        'service_id': data['service_id'],
        'service_name': serviceName,
        'booking_date': data['date_iso'],
        'start_time': time,
        'date_display': date,
        'duration': data['duration'],
        'service_fee': data['price'],
        'platform_fee': data['platform_fee'],
        'total_amount': totalAmount,
        'payment_method': _selectedMethod == 0
            ? 'card'
            : _selectedMethod == 1
                ? 'bank_transfer'
                : _selectedMethod == 2
                    ? 'deposit'
                    : 'apple_pay',
        'payment_status': 'paid',
        'notes': data['notes'] ?? '',
      });

      if (!mounted) return;

      if (response['status'] == true || response['data'] != null) {
        final bookingResponse = response['data'] ?? response;
        Navigator.of(context).pushNamed(
          AppRoutes.paymentSuccess,
          arguments: {
            'booking_id': bookingResponse['id']?.toString() ?? '',
            'booking_number': bookingResponse['booking_number'] ?? bookingResponse['id']?.toString() ?? '',
            'service_name': serviceName,
            'date': date,
            'time': time,
            'total_amount': totalAmount,
            'total_display': '\$${totalAmount.toStringAsFixed(2)}',
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to create booking. Please try again.'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 96, 24, 120),
            child: Column(
              children: [
                _buildAmountSection(),
                const SizedBox(height: 40),
                _buildPaymentMethods(),
                const SizedBox(height: 40),
                _buildCardInputSection(),
                const SizedBox(height: 40),
                _buildBookingDetails(),
              ],
            ),
          ),
          _buildHeader(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildAmountSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            'TOTAL AMOUNT DUE',
            style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${totalAmount.toStringAsFixed(2)}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 48, fontWeight: FontWeight.w800, color: const Color(0xFF323233),
              letterSpacing: -2.4,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accent, borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('assets/icons/shield_lock.svg', width: 12, height: 15),
                const SizedBox(width: 12),
                Text(
                  'Secure Encrypted Checkout',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF4E5F3E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text('Payment Method', style: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          )),
        ),
        const SizedBox(height: 16),
        // Credit/Debit Card
        _buildMethodCard(
          index: 0,
          iconPath: 'assets/icons/credit_card.svg',
          iconBg: AppColors.primaryLight,
          title: 'Credit / Debit Card',
          subtitle: 'Visa, Mastercard, Amex',
        ),
        const SizedBox(height: 16),
        // Bank Transfer
        _buildMethodCard(
          index: 1,
          iconPath: 'assets/icons/bank_transfer.svg',
          iconBg: const Color(0xFFE9E8E7),
          title: 'Bank Transfer',
          subtitle: 'Direct ACH or Wire',
        ),
        const SizedBox(height: 16),
        // Small methods row
        Row(
          children: [
            Expanded(
              child: _buildSmallMethod(
                index: 2,
                iconPath: 'assets/icons/service_deposit.svg',
                label: 'SERVICE\nDEPOSIT',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSmallMethod(
                index: 3,
                iconPath: 'assets/icons/apple_pay.svg',
                label: 'APPLE PAY',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMethodCard({
    required int index,
    required String iconPath,
    required Color iconBg,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF5F3F3),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), spreadRadius: 2),
          ] : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: iconBg, shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(iconPath, width: 20, height: 16),
                  ),
                ),
                if (isSelected)
                  SvgPicture.asset('assets/icons/radio_selected.svg', width: 20, height: 20),
              ],
            ),
            const SizedBox(height: 16),
            Text(title, style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
            )),
            Text(subtitle, style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallMethod({
    required int index,
    required String iconPath,
    required String label,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3F3),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(iconPath, width: 18, height: 13),
            const SizedBox(width: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
                letterSpacing: 0.7, height: 1.43,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardInputSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
      ),
      child: Column(
        children: [
          _buildInputField('CARDHOLDER NAME', 'ALEXANDRA VINE'),
          const SizedBox(height: 16),
          _buildInputField('CARD NUMBER', '0000 0000 0000 0000', hasCardIcons: true),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInputField('EXPIRY DATE', 'MM / YY')),
              const SizedBox(width: 16),
              Expanded(child: _buildInputField('CVV', '•••')),
            ],
          ),
          const SizedBox(height: 32),
          // Security notice
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset('assets/icons/shield_info.svg', width: 16, height: 21),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Your transaction is secured by AES-256 encryption. Payment information is never stored on our servers and is processed directly by our certified payment partners.',
                    style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.625,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, String placeholder, {bool hasCardIcons = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(label, style: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, letterSpacing: 1.6,
          )),
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                placeholder,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFFB2B2B1),
                  letterSpacing: label == 'CARD NUMBER' ? 1.6 : 0.4,
                ),
              ),
            ),
            if (hasCardIcons)
              Positioned(
                right: 20,
                top: 0, bottom: 0,
                child: Row(
                  children: [
                    Container(width: 32, height: 20, decoration: BoxDecoration(
                      color: const Color(0xFFEFEDED), borderRadius: BorderRadius.circular(2),
                    )),
                    const SizedBox(width: 8),
                    Container(width: 32, height: 20, decoration: BoxDecoration(
                      color: const Color(0xFFEFEDED), borderRadius: BorderRadius.circular(2),
                    )),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBookingDetails() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(48),
        border: Border.all(color: const Color(0xFFB2B2B1).withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking Details', style: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          )),
          const SizedBox(height: 16),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: SizedBox(
                  width: 80, height: 80,
                  child: Image.asset('assets/images/booking_thumb.png', fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(serviceName, style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                    )),
                    Text('$date \u2022 $time', style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                    )),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        SvgPicture.asset('assets/icons/location_tiny.svg', width: 9, height: 12),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(data['vendor_name'] ?? 'Vendor', style: GoogleFonts.inter(
                            fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
                          )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: SizedBox(width: 40, height: 40, child: Center(
                            child: SvgPicture.asset('assets/icons/back_chevron.svg', width: 16, height: 16),
                          )),
                        ),
                        const SizedBox(width: 16),
                        Text('Payment', style: GoogleFonts.plusJakartaSans(
                          fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.5,
                        )),
                      ],
                    ),
                    Row(
                      children: [
                        Text('STEP 3 OF 3', style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF7B7B7B), letterSpacing: 1.2,
                        )),
                        const SizedBox(width: 8),
                        ...List.generate(3, (_) => Container(
                          width: 6, height: 6, margin: const EdgeInsets.only(right: 4),
                          decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle,
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 20, offset: Offset(0, -4))],
            ),
            child: SafeArea(
              top: false,
              child: GestureDetector(
                onTap: _isLoading ? null : _onCompletePayment,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isLoading) ...[
                        const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFF7F6)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('Processing...', style: GoogleFonts.plusJakartaSans(
                          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                        )),
                      ] else ...[
                        Text('Complete Payment', style: GoogleFonts.plusJakartaSans(
                          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                        )),
                        const SizedBox(width: 12),
                        SvgPicture.asset('assets/icons/arrow_right_pay.svg', width: 16, height: 16),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
