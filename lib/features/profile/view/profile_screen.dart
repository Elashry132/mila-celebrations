import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _favorites = [
    {'name': 'Petal & Bloom', 'image': 'assets/images/fav_petal.png'},
    {'name': 'Sugar Art', 'image': 'assets/images/fav_sugar.png'},
    {'name': 'The Loft', 'image': 'assets/images/fav_loft.png'},
    {'name': 'Frame Stories', 'image': 'assets/images/fav_frame.png'},
  ];

  static const _settings = [
    {'label': 'Personal Info', 'icon': 'settings_person'},
    {'label': 'Notification Preferences', 'icon': 'settings_notification'},
    {'label': 'Payment Methods', 'icon': 'settings_payment'},
    {'label': 'Address Book', 'icon': 'location_pin'},
    {'label': 'Linked Accounts', 'icon': 'settings_linked'},
    {'label': 'Privacy & Security', 'icon': 'settings_privacy'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 40),
                _buildStats(),
                const SizedBox(height: 40),
                _buildFavoritesSection(),
                const SizedBox(height: 40),
                _buildAccountSettings(),
                const SizedBox(height: 40),
                _buildSupportSection(),
              ],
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
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                  ),
                  Text('Profile', style: GoogleFonts.plusJakartaSans(
                    fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.45,
                  )),
                  SvgPicture.asset('assets/icons/settings_gear.svg', width: 20, height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        // Avatar with edit badge
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 128, height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: ClipOval(
                    child: Image.asset('assets/images/profile_alex.png', fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0, right: 0,
              child: SvgPicture.asset('assets/icons/edit_pencil.svg', width: 27, height: 27),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Alex Rivera', style: GoogleFonts.plusJakartaSans(
          fontSize: 30, fontWeight: FontWeight.w800, color: const Color(0xFF323233), letterSpacing: -0.75,
        )),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight, borderRadius: BorderRadius.circular(9999),
          ),
          child: Text('MEMBER SINCE OCT 2023', style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF654242), letterSpacing: 0.6,
          )),
        ),
      ],
    );
  }

  Widget _buildStats() {
    const stats = [
      {'value': '24', 'label': 'SAVED\nVENDORS'},
      {'value': '12', 'label': 'TOTAL\nBOOKINGS'},
      {'value': '08', 'label': 'REVIEWS\nWRITTEN'},
    ];
    return Row(
      children: stats.map((s) => Expanded(
        child: Container(
          margin: EdgeInsets.only(
            right: s != stats.last ? 16 : 0,
          ),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(48),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
          child: Column(
            children: [
              Text(s['value']!, style: GoogleFonts.inter(
                fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary,
              )),
              Text(s['label']!, textAlign: TextAlign.center, style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                letterSpacing: 1, height: 1.5,
              )),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildFavoritesSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('My Favorites', style: GoogleFonts.plusJakartaSans(
              fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
            )),
            Text('View All', style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary,
            )),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _favorites.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final fav = _favorites[index];
              return SizedBox(
                width: 80,
                child: Column(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryLight, width: 2),
                        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
                      ),
                      child: ClipOval(
                        child: Image.asset(fav['image']!, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(fav['name']!, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF323233)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Account Settings', style: GoogleFonts.plusJakartaSans(
          fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
        )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
          ),
          child: Builder(builder: (context) {
            final routes = {
              'Personal Info': AppRoutes.editProfile,
              'Notification Preferences': AppRoutes.notificationPreferences,
            };
            return Column(
              children: _settings.map((s) => _buildSettingsRow(
                s['label']!, s['icon']!,
                onTap: routes.containsKey(s['label'])
                    ? () => Navigator.of(context).pushNamed(routes[s['label']]!)
                    : null,
              )).toList(),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSettingsRow(String label, String icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset('assets/icons/$icon.svg', width: 16, height: 20),
                ),
              ),
              const SizedBox(width: 16),
              Text(label, style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233),
              )),
            ],
          ),
          SvgPicture.asset('assets/icons/chevron_right_settings.svg', width: 7, height: 12),
        ],
      ),
    ),
    );
  }

  Widget _buildSupportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Support', style: GoogleFonts.plusJakartaSans(
          fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
        )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
          ),
          child: Column(
            children: [
              // Help Center
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset('assets/icons/help_center.svg', width: 20, height: 20),
                        const SizedBox(width: 16),
                        Text('Help Center', style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233),
                        )),
                      ],
                    ),
                    SvgPicture.asset('assets/icons/external_link.svg', width: 18, height: 18),
                  ],
                ),
              ),
              // Terms of Service
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset('assets/icons/terms_doc.svg', width: 16, height: 20),
                        const SizedBox(width: 16),
                        Text('Terms of Service', style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233),
                        )),
                      ],
                    ),
                    SvgPicture.asset('assets/icons/chevron_right_settings.svg', width: 7, height: 12),
                  ],
                ),
              ),
              // Log Out
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFAA371C).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset('assets/icons/logout_icon.svg', width: 18, height: 18),
                    const SizedBox(width: 16),
                    Text('LOG OUT', style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFFAA371C), letterSpacing: 1.4,
                    )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
