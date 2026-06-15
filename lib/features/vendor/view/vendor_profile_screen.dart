import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';

class VendorProfileScreen extends StatefulWidget {
  final String vendorId;

  const VendorProfileScreen({super.key, required this.vendorId});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  int _selectedTab = 0;
  final _tabs = ['Description', 'Services', 'Reviews', 'Policies'];

  bool _isLoading = true;
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final response = await ApiService.get('vendors/${widget.vendorId}');
      if (!mounted) return;
      if (response['status'] == true) {
        setState(() {
          _data = response['data'] is Map<String, dynamic> ? response['data'] : response;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response['message'] ?? 'Failed to load vendor';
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

  // Helper to safely get string from vendor data
  String _str(String key, [String fallback = '']) => _data?[key]?.toString() ?? fallback;

  // Helper to get nested list
  List<dynamic> _list(String key) {
    final val = _data?[key];
    return val is List ? val : [];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            const Center(child: CircularProgressIndicator()),
            _buildHeader(),
          ],
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
            _buildHeader(),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
                // Image gallery
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildImageGallery(),
                  ),
                ),
                // Vendor header info
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: _buildVendorHeader(),
                  ),
                ),
                // Tabs
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
                    child: _buildTabs(),
                  ),
                ),
                // Description section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: _buildDescriptionSection(),
                  ),
                ),
                // Expertise & Style
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: _buildExpertiseSection(),
                  ),
                ),
                // Reviews
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: _buildReviewsSection(),
                  ),
                ),
                // Services
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 0),
                    child: _buildServicesSection(),
                  ),
                ),
                // Map preview
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: _buildMapPreview(),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
          // Header
          _buildHeader(),
          // Bottom book now bar
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageWidget(String imageSource, {BoxFit fit = BoxFit.cover}) {
    if (imageSource.startsWith('http')) {
      return Image.network(
        imageSource,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
      );
    }
    return Image.asset(
      imageSource.isNotEmpty ? imageSource : 'assets/images/vendor_profile_1.png',
      fit: fit,
      errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
    );
  }

  Widget _buildImageGallery() {
    final images = _list('images');
    final mainImage = images.isNotEmpty ? images[0].toString() : _str('image', _str('photo', 'assets/images/vendor_profile_1.png'));
    final secondImage = images.length > 1 ? images[1].toString() : 'assets/images/vendor_profile_2.png';
    final thirdImage = images.length > 2 ? images[2].toString() : 'assets/images/vendor_profile_3.png';

    return Column(
      children: [
        // Main image
        ClipRRect(
          borderRadius: BorderRadius.circular(48),
          child: SizedBox(
            height: 269,
            width: double.infinity,
            child: _buildImageWidget(mainImage),
          ),
        ),
        const SizedBox(height: 16),
        // Two smaller images
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: SizedBox(
                  height: 171,
                  child: _buildImageWidget(secondImage),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: SizedBox(
                  height: 171,
                  child: _buildImageWidget(thirdImage),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVendorHeader() {
    final rating = _str('rating', '4.9');
    final reviewCount = _data?['review_count']?.toString() ?? _data?['reviews_count']?.toString() ?? '0';
    final badge = _str('badge', _str('category', 'VENDOR'));
    final name = _str('name', 'Vendor');
    final location = _str('location', _str('address', ''));
    final tagline = _str('tagline', _str('subtitle', ''));
    final followersCount = _data?['followers_count']?.toString() ?? '0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge + rating row
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4E5F3E),
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SvgPicture.asset('assets/icons/star_filled.svg', width: 12, height: 11),
            const SizedBox(width: 4),
            Text(
              rating,
              style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '($reviewCount reviews)',
              style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Vendor name
        Text(
          name,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF323233),
            letterSpacing: -0.9,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        // Location
        Row(
          children: [
            SvgPicture.asset('assets/icons/location_small.svg', width: 11, height: 13),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                tagline.isNotEmpty ? '$location \u2022 $tagline' : location,
                style: GoogleFonts.inter(
                  fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Avatar stack
        SizedBox(
          height: 48,
          child: Stack(
            children: [
              _buildAvatar(_str('avatar_1', 'assets/images/vendor_avatar_1.png'), 0),
              _buildAvatar(_str('avatar_2', 'assets/images/vendor_avatar_2.png'), 36),
              Positioned(
                left: 72,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9E8E7),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 4),
                  ),
                  child: Center(
                    child: Text(
                      '+$followersCount',
                      style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(String path, double left) {
    return Positioned(
      left: left,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.background, width: 4),
        ),
        child: ClipOval(
          child: _buildImageWidget(path),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: List.generate(_tabs.length, (i) {
        final isSelected = _selectedTab == i;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedTab = i),
            child: Container(
              padding: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                _tabs[i],
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDescriptionSection() {
    final title = _str('description_title', 'The Art of Baking');
    final description = _str('description', _str('about', ''));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 18, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.625,
          ),
        ),
      ],
    );
  }

  Widget _buildExpertiseSection() {
    final tags = _list('expertise');
    final displayTags = tags.isNotEmpty
        ? tags.map((t) => t.toString()).toList()
        : const [
            'Minimalist Fondant',
            'Edible Gold Leaf',
            'Sugar Flower Artistry',
            'Gluten-Free Luxury',
            'Hand-Painted Details',
          ];

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3),
        borderRadius: BorderRadius.circular(48),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expertise & Style',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
            ),
          ),
          const SizedBox(height: 24),
          ...displayTags.map((tag) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: const [
                  BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              child: Text(
                tag,
                style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF323233),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    final reviews = _list('reviews');

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Reviews', style: GoogleFonts.plusJakartaSans(
              fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
            )),
            Row(
              children: [
                Text('VIEW ALL', style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1.4,
                )),
                const SizedBox(width: 4),
                SvgPicture.asset('assets/icons/chevron_right_primary.svg', width: 4, height: 7),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        if (reviews.isNotEmpty)
          ...reviews.take(3).map((review) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildReviewCard(review),
          ))
        else
          _buildReviewCard(null),
      ],
    );
  }

  Widget _buildReviewCard(dynamic review) {
    final reviewerName = review != null ? (review['user_name'] ?? review['reviewer'] ?? 'Anonymous').toString() : 'Sarah Mitchell';
    final reviewText = review != null ? (review['text'] ?? review['comment'] ?? '').toString() : '"The wedding cake was beyond our expectations. It wasn\'t just a cake; it was the main attraction of our reception. Truly remarkable craftsmanship."';
    final reviewerImage = review != null ? (review['user_image'] ?? review['avatar'] ?? '').toString() : 'assets/images/reviewer_avatar.png';
    final reviewRating = review != null ? (int.tryParse(review['rating']?.toString() ?? '5') ?? 5) : 5;

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(48),
        border: Border.all(color: const Color(0xFFB2B2B1).withValues(alpha: 0.1)),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 48, height: 48,
                  child: _buildImageWidget(reviewerImage),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reviewerName, style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                  )),
                  Row(
                    children: List.generate(reviewRating, (_) => Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: SvgPicture.asset('assets/icons/star_small.svg', width: 10, height: 10),
                    )),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            reviewText,
            style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    final services = _list('services');

    // Background colors to cycle through
    const bgColors = [Color(0x33FDCBCB), Color(0x33E3F8CC), Color(0x4DF5F5DC)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('Services', style: GoogleFonts.plusJakartaSans(
            fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          )),
        ),
        const SizedBox(height: 24),
        if (services.isNotEmpty)
          ...services.asMap().entries.map((entry) {
            final svc = entry.value;
            final bgColor = bgColors[entry.key % bgColors.length];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(48),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/${svc['icon'] ?? 'cat_cakes'}.svg', width: 25, height: 25,
                          // ignore errors for missing icons
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(svc['name']?.toString() ?? 'Service', style: GoogleFonts.inter(
                            fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                          )),
                          Text(svc['price']?.toString() ?? '', style: GoogleFonts.inter(
                            fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF6E4A4A),
                          )),
                        ],
                      ),
                    ),
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset('assets/icons/arrow_right_white.svg', width: 14, height: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          })
        else
          // Fallback: show placeholder services if API didn't return any
          ...const [
            {'name': 'Signature Wedding Cake', 'price': '\u00A3850.00+', 'icon': 'cat_cakes', 'bg': Color(0x33FDCBCB)},
            {'name': 'Luxury Macaron Set (24)', 'price': '\u00A365.00', 'icon': 'macaron_icon', 'bg': Color(0x33E3F8CC)},
            {'name': 'Tasting Experience', 'price': '\u00A345.00', 'icon': 'tasting_icon', 'bg': Color(0x4DF5F5DC)},
          ].map((svc) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(48),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: svc['bg'] as Color,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/${svc['icon']}.svg', width: 25, height: 25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(svc['name'] as String, style: GoogleFonts.inter(
                          fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                        )),
                        Text(svc['price'] as String, style: GoogleFonts.inter(
                          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF6E4A4A),
                        )),
                      ],
                    ),
                  ),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3,
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgPicture.asset('assets/icons/arrow_right_white.svg', width: 14, height: 14),
                    ),
                  ),
                ],
              ),
            ),
          )),
      ],
    );
  }

  Widget _buildMapPreview() {
    final studioName = _str('studio_name', 'MAYFAIR STUDIO');

    return ClipRRect(
      borderRadius: BorderRadius.circular(48),
      child: SizedBox(
        height: 192,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.saturation),
              child: Opacity(
                opacity: 0.6,
                child: Image.asset('assets/images/map_preview.png', fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                ),
              ),
            ),
            Center(
              child: SvgPicture.asset('assets/icons/map_pin_marker.svg', width: 48, height: 54),
            ),
            Positioned(
              left: 16, right: 16, bottom: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(studioName.toUpperCase(), style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.6,
                        )),
                        Text('Directions', style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary,
                        )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: SvgPicture.asset('assets/icons/back_chevron.svg', width: 16, height: 16),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'The Editorial\nMarketplace',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary,
                            letterSpacing: -0.5, height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: SvgPicture.asset('assets/icons/share_icon.svg', width: 18, height: 20),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: SvgPicture.asset('assets/icons/heart_icon.svg', width: 20, height: 18),
                        ),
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
              boxShadow: const [
                BoxShadow(color: Color(0x0A000000), blurRadius: 40, offset: Offset(0, -10)),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)],
                  ),
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 25, offset: const Offset(0, 20), spreadRadius: -5,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset('assets/icons/calendar_icon.svg', width: 18, height: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Book Now',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                      ),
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
}
