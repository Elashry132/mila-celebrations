import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';

class ChatScreen extends StatelessWidget {
  final String vendorName;
  final String vendorImage;

  const ChatScreen({
    super.key,
    required this.vendorName,
    required this.vendorImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background decorations
          Positioned(
            top: -109, right: -39,
            child: Container(
              width: 195, height: 544,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                child: const SizedBox(),
              ),
            ),
          ),
          Positioned(
            bottom: -109, left: -39,
            child: Container(
              width: 156, height: 435,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                child: const SizedBox(),
              ),
            ),
          ),
          // Chat content
          Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  children: [
                    _buildDateMarker('Today'),
                    const SizedBox(height: 32),
                    _buildVendorMessage(
                      'Hello Alex! I\'ve just finished the preliminary floral mood board for your June celebration. Would you like to take a look at the palette?',
                      '09:41 AM',
                    ),
                    const SizedBox(height: 24),
                    _buildUserMessage(
                      'That would be amazing! I\'m particularly interested in how the peonies will look with the velvet table runners.',
                      '09:43 AM',
                    ),
                    const SizedBox(height: 24),
                    _buildVendorImageMessage(
                      'assets/images/floral_mood.png',
                      'Here\'s the vision. The \'Velvet & Vine\' aesthetic really shines here with the muted tones and organic textures.',
                      '09:45 AM',
                    ),
                    const SizedBox(height: 24),
                    _buildUserMessage(
                      'This is exactly what I was imagining. Let\'s proceed with these vendors!',
                      '09:48 AM',
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
          // Input bar
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: AppColors.background.withValues(alpha: 0.7),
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
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: SvgPicture.asset('assets/icons/back_arrow_chat.svg', width: 16, height: 16),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Vendor avatar + info
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ClipOval(
                            child: SizedBox(
                              width: 40, height: 40,
                              child: Image.asset('assets/images/chat_bloom_avatar.png', fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              width: 12, height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFF536443),
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.background, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vendorName,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF4C0519),
                              letterSpacing: -0.4, height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('ONLINE', style: GoogleFonts.inter(
                            fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF78716C), letterSpacing: 1,
                          )),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SvgPicture.asset('assets/icons/phone_call.svg', width: 18, height: 18),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SvgPicture.asset('assets/icons/more_dots.svg', width: 4, height: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateMarker(String text) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEFEDED),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          text.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFA8A29E), letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildVendorMessage(String text, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.fromLTRB(16, 16, 21, 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(48),
              topRight: Radius.circular(48),
              bottomRight: Radius.circular(48),
              bottomLeft: Radius.circular(2),
            ),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
          child: Text(text, style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233), height: 1.625,
          )),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 8),
          child: Text(time, style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFA8A29E),
          )),
        ),
      ],
    );
  }

  Widget _buildUserMessage(String text, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.fromLTRB(16, 16, 25, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment(-1, -1),
              end: Alignment(1, 1),
              colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(48),
              topRight: Radius.circular(48),
              bottomLeft: Radius.circular(48),
              bottomRight: Radius.circular(2),
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
            ],
          ),
          child: Text(text, style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFFFFF7F6), height: 1.625,
          )),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 4, top: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(time, style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFA8A29E),
              )),
              const SizedBox(width: 4),
              SvgPicture.asset('assets/icons/double_check.svg', width: 11, height: 6),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVendorImageMessage(String imagePath, String text, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3),
            borderRadius: BorderRadius.circular(48),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: SizedBox(
                  height: 192, width: double.infinity,
                  child: Image.asset(imagePath, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(text, style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233), height: 1.625,
                )),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 12),
          child: Text(time, style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFA8A29E),
          )),
        ),
      ],
    );
  }

  Widget _buildInputBar() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: AppColors.background.withValues(alpha: 0.8),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            child: Row(
              children: [
                // Plus button
                Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9E8E7), shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset('assets/icons/plus_attach.svg', width: 14, height: 14),
                  ),
                ),
                const SizedBox(width: 12),
                // Text input
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E8E7),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Message $vendorName...',
                              style: GoogleFonts.inter(
                                fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFFA8A29E),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12, top: 4, bottom: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: SvgPicture.asset('assets/icons/image_attach.svg', width: 18, height: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Send button
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(-1, -1), end: Alignment(1, 1),
                      colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset('assets/icons/send_arrow.svg', width: 19, height: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
