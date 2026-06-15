import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';

class FeaturedVendorsSection extends StatefulWidget {
  const FeaturedVendorsSection({super.key});

  @override
  State<FeaturedVendorsSection> createState() => _FeaturedVendorsSectionState();
}

class _FeaturedVendorsSectionState extends State<FeaturedVendorsSection> {
  bool _isLoading = true;
  List<dynamic> _vendors = [];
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
      final response = await ApiService.get('vendors?featured=1&limit=5');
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
    return Column(
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SELECTED FOR YOU',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Featured Vendors',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF323233),
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'View All',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6E4A4A),
                    ),
                  ),
                  const SizedBox(width: 4),
                  SvgPicture.asset(
                    'assets/icons/chevron_right_small.svg',
                    width: 4,
                    height: 7,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Content area
        if (_isLoading)
          const SizedBox(
            height: 424,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          SizedBox(
            height: 424,
            child: Center(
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
          )
        else if (_vendors.isEmpty)
          SizedBox(
            height: 424,
            child: Center(
              child: Text(
                'No featured vendors available.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          // Vendor cards
          SizedBox(
            height: 424,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _vendors.length,
              itemBuilder: (context, index) {
                final vendor = _vendors[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < _vendors.length - 1 ? 24 : 0,
                  ),
                  child: _VendorCard(
                    name: vendor['name']?.toString() ?? 'Vendor',
                    description: vendor['description']?.toString() ?? vendor['desc']?.toString() ?? '',
                    imageUrl: vendor['image']?.toString() ?? vendor['photo']?.toString() ?? '',
                    rating: vendor['rating']?.toString() ?? '0.0',
                    opacity: index == 0 ? 1.0 : (index == 1 ? 0.8 : 0.6),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _VendorCard extends StatelessWidget {
  final String name;
  final String description;
  final String imageUrl;
  final String rating;
  final double opacity;

  const _VendorCard({
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: 280,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              height: 360,
              width: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(48),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(48),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl.startsWith('http')
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.surfaceVariant,
                              child: const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 48,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          )
                        : Image.asset(
                            imageUrl.isNotEmpty ? imageUrl : 'assets/images/vendor_1.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.surfaceVariant,
                              child: const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 48,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          ),
                    // Rating badge
                    Positioned(
                      top: 16,
                      right: 16,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0D000000),
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/icons/star.svg',
                                width: 12,
                                height: 11,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF323233),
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
            const SizedBox(height: 16),
            // Vendor name
            Text(
              name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF323233),
                height: 1.56,
              ),
            ),
            // Description
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.43,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
