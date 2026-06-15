import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';
import 'package:mila_celebrations/services/api_service.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phone;
  final String countryCode;

  const OtpVerificationScreen({
    super.key,
    required this.phone,
    required this.countryCode,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  // No external TextEditingController — PinCodeTextField manages its own
  // controller and disposes it on unmount; passing one externally causes
  // a double-dispose error in pin_code_fields v8.
  String _otpText = '';
  bool _isLoading = false;
  int _resendSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendSeconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verifyOTP() async {
    if (_otpText.length != 6) return;
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.post('whatsapp/verify-otp', {
        'phone': widget.phone,
        'country_code': widget.countryCode,
        'otp': _otpText,
      });
      if (mounted) {
        if (response['status'] == false) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Verification failed')),
          );
        } else if (response['data'] != null && response['data']['token'] != null) {
          await ApiService.saveToken(response['data']['token']);
          if (!mounted) return;
          if (response['is_user_exist'] == true) {
            Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
          } else {
            Navigator.of(context).pushNamed(
              AppRoutes.register,
              arguments: {'phone': widget.phone, 'countryCode': widget.countryCode},
            );
          }
        } else if (response['is_user_exist'] == true) {
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
        } else {
          Navigator.of(context).pushNamed(
            AppRoutes.register,
            arguments: {'phone': widget.phone, 'countryCode': widget.countryCode},
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _resendOTP() async {
    if (_resendSeconds > 0) return;
    try {
      final response = await ApiService.post('whatsapp/resend-otp', {
        'phone': widget.phone,
        'country_code': widget.countryCode,
      });
      if (response['status'] == false) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Failed to resend')),
          );
        }
        return;
      }
      _startResendTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP resent successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to resend: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              Text('Verify Your Number', style: GoogleFonts.plusJakartaSans(
                fontSize: 30, fontWeight: FontWeight.w800, color: const Color(0xFF323233), letterSpacing: -0.75,
              )),
              const SizedBox(height: 12),
              Text(
                'We sent a 6-digit code via WhatsApp to\n+${widget.countryCode} ${widget.phone}',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              // OTP input
              PinCodeTextField(
                appContext: context,
                length: 6,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(16),
                  fieldHeight: 56,
                  fieldWidth: 48,
                  activeFillColor: Colors.white,
                  inactiveFillColor: const Color(0xFFF5F3F3),
                  selectedFillColor: Colors.white,
                  activeColor: AppColors.primary,
                  inactiveColor: const Color(0xFFE9E8E7),
                  selectedColor: AppColors.primary,
                ),
                enableActiveFill: true,
                textStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                ),
                onCompleted: (v) { _otpText = v; _verifyOTP(); },
                onChanged: (v) => _otpText = v,
              ),
              const SizedBox(height: 32),
              // Verify button
              GestureDetector(
                onTap: _isLoading ? null : _verifyOTP,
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
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Verify & Continue', style: GoogleFonts.inter(
                            fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                          )),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Resend
              GestureDetector(
                onTap: _resendSeconds == 0 ? _resendOTP : null,
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
                    children: [
                      const TextSpan(text: "Didn't receive the code? "),
                      TextSpan(
                        text: _resendSeconds > 0 ? 'Resend in ${_resendSeconds}s' : 'Resend',
                        style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: _resendSeconds > 0 ? AppColors.textTertiary : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
