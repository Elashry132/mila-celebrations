import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_picker/country_picker.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';
import 'package:mila_celebrations/services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  Country _selectedCountry = Country(
    phoneCode: '966',
    countryCode: 'SA',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'Saudi Arabia',
    example: '512345678',
    displayName: 'Saudi Arabia',
    displayNameNoCountryCode: 'SA',
    e164Key: '',
  );
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null || !mounted) return;
      final auth = await googleUser.authentication;
      final response = await ApiService.post('auth/google', {
        'id_token': auth.idToken ?? '',
        'email': googleUser.email,
        'name': googleUser.displayName ?? '',
      });
      if (!mounted) return;
      if (response['status'] == true) {
        final token = response['token'] ?? response['data']?['token'] ?? response['access_token'];
        if (token != null) {
          await ApiService.saveToken(token.toString());
          if (mounted) Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Google sign-in failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google sign-in failed: $e')),
        );
      }
    }
  }

  Future<void> _handleAppleSignIn() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final response = await ApiService.post('auth/apple', {
        'identity_token': credential.identityToken ?? '',
        'email': credential.email ?? '',
        'given_name': credential.givenName ?? '',
        'family_name': credential.familyName ?? '',
      });
      if (!mounted) return;
      if (response['status'] == true) {
        final token = response['token'] ?? response['data']?['token'] ?? response['access_token'];
        if (token != null) {
          await ApiService.saveToken(token.toString());
          if (mounted) Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Apple sign-in failed')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Apple sign-in failed: $e')),
        );
      }
    }
  }

  Future<void> _sendOTP() async {
    if (_phoneController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.post('whatsapp/send-otp', {
        'phone': _phoneController.text.trim(),
        'country_code': _selectedCountry.phoneCode,
      });
      if (mounted) {
        if (response['status'] == true) {
          Navigator.of(context).pushNamed(
            AppRoutes.otpVerification,
            arguments: {
              'phone': _phoneController.text.trim(),
              'countryCode': _selectedCountry.phoneCode,
            },
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Failed to send OTP')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background decorations
          Positioned(
            top: -96, right: -96,
            child: Container(
              width: 384, height: 384,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                child: const SizedBox(),
              ),
            ),
          ),
          Positioned(
            bottom: -96, left: -96,
            child: Container(
              width: 320, height: 320,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: const SizedBox(),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),
                  // Logo
                  Center(
                    child: SvgPicture.asset('assets/icons/logo_sparkle.svg', width: 40, height: 40),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text('Welcome Back', style: GoogleFonts.plusJakartaSans(
                      fontSize: 36, fontWeight: FontWeight.w800, color: const Color(0xFF323233),
                      letterSpacing: -0.9,
                    )),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Sign in to continue planning\nyour dream celebration',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Phone input
                  Text('PHONE NUMBER', style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
                  )),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3F3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        // Country picker
                        GestureDetector(
                          onTap: () {
                            showCountryPicker(
                              context: context,
                              onSelect: (country) => setState(() => _selectedCountry = country),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                            child: Text(
                              '${_selectedCountry.flagEmoji} +${_selectedCountry.phoneCode}',
                              style: GoogleFonts.inter(
                                fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
                              ),
                            ),
                          ),
                        ),
                        Container(width: 1, height: 24, color: AppColors.divider),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              hintText: 'Enter your phone number',
                              hintStyle: GoogleFonts.inter(fontSize: 16, color: AppColors.textTertiary),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                              border: InputBorder.none,
                            ),
                            style: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF323233)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Send OTP button
                  GestureDetector(
                    onTap: _isLoading ? null : _sendOTP,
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
                            : Text('Send OTP via WhatsApp', style: GoogleFonts.inter(
                                fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                              )),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Divider
                  Row(
                    children: [
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('or continue with', style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textTertiary,
                        )),
                      ),
                      Expanded(child: Container(height: 1, color: AppColors.divider)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Social login buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _handleGoogleSignIn,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.g_mobiledata_rounded, size: 28, color: Color(0xFF323233)),
                                const SizedBox(width: 8),
                                Text('Google', style: GoogleFonts.inter(
                                  fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
                                )),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: _handleAppleSignIn,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.apple_rounded, size: 24, color: Color(0xFF323233)),
                                const SizedBox(width: 8),
                                Text('Apple', style: GoogleFonts.inter(
                                  fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF323233),
                                )),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Forgot password
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
                      child: Text('Forgot Password?', style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary,
                      )),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Sign up link
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
                          children: [
                            const TextSpan(text: "Don't have an account? "),
                            TextSpan(
                              text: 'Sign Up',
                              style: GoogleFonts.inter(
                                fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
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
}
