import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';

class CategoriesRow extends StatelessWidget {
  const CategoriesRow({super.key});

  static const _categories = [
    {'name': 'Balloons', 'icon': 'cat_balloons', 'selected': true},
    {'name': 'Cakes', 'icon': 'cat_cakes', 'selected': false},
    {'name': 'Catering', 'icon': 'cat_catering', 'selected': false},
    {'name': 'Decor', 'icon': 'cat_decor', 'selected': false},
    {'name': 'Fun', 'icon': 'cat_fun', 'selected': false},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = cat['selected'] as bool;
          return GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.category,
                arguments: {'name': cat['name'] as String},
              );
            },
            child: SizedBox(
              width: 64,
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(48),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/icons/${cat['icon']}.svg',
                        width: 26,
                        height: 26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (cat['name'] as String).toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.55,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
