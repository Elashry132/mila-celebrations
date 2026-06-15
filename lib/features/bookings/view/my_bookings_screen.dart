import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _selectedTab = 0;

  bool _isLoading = true;
  List<dynamic> _bookings = [];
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
      final response = await ApiService.get('bookings');
      if (!mounted) return;
      if (response['status'] == true) {
        setState(() {
          _bookings = response['data'] is List ? response['data'] : [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response['message'] ?? 'Failed to load bookings';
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

  // Map API status to display properties
  Map<String, dynamic> _statusStyle(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return {'color': 0xFFE3F8CC, 'textColor': 0xFF4E5F3E};
      case 'pending':
        return {'color': 0xFFFDCBCB, 'textColor': 0xFF654242};
      case 'completed':
        return {'color': 0xFFE3E2E2, 'textColor': 0xFF5F5F5F};
      case 'cancelled':
        return {'color': 0xFFFDCBCB, 'textColor': 0xFF654242};
      default:
        return {'color': 0xFFE9E8E7, 'textColor': 0xFF5F5F5F};
    }
  }

  Map<String, dynamic> _bookingToCardData(dynamic booking) {
    final status = (booking['status'] ?? 'pending').toString();
    final style = _statusStyle(status);
    final isCompleted = status.toLowerCase() == 'completed';

    return {
      'name': booking['vendor_name']?.toString() ?? booking['name']?.toString() ?? 'Vendor',
      'service': booking['service_name']?.toString() ?? booking['service']?.toString() ?? '',
      'date': booking['date']?.toString() ?? booking['booking_date']?.toString() ?? '',
      'price': booking['price']?.toString() ?? booking['total']?.toString() ?? '',
      'status': status,
      'statusColor': style['color'],
      'statusTextColor': style['textColor'],
      'image': booking['image']?.toString() ?? booking['vendor_image']?.toString() ?? '',
      'hasChat': booking['has_chat'] == true || status.toLowerCase() == 'confirmed',
      'isRebook': isCompleted,
      'opacity': isCompleted ? 0.7 : 1.0,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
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
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                          children: [
                            _buildTabSwitch(),
                            const SizedBox(height: 32),
                            if (_bookings.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 64),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 48,
                                        color: AppColors.textSecondary.withValues(alpha: 0.4),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No bookings yet',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF323233),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Your upcoming bookings will appear here.',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              ..._bookings.map((b) => Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: _buildBookingCard(_bookingToCardData(b)),
                              )),
                            _buildPromoCard(),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          color: AppColors.surface.withValues(alpha: 0.7),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 16),
                        Text('My Bookings', style: GoogleFonts.plusJakartaSans(
                          fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.45,
                        )),
                      ],
                    ),
                    const Icon(Icons.notifications_none_rounded, size: 20, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitch() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        children: [
          _buildTab('Current', 0),
          const SizedBox(width: 8),
          _buildTab('Past', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFFFFF7F6) : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final isRebook = booking['isRebook'] == true;
    final imageSource = booking['image'] as String;

    return Opacity(
      opacity: (booking['opacity'] as double),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 20, offset: Offset(0, 4))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: SizedBox(
                width: 80, height: 80,
                child: imageSource.startsWith('http')
                    ? Image.network(imageSource, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                      )
                    : Image.asset(
                        imageSource.isNotEmpty ? imageSource : 'assets/images/booking_floral.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(booking['name'] as String, style: GoogleFonts.plusJakartaSans(
                          fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233), height: 1.5,
                        )),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(booking['statusColor'] as int),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          (booking['status'] as String).toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 10, fontWeight: FontWeight.w700,
                            color: Color(booking['statusTextColor'] as int), letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(booking['service'] as String, style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
                  )),
                  const SizedBox(height: 12),
                  // Date + price
                  Row(
                    children: [
                      SvgPicture.asset('assets/icons/calendar_small.svg', width: 11, height: 12),
                      const SizedBox(width: 6),
                      Text(booking['date'] as String, style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
                      )),
                      const SizedBox(width: 16),
                      Text(booking['price'] as String, style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.3,
                      )),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Actions
                  if (booking['hasChat'] == true)
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE9E8E7),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text('View Details', textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset('assets/icons/chat_bubble.svg', width: 20, height: 20),
                        ),
                      ],
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9E8E7),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        isRebook ? 'Rebook Service' : 'View Details',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5DC),
        borderRadius: BorderRadius.circular(48),
      ),
      child: Stack(
        children: [
          // Blur decoration
          Positioned(
            bottom: -32, right: -32,
            child: Container(
              width: 192, height: 192,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Rotated icon
          Positioned(
            right: -28, top: 0, bottom: 0,
            child: Transform.rotate(
              angle: 0.21, // ~12 degrees
              child: Opacity(
                opacity: 0.15,
                child: SvgPicture.asset('assets/icons/concierge_icon.svg', width: 107, height: 96),
              ),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Need a last-\nminute\nadjustment?',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF5C5D4A), height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  'Connect with our 24/7\nconcierge for any\nbooking modifications.',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w400,
                    color: const Color(0xFF5C5D4A).withValues(alpha: 0.8), height: 1.43,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10), spreadRadius: -3),
                  ],
                ),
                child: Text(
                  'Chat with\nConcierge',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6), height: 1.43,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
