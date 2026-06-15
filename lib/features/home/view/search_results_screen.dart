import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _searchController = TextEditingController();
  int _selectedFilter = 0;
  final _filters = ['All', 'Vendors', 'Services', 'Venues'];

  static const _results = [
    {
      'name': 'Lumière Events',
      'category': 'Bespoke Design & Florals',
      'rating': '4.9',
      'price': 'From \$450',
      'image': 'assets/images/vendor_1.png',
    },
    {
      'name': 'Velvet Crust',
      'category': 'Artisanal Patisserie',
      'rating': '4.8',
      'price': 'From \$320',
      'image': 'assets/images/vendor_2.png',
    },
    {
      'name': 'Cuisine Royale',
      'category': 'High-End Catering',
      'rating': '5.0',
      'price': 'From \$590',
      'image': 'assets/images/vendor_3.png',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                _buildFilterChips(),
                const SizedBox(height: 24),
                Text('${_results.length} results found', style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textTertiary,
                )),
                const SizedBox(height: 16),
                ..._results.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildResultCard(r),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: AppColors.surface.withValues(alpha: 0.7),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9E8E7), borderRadius: BorderRadius.circular(48),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          SvgPicture.asset('assets/icons/search.svg', width: 16, height: 16),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              decoration: InputDecoration(
                                hintText: 'Search vendors, services...',
                                hintStyle: GoogleFonts.inter(fontSize: 15, color: AppColors.textTertiary),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: GoogleFonts.inter(fontSize: 15, color: const Color(0xFF323233)),
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedFilter == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : const Color(0xFFF5F3F3),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(_filters[index], style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultCard(Map<String, String> result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(48),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 20, offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: SizedBox(
              width: 80, height: 80,
              child: Image.asset(result['image']!, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result['name']!, style: GoogleFonts.plusJakartaSans(
                  fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                )),
                Text(result['category']!, style: GoogleFonts.inter(
                  fontSize: 13, color: AppColors.textSecondary,
                )),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF5C518)),
                    const SizedBox(width: 4),
                    Text(result['rating']!, style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                    )),
                    const SizedBox(width: 16),
                    Text(result['price']!, style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary,
                    )),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}
