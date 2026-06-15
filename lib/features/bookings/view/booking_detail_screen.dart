import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';

class BookingDetailScreen extends StatefulWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  bool _isLoading = true;
  bool _isCancelling = false;
  Map<String, dynamic>? _booking;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchBookingDetail();
  }

  Future<void> _fetchBookingDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.get('bookings/${widget.bookingId}');

      if (!mounted) return;

      if (response['status'] == true || response['data'] != null) {
        setState(() {
          _booking = response['data'] ?? response;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load booking details.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'An error occurred: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelBooking() async {
    if (_isCancelling) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking? This action cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No, Keep It'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);

    try {
      final response = await ApiService.post('bookings/${widget.bookingId}/cancel', {});

      if (!mounted) return;

      if (response['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Booking cancelled successfully.'),
            backgroundColor: const Color(0xFF4E5F3E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.of(context).pop(true); // Return true to indicate cancellation
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to cancel booking.'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: ${e.toString()}'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  // Helper to safely read from the booking map
  String _val(String key, [String fallback = '']) => _booking?[key]?.toString() ?? fallback;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            _buildHeaderWidget(context),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: _fetchBookingDetail,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text('Retry', style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white,
                        )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildHeaderWidget(context),
          ],
        ),
      );
    }

    final status = _val('status', 'confirmed').toUpperCase();
    final serviceName = _val('service_name', 'Service');
    final vendorName = _val('vendor_name', 'Vendor');
    final bookingDate = _val('date_display', _val('booking_date'));
    final startTime = _val('start_time', '');
    final endTime = _val('end_time', '');
    final timeDisplay = endTime.isNotEmpty ? '$startTime \u2014 $endTime' : startTime;
    final location = _val('location', 'To be confirmed');
    final duration = _val('duration', '');
    final notes = _val('notes', '');
    final serviceFee = _val('service_fee', '0');
    final platformFee = _val('platform_fee', '0');
    final totalAmount = _val('total_amount', '0');
    final paymentStatus = _val('payment_status', 'pending').toUpperCase();
    final isCancelled = status == 'CANCELLED';

    Color statusColor;
    Color statusTextColor;
    if (isCancelled) {
      statusColor = const Color(0xFFFFE0E0);
      statusTextColor = const Color(0xFFB71C1C);
    } else {
      statusColor = const Color(0xFFE3F8CC);
      statusTextColor = const Color(0xFF4E5F3E);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 96, 24, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status + title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor, borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(status, style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w700, color: statusTextColor, letterSpacing: 0.55,
                  )),
                ),
                const SizedBox(height: 12),
                Text(serviceName, style: GoogleFonts.plusJakartaSans(
                  fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF323233), letterSpacing: -0.7, height: 1.2,
                )),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.storefront_outlined, size: 14, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(vendorName, style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary,
                  )),
                ]),
                const SizedBox(height: 32),
                // Vendor card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(48),
                    boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 20, offset: Offset(0, 4))],
                  ),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: SizedBox(width: 64, height: 64,
                        child: Image.asset('assets/images/booking_floral.png', fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(vendorName, style: GoogleFonts.plusJakartaSans(
                          fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                        )),
                        Row(children: [
                          const Icon(Icons.star_rounded, size: 12, color: Color(0xFFF5C518)),
                          const SizedBox(width: 4),
                          Text(_val('vendor_rating', '4.9'), style: GoogleFonts.inter(
                            fontSize: 12, color: AppColors.textSecondary,
                          )),
                        ]),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight, shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.primaryDark),
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                // Schedule
                _buildInfoCard('Schedule', [
                  _buildInfoRow(Icons.calendar_today_rounded, 'DATE', bookingDate),
                  const SizedBox(height: 20),
                  _buildInfoRow(Icons.access_time_rounded, 'TIME', timeDisplay),
                  const SizedBox(height: 20),
                  _buildInfoRow(Icons.location_on_outlined, 'LOCATION', location),
                ]),
                const SizedBox(height: 24),
                // Service details
                _buildInfoCard('Service Details', [
                  _buildDetailRow('Package', serviceName),
                  if (duration.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildDetailRow('Duration', duration),
                  ],
                ]),
                const SizedBox(height: 24),
                // Payment
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(48),
                    boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PAYMENT DETAILS', style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
                      )),
                      const SizedBox(height: 20),
                      _buildDetailRow('Service Fee', '\$$serviceFee'),
                      const SizedBox(height: 12),
                      _buildDetailRow('Platform Fee', '\$$platformFee'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1, color: Color(0x1AB2B2B1)),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Total Paid', style: GoogleFonts.inter(
                              fontSize: 12, color: AppColors.textSecondary,
                            )),
                            Text('\$$totalAmount', style: GoogleFonts.plusJakartaSans(
                              fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: -0.6,
                            )),
                          ]),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: paymentStatus == 'PAID' ? const Color(0xFFE3F8CC) : const Color(0xFFFFF3CD),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(paymentStatus, style: GoogleFonts.inter(
                              fontSize: 10, fontWeight: FontWeight.w700,
                              color: paymentStatus == 'PAID' ? const Color(0xFF4E5F3E) : const Color(0xFF856404),
                              letterSpacing: 1,
                            )),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  // Your notes
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('YOUR NOTES', style: GoogleFonts.inter(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
                        )),
                        const SizedBox(height: 12),
                        Text(
                          '"$notes"',
                          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary, height: 1.625, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Header
          _buildHeaderWidget(context),
          // Bottom actions (hide if cancelled)
          if (!isCancelled) _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildHeaderWidget(BuildContext context) {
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
                    Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Text('Booking Details', style: GoogleFonts.plusJakartaSans(
                        fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: -0.45,
                      )),
                    ]),
                    const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white.withValues(alpha: 0.85),
            child: SafeArea(
              top: false,
              child: Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _isCancelling ? null : _cancelBooking,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Center(child: _isCancelling
                          ? const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF323233)),
                            )
                          : Text('Cancel Booking', style: GoogleFonts.inter(
                              fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                            )),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF7B5556), Color(0xFF6E4A4A)]),
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 25, offset: const Offset(0, 20), spreadRadius: -5)],
                    ),
                    child: Center(child: Text('Reschedule', style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFFFFF7F6),
                    ))),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F3), borderRadius: BorderRadius.circular(48),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 1.2,
          )),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: const Color(0xFFE8E3E0), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textTertiary, letterSpacing: 0.5)),
          Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF323233))),
        ]),
      ),
    ]);
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
        Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF323233))),
      ],
    );
  }
}
