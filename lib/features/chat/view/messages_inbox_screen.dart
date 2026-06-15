import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';
import 'package:mila_celebrations/services/api_service.dart';

class MessagesInboxScreen extends StatefulWidget {
  const MessagesInboxScreen({super.key});

  @override
  State<MessagesInboxScreen> createState() => _MessagesInboxScreenState();
}

class _MessagesInboxScreenState extends State<MessagesInboxScreen> {
  int _selectedFilter = 0;
  final _filters = ['All Chats', 'Unread', 'Vendors', 'Starred'];

  bool _isLoading = true;
  List<dynamic> _threads = [];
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
      final response = await ApiService.get('chats');
      if (!mounted) return;
      if (response['status'] == true) {
        setState(() {
          _threads = response['data'] is List ? response['data'] : [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = response['message'] ?? 'Failed to load messages';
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

  Map<String, dynamic> _threadToDisplayData(dynamic thread) {
    final name = thread['name']?.toString() ?? thread['vendor_name']?.toString() ?? 'Unknown';
    final message = thread['last_message']?.toString() ?? thread['message']?.toString() ?? '';
    final time = thread['time']?.toString() ?? thread['last_message_time']?.toString() ?? '';
    final image = thread['image']?.toString() ?? thread['vendor_image']?.toString() ?? '';
    final initials = thread['initials']?.toString() ?? (name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase());
    final unread = thread['unread'] == true || (thread['unread_count'] != null && thread['unread_count'] > 0);
    final online = thread['online'] == true || thread['is_online'] == true;

    return {
      'name': name,
      'message': message,
      'time': time,
      'image': image,
      'initials': initials,
      'unread': unread,
      'online': online,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header
          _buildHeader(),
          // Content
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
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                          children: [
                            _buildSearchBar(),
                            const SizedBox(height: 24),
                            _buildFilterChips(),
                            const SizedBox(height: 32),
                            if (_threads.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 64),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 48,
                                        color: AppColors.textSecondary.withValues(alpha: 0.4),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No conversations yet',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF323233),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Start chatting with vendors to see your messages here.',
                                        textAlign: TextAlign.center,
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
                            else ...[
                              ..._threads.map((t) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildThreadItem(_threadToDisplayData(t)),
                              )),
                              const SizedBox(height: 16),
                              Center(
                                child: Text(
                                  'END OF CONVERSATIONS',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14, fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary.withValues(alpha: 0.4), letterSpacing: 0.35,
                                  ),
                                ),
                              ),
                            ],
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
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: AppColors.background.withValues(alpha: 0.7),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.asset('assets/icons/hamburger_menu.svg', width: 18, height: 12),
                  ),
                  Text('Messages', style: GoogleFonts.inter(
                    fontSize: 20, fontWeight: FontWeight.w600, color: const Color(0xFF4C0519), letterSpacing: -0.5,
                  )),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryLight, width: 2),
                    ),
                    child: ClipOval(
                      child: Image.asset('assets/images/user_profile.png', fit: BoxFit.cover,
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
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFE9E8E7), borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          SvgPicture.asset('assets/icons/search.svg', width: 18, height: 18),
          const SizedBox(width: 14),
          Expanded(
            child: Text('Search conversations...', style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
            )),
          ),
        ],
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE3F8CC) : const Color(0xFFF5F3F3),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                _filters[index],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF4E5F3E) : AppColors.textSecondary,
                  letterSpacing: 0.35,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildThreadItem(Map<String, dynamic> thread) {
    final isUnread = thread['unread'] as bool;
    final hasOnline = thread['online'] as bool;
    final imageSource = thread['image'] as String;
    final hasImage = imageSource.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(isUnread ? 17 : 16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : const Color(0xFFF5F3F3),
        borderRadius: BorderRadius.circular(48),
        boxShadow: isUnread ? const [
          BoxShadow(color: Color(0x05000000), blurRadius: 20, offset: Offset(0, 4)),
        ] : null,
      ),
      child: Row(
        children: [
          // Avatar
          Stack(
            clipBehavior: Clip.none,
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: SizedBox(
                    width: 64, height: 64,
                    child: imageSource.startsWith('http')
                        ? Image.network(imageSource, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                          )
                        : Image.asset(imageSource, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceVariant),
                          ),
                  ),
                )
              else
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Center(
                    child: Text(
                      thread['initials'] as String? ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              if (hasOnline)
                Positioned(
                  top: -4, right: -4,
                  child: Container(
                    width: 16, height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFF536443),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        thread['name'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF323233),
                        ),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      thread['time'] as String,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.inter(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        color: isUnread ? const Color(0xFF536443) : AppColors.textSecondary,
                        letterSpacing: 1, height: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  thread['message'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                    color: isUnread ? const Color(0xFF323233) : AppColors.textSecondary,
                  ),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
