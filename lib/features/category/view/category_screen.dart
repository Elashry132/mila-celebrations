import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';
import '../widgets/vendor_listing_card.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryName;

  const CategoryScreen({super.key, required this.categoryName});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool _isLoading = true;
  List<dynamic> _vendors = [];
  String? _error;

  static const _filters = [
    {'label': 'Price Range', 'selected': true},
    {'label': 'Rating 4.5+', 'selected': false},
    {'label': 'Nearby', 'selected': false},
    {'label': 'Custom Palette', 'selected': false},
    {'label': 'Organic Arches', 'selected': false},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String get _categorySlug => widget.categoryName.toLowerCase().replaceAll(' ', '-');

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final response = await ApiService.get('vendors?category=$_categorySlug');
      if (!mounted) return;
      if (response['status'] == true) {
        setState(() {
          _vendors = response['data'] is List ? response['data'] : [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response['message'] ?? 'Failed to load vendors';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Scrollable content
          RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                // Space for header
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
                // Hero header section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildHeroHeader(),
                  ),
                ),
                // Filter chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: _buildFilterChips(),
                  ),
                ),
                // Content
                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 64),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (_error != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 64),
                      child: Center(
                        child: Column(
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: _loadData,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  'Retry',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFFF7F6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (_vendors.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 64),
                      child: Center(
                        child: Text(
                          'No vendors found in this category.',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )
                else ...[
                  // Vendor listing
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final vendor = _vendors[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 48),
                            child: VendorListingCard(
                              name: vendor['name']?.toString() ?? 'Vendor',
                              location: vendor['location']?.toString() ?? vendor['address']?.toString() ?? '',
                              rating: vendor['rating']?.toString() ?? '0.0',
                              price: vendor['price']?.toString() ?? vendor['starting_price']?.toString() ?? '',
                              imagePath: vendor['image']?.toString() ?? vendor['photo']?.toString() ?? '',
                            ),
                          );
                        },
                        childCount: _vendors.length,
                      ),
                    ),
                  ),
                  // Load more button + footer
                  SliverToBoxAdapter(
                    child: _buildFooter(),
                  ),
                ],
                // Bottom spacing
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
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
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(
                                    'assets/icons/back_arrow.svg',
                                    width: 16,
                                    height: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'The Editorial Marketplace',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: SvgPicture.asset(
                              'assets/icons/heart_outline.svg',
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

  Widget _buildHeroHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PREMIUM CURATION',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
            letterSpacing: 0.55,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: GoogleFonts.plusJakartaSans(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              height: 1.0,
              letterSpacing: -1.2,
            ),
            children: [
              TextSpan(
                text: '${widget.categoryName} &\n',
                style: const TextStyle(color: Color(0xFF323233)),
              ),
              const TextSpan(
                text: 'Artistic\nInstallations',
                style: TextStyle(color: Color(0xFF6E4A4A)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Elevate your celebration with curated ${widget.categoryName.toLowerCase()} stylists and sculptural event installations.',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            height: 1.56,
          ),
        ),
        const SizedBox(height: 24),
        // Sort by row
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SvgPicture.asset(
              'assets/icons/sort_icon.svg',
              width: 10,
              height: 7,
            ),
            const SizedBox(width: 8),
            Text(
              'Sort by:',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'Premium Picks',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF323233),
              ),
            ),
            const SizedBox(width: 4),
            SvgPicture.asset(
              'assets/icons/dropdown_arrow.svg',
              width: 24,
              height: 24,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = filter['selected'] as bool;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE3F8CC)
                  : const Color(0xFFE9E8E7),
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  SvgPicture.asset(
                    'assets/icons/filter_icon.svg',
                    width: 14,
                    height: 9,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  filter['label'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF3C4D2D)
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        // Explore More button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 40,
                offset: const Offset(0, 20),
                spreadRadius: -10,
              ),
            ],
          ),
          child: Text(
            'Explore More Stylists',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFFFF7F6),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'SHOWING ${_vendors.length} CURATED VENDORS',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}
