import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/categories_row.dart';
import '../widgets/promo_banner.dart';
import '../widgets/featured_vendors_section.dart';
import '../widgets/popular_services_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Scrollable content
          CustomScrollView(
            slivers: [
              // Space for header
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
              // Search bar
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: SearchBarWidget(),
                ),
              ),
              // Categories
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 32, left: 24),
                  child: CategoriesRow(),
                ),
              ),
              // Promo banner
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 32, left: 24, right: 24),
                  child: PromoBanner(),
                ),
              ),
              // Featured Vendors
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: FeaturedVendorsSection(),
                ),
              ),
              // Popular Services
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 48, left: 24, right: 24),
                  child: PopularServicesSection(),
                ),
              ),
              // Bottom spacing for nav bar
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          // Floating header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: AppColors.surface.withValues(alpha: 0.7),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Location
                          Row(
                            children: [
                              SvgPicture.asset(
                                'assets/icons/location_pin.svg',
                                width: 16,
                                height: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Paris, FR',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                  letterSpacing: -0.35,
                                ),
                              ),
                            ],
                          ),
                          // Brand name
                          Text(
                            'Mila',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          // Notification bell
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: SvgPicture.asset(
                              'assets/icons/notification_bell.svg',
                              width: 16,
                              height: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
