import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/core/routes/app_routes.dart';

class BookServiceScreen extends StatefulWidget {
  final String vendorId;
  final String serviceId;
  final String? vendorName;
  final String? serviceName;

  const BookServiceScreen({
    super.key,
    required this.vendorId,
    required this.serviceId,
    this.vendorName,
    this.serviceName,
  });

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  int _selectedTier = 0; // 0 = premium, 1 = standard
  int _selectedDay = 12;
  int _selectedTimeSlot = 0; // 0 = 09:00 AM
  final DateTime _currentMonth = DateTime(2023, 10); // October 2023 as shown in design

  // Tier data
  final List<Map<String, dynamic>> _tiers = [
    {
      'iconPath': 'assets/icons/tier_premium.svg',
      'price': 499.0,
      'priceDisplay': '\$499',
      'originalPrice': '\$549',
      'title': 'Full Event Decoration',
      'description': 'Complete thematic transformation including floral arrangements, lighting, and custom backdrops.',
      'tags': ['6 HOURS', 'VIP SUPPORT'],
      'duration': '6 hours',
    },
    {
      'iconPath': 'assets/icons/tier_standard.svg',
      'price': 150.0,
      'priceDisplay': '\$150',
      'originalPrice': '\$199',
      'title': 'Table Setting Only',
      'description': 'Elegant tabletop curation with premium linens, centerpieces, and stationery for up to 12 guests.',
      'tags': ['2 HOURS', 'ESSENTIALS'],
      'duration': '2 hours',
    },
  ];

  // Time slots data
  final List<String> _timeSlots = [
    '09:00 AM', '10:30 AM', '01:00 PM', '03:30 PM', '06:00 PM', '08:00 PM',
  ];

  String get _selectedTimeString => _timeSlots[_selectedTimeSlot];

  String get _selectedDateString {
    final date = DateTime(_currentMonth.year, _currentMonth.month, _selectedDay);
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String get _selectedDateIso {
    return '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}-${_selectedDay.toString().padLeft(2, '0')}';
  }

  void _onContinue() {
    final tier = _tiers[_selectedTier];
    Navigator.of(context).pushNamed(
      AppRoutes.confirmBooking,
      arguments: {
        'vendor_id': widget.vendorId,
        'service_id': widget.serviceId,
        'vendor_name': widget.vendorName ?? 'Vendor',
        'service_name': tier['title'],
        'tier_index': _selectedTier,
        'price': tier['price'],
        'price_display': tier['priceDisplay'],
        'duration': tier['duration'],
        'date': _selectedDateString,
        'date_iso': _selectedDateIso,
        'time': _selectedTimeString,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
              // Progress section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildProgressSection(),
                ),
              ),
              // Service tier selection
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                  child: _buildServiceTierSection(),
                ),
              ),
              // Calendar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                  child: _buildCalendarSection(),
                ),
              ),
              // Time slots
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                  child: _buildTimeSlotsSection(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),
          _buildHeader(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2.5),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            'IN PROGRESS',
            style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF654242), letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Personalize Your Celebration',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          ),
        ),
        const SizedBox(height: 16),
        // Progress bar
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEDED),
            borderRadius: BorderRadius.circular(9999),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.33,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7B5556), Color(0xFFFDCBCB)],
                ),
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceTierSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a Service Tier',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
          ),
        ),
        const SizedBox(height: 24),
        // Premium option
        _buildTierCard(
          index: 0,
          iconPath: _tiers[0]['iconPath'],
          price: _tiers[0]['priceDisplay'],
          title: _tiers[0]['title'],
          description: _tiers[0]['description'],
          tags: List<String>.from(_tiers[0]['tags']),
          isSelected: _selectedTier == 0,
        ),
        const SizedBox(height: 24),
        // Standard option
        _buildTierCard(
          index: 1,
          iconPath: _tiers[1]['iconPath'],
          price: _tiers[1]['priceDisplay'],
          title: _tiers[1]['title'],
          description: _tiers[1]['description'],
          tags: List<String>.from(_tiers[1]['tags']),
          isSelected: _selectedTier == 1,
        ),
      ],
    );
  }

  Widget _buildTierCard({
    required int index,
    required String iconPath,
    required String price,
    required String title,
    required String description,
    required List<String> tags,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedTier = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF5F3F3),
          borderRadius: BorderRadius.circular(48),
          border: isSelected
              ? Border.all(color: AppColors.primaryLight, width: 2)
              : null,
          boxShadow: isSelected
              ? const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))]
              : null,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SvgPicture.asset(iconPath, width: 46, height: 46),
                    Text(
                      price,
                      style: GoogleFonts.inter(
                        fontSize: 20, fontWeight: FontWeight.w700,
                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(title, style: GoogleFonts.inter(
                  fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                )),
                const SizedBox(height: 6),
                Text(description, style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.625,
                )),
                const SizedBox(height: 16),
                Row(
                  children: tags.map((tag) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEFEDED) : const Color(0xFFE9E8E7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(tag, style: GoogleFonts.inter(
                        fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                      )),
                    ),
                  )).toList(),
                ),
              ],
            ),
            if (isSelected)
              Positioned(
                top: -8,
                right: -8,
                child: SvgPicture.asset('assets/icons/checkmark_circle.svg', width: 20, height: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarSection() {
    final prevMonthDays = [25, 26, 27, 28, 29];
    final weekDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pick a Date', style: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
        )),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3F3),
            borderRadius: BorderRadius.circular(48),
          ),
          child: Column(
            children: [
              // Month header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('October 2023', style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                  )),
                  Row(
                    children: [
                      _buildCalNavButton('assets/icons/chevron_left_cal.svg'),
                      const SizedBox(width: 8),
                      _buildCalNavButton('assets/icons/chevron_right_cal.svg'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Weekday headers
              Row(
                children: weekDays.map((d) => Expanded(
                  child: Text(d, textAlign: TextAlign.center, style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFB2B2B1),
                  )),
                )).toList(),
              ),
              const SizedBox(height: 24),
              // Calendar grid (3 rows shown in design: row with prev month + 1,2; row 3-9; row 10-16)
              _buildCalendarRow(prevMonthDays + [1, 2], startFromPrev: true),
              const SizedBox(height: 24),
              _buildCalendarRow(List.generate(7, (i) => i + 3)),
              const SizedBox(height: 24),
              _buildCalendarRow(List.generate(7, (i) => i + 10)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalNavButton(String iconPath) {
    return Container(
      width: 32, height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Center(child: SvgPicture.asset(iconPath, width: 7, height: 12)),
    );
  }

  Widget _buildCalendarRow(List<int> days, {bool startFromPrev = false}) {
    return Row(
      children: List.generate(7, (i) {
        final day = days[i];
        final isPrevMonth = startFromPrev && i < 5;
        final isSelected = !isPrevMonth && day == _selectedDay;
        return Expanded(
          child: GestureDetector(
            onTap: isPrevMonth ? null : () => setState(() => _selectedDay = day),
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: isSelected ? BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ) : null,
              child: Text(
                '$day',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : (isPrevMonth ? FontWeight.w400 : FontWeight.w500),
                  color: isSelected
                      ? Colors.white
                      : isPrevMonth
                          ? const Color(0xFFB2B2B1).withValues(alpha: 0.3)
                          : const Color(0xFF323233),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTimeSlotsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Available Slots', style: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
        )),
        const SizedBox(height: 24),
        _buildTimeGroup('MORNING', 'assets/icons/sun_morning.svg', ['09:00 AM', '10:30 AM'], 0),
        const SizedBox(height: 16),
        _buildTimeGroup('AFTERNOON', 'assets/icons/sun_afternoon.svg', ['01:00 PM', '03:30 PM'], 2),
        const SizedBox(height: 16),
        _buildTimeGroup('EVENING', 'assets/icons/moon_evening.svg', ['06:00 PM', '08:00 PM'], 4, disabled: true),
      ],
    );
  }

  Widget _buildTimeGroup(String label, String iconPath, List<String> slots, int startIndex, {bool disabled = false}) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(48),
        border: Border.all(color: const Color(0xFFB2B2B1).withValues(alpha: 0.1)),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(iconPath, width: 13, height: 13),
              const SizedBox(width: 12),
              Text(label, style: GoogleFonts.inter(
                fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFB2B2B1), letterSpacing: 0.6,
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(slots.length, (i) {
              final slotIndex = startIndex + i;
              final isSelected = _selectedTimeSlot == slotIndex && !disabled;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
                  child: GestureDetector(
                    onTap: disabled ? null : () => setState(() => _selectedTimeSlot = slotIndex),
                    child: Opacity(
                      opacity: disabled ? 0.5 : 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFE3F8CC) : const Color(0xFFF5F3F3),
                          borderRadius: BorderRadius.circular(32),
                          border: isSelected
                              ? Border.all(color: const Color(0xFF536443).withValues(alpha: 0.2))
                              : null,
                        ),
                        child: Text(
                          slots[i],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 14, fontWeight: FontWeight.w600,
                            color: isSelected ? const Color(0xFF4E5F3E) : const Color(0xFF323233),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: SizedBox(
                            width: 40, height: 40,
                            child: Center(
                              child: SvgPicture.asset('assets/icons/back_chevron.svg', width: 16, height: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text('Book Service', style: GoogleFonts.plusJakartaSans(
                          fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.5,
                        )),
                      ],
                    ),
                    // Vendor avatar
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryLight, width: 2),
                      ),
                      child: ClipOval(
                        child: Image.asset('assets/images/vendor_avatar_book.png', fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                        ),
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

  Widget _buildBottomBar() {
    final tier = _tiers[_selectedTier];
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(48),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(48),
                border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 30, offset: Offset(0, -8)),
                ],
              ),
              child: Row(
                children: [
                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(tier['originalPrice'], style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFFB2B2B1),
                        decoration: TextDecoration.lineThrough,
                      )),
                      Text(tier['priceDisplay'], style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary,
                      )),
                    ],
                  ),
                  const SizedBox(width: 24),
                  // Continue button
                  Expanded(
                    child: GestureDetector(
                      onTap: _onContinue,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)],
                          ),
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Continue', style: GoogleFonts.inter(
                              fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white,
                            )),
                            const SizedBox(width: 8),
                            SvgPicture.asset('assets/icons/arrow_right_continue.svg', width: 16, height: 16),
                          ],
                        ),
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
}
