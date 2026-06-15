import 'package:flutter/material.dart';
import '../../features/splash/view/splash_screen.dart';
import '../../features/onboarding/view/onboarding_screen.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/otp_verification_screen.dart';
import '../../features/auth/view/register_screen.dart';
import '../../features/auth/view/forgot_password_screen.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/category/view/category_screen.dart';
import '../../features/vendor/view/vendor_profile_screen.dart';
import '../../features/booking/view/book_service_screen.dart';
import '../../features/booking/view/confirm_booking_screen.dart';
import '../../features/booking/view/payment_method_screen.dart';
import '../../features/booking/view/payment_success_screen.dart';
import '../../features/chat/view/messages_inbox_screen.dart';
import '../../features/chat/view/chat_screen.dart';
import '../../features/bookings/view/my_bookings_screen.dart';
import '../../features/bookings/view/booking_detail_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/profile/view/edit_profile_screen.dart';
import '../../features/profile/view/notification_preferences_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otpVerification = '/otp-verification';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String category = '/category';
  static const String vendorProfile = '/vendor-profile';
  static const String bookService = '/book-service';
  static const String confirmBooking = '/confirm-booking';
  static const String paymentMethod = '/payment-method';
  static const String paymentSuccess = '/payment-success';
  static const String messagesInbox = '/messages';
  static const String chat = '/chat';
  static const String myBookings = '/my-bookings';
  static const String bookingDetail = '/booking-detail';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String notificationPreferences = '/notification-preferences';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fadeRoute(const SplashScreen());
      case onboarding:
        return _fadeRoute(const OnboardingScreen());
      case login:
        return _fadeRoute(const LoginScreen());
      case otpVerification:
        final args = settings.arguments as Map<String, dynamic>;
        return _slideRoute(OtpVerificationScreen(
          phone: args['phone'],
          countryCode: args['countryCode'],
        ));
      case register:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(RegisterScreen(
          phone: args?['phone'],
          countryCode: args?['countryCode'],
        ));
      case forgotPassword:
        return _slideRoute(const ForgotPasswordScreen());
      case home:
        return _fadeRoute(const HomeScreen());
      case category:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(CategoryScreen(
          categoryName: args?['name'] ?? 'Category',
        ));
      case vendorProfile:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(VendorProfileScreen(
          vendorId: args?['id'] ?? '',
        ));
      case bookService:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(BookServiceScreen(
          vendorId: args?['vendor_id'] ?? '',
          serviceId: args?['service_id'] ?? '',
          vendorName: args?['vendor_name'],
          serviceName: args?['service_name'],
        ));
      case confirmBooking:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _slideRoute(ConfirmBookingScreen(bookingData: args));
      case paymentMethod:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _slideRoute(PaymentMethodScreen(bookingData: args));
      case paymentSuccess:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _fadeRoute(PaymentSuccessScreen(bookingResult: args));
      case messagesInbox:
        return _slideRoute(const MessagesInboxScreen());
      case chat:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(ChatScreen(
          vendorName: args?['name'] ?? 'Vendor',
          vendorImage: args?['image'] ?? '',
        ));
      case myBookings:
        return _slideRoute(const MyBookingsScreen());
      case bookingDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _slideRoute(BookingDetailScreen(
          bookingId: args?['id']?.toString() ?? '',
        ));
      case profile:
        return _slideRoute(const ProfileScreen());
      case editProfile:
        return _slideRoute(const EditProfileScreen());
      case notificationPreferences:
        return _slideRoute(const NotificationPreferencesScreen());
      default:
        return _fadeRoute(const SplashScreen());
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
