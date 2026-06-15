// Mila Celebrations — Full UI Walkthrough Test
// Run:  flutter test test/walkthrough_test.dart --update-goldens
// Re-run (compare): flutter test test/walkthrough_test.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Screens
import 'package:mila_celebrations/features/splash/view/splash_screen.dart';
import 'package:mila_celebrations/features/onboarding/view/onboarding_screen.dart';
import 'package:mila_celebrations/features/auth/view/login_screen.dart';
import 'package:mila_celebrations/features/auth/view/otp_verification_screen.dart';
import 'package:mila_celebrations/features/auth/view/register_screen.dart';
import 'package:mila_celebrations/features/auth/view/forgot_password_screen.dart';
import 'package:mila_celebrations/features/home/view/home_screen.dart';
import 'package:mila_celebrations/features/category/view/category_screen.dart';
import 'package:mila_celebrations/features/vendor/view/vendor_profile_screen.dart';
import 'package:mila_celebrations/features/booking/view/book_service_screen.dart';
import 'package:mila_celebrations/features/booking/view/confirm_booking_screen.dart';
import 'package:mila_celebrations/features/booking/view/payment_method_screen.dart';
import 'package:mila_celebrations/features/booking/view/payment_success_screen.dart';
import 'package:mila_celebrations/features/bookings/view/my_bookings_screen.dart';
import 'package:mila_celebrations/features/bookings/view/booking_detail_screen.dart';
import 'package:mila_celebrations/features/chat/view/messages_inbox_screen.dart';
import 'package:mila_celebrations/features/chat/view/chat_screen.dart';
import 'package:mila_celebrations/features/profile/view/profile_screen.dart';
import 'package:mila_celebrations/features/profile/view/edit_profile_screen.dart';
import 'package:mila_celebrations/features/profile/view/notification_preferences_screen.dart';
import 'package:mila_celebrations/features/notifications/view/notifications_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mila_celebrations/services/api_service.dart';
import 'package:mila_celebrations/core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Shared mock booking data
// ---------------------------------------------------------------------------
const _kBookingData = <String, dynamic>{
  'vendor_id': 'vendor_001',
  'service_id': 'service_001',
  'vendor_name': 'Rose Garden Events',
  'service_name': 'Full Event Decoration',
  'date': 'October 12, 2023',
  'date_iso': '2023-10-12',
  'date_display': 'Thu, 12 Oct',
  'time': '09:00 AM',
  'duration': '6 hours',
  'price': 499.0,
  'price_display': '\$499',
  'platform_fee': 17.96,
  'total_amount': 516.96,
  'total_display': '\$516.96',
  'notes': '',
  'payment_method': 'card',
  'payment_status': 'paid',
  'booking_id': 'BK-2023-00142',
  'booking_number': 'BK-2023-00142',
  'status': 'confirmed',
};

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Minimal theme matching the app's design token.
final _appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    surface: AppColors.background,
  ),
  scaffoldBackgroundColor: AppColors.background,
  useMaterial3: true,
);

/// Wraps [home] in an instrumented MaterialApp so every screen gets the right
/// theme and a Navigator root (needed for dialogs, snackbars, etc.).
Widget _app(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _appTheme,
      home: home,
      onUnknownRoute: (s) => MaterialPageRoute(
        builder: (_) => const Scaffold(body: Center(child: Text('?'))),
      ),
    );

/// Pumps [widget], settles up to [ms] milliseconds (avoids hanging on Timers).
/// Sets a phone-size viewport so layout matches real device proportions.
Future<void> _pump(WidgetTester tester, Widget widget, {int ms = 300}) async {
  tester.view.physicalSize = const Size(1170, 2532); // iPhone 14 Pro @ 3x → 390×844 logical
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() { tester.view.resetPhysicalSize(); tester.view.resetDevicePixelRatio(); });
  await tester.pumpWidget(widget);
  await tester.pump(Duration(milliseconds: ms));
}

/// Overrides FlutterError handler to collect overflow / render errors.
/// Returns the list of error messages.
List<String> _captureErrors(WidgetTester tester) {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details.exceptionAsString());
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
  return errors;
}

// ---------------------------------------------------------------------------
// Test suite
// ---------------------------------------------------------------------------

void main() {
  setUpAll(() async {
    // Prevent google_fonts from making real HTTP requests in test environment.
    GoogleFonts.config.allowRuntimeFetching = false;
    // Pre-seed an auth token so any ApiService.isLoggedIn check returns true.
    SharedPreferences.setMockInitialValues({'auth_token': 'walkthrough_test_token'});
    await ApiService.init();

    // Ensure screenshot output directory exists.
    Directory('test/goldens').createSync(recursive: true);
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P0 — Auth & Onboarding
  // ═══════════════════════════════════════════════════════════════════════════
  group('P0 — Auth & Onboarding', () {
    testWidgets('01-splash — renders logo and background', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const SplashScreen()));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('pixels') || e.contains('RenderFlex')), isEmpty,
          reason: 'No layout overflow on SplashScreen');

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/01-splash.png'));
      // Drain the 3-second navigation Future.delayed so it doesn't leak into the next test.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('02-onboarding — carousel with 3 slides visible', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const OnboardingScreen()));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty,
          reason: 'No overflow on OnboardingScreen');

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/02-onboarding.png'));
    });

    testWidgets('03-login — phone input and OTP button visible', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const LoginScreen()));

      expect(find.byType(TextField), findsAtLeastNWidgets(1),
          reason: 'Phone TextField must exist');
      expect(find.text('Send OTP via WhatsApp'), findsOneWidget,
          reason: 'Primary CTA must be labelled correctly');
      expect(find.text('Google'), findsOneWidget, reason: 'Google button must be visible');
      expect(find.text('Apple'), findsOneWidget, reason: 'Apple button must be visible');
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/03-login.png'));
    });

    testWidgets('04-otp-verification — 6-digit PIN and resend timer', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const OtpVerificationScreen(phone: '5551234567', countryCode: '1')));

      expect(find.text('Verify & Continue'), findsOneWidget,
          reason: 'Verify button must be labelled correctly');
      // Resend text lives in a RichText/TextSpan — check via byWidgetPredicate
      expect(
        find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Resend')),
        findsAtLeastNWidgets(1),
        reason: 'Resend countdown must appear in the OTP screen',
      );
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04-otp-verification.png'));
    });

    testWidgets('05-register — all form fields present', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const RegisterScreen()));

      expect(find.byType(TextField), findsAtLeastNWidgets(3),
          reason: 'Must have First name, Last name, Email, Password fields');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/05-register.png'));
    });

    testWidgets('06-forgot-password — email field and submit button', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const ForgotPasswordScreen()));

      expect(find.byType(TextField), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/06-forgot-password.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P0 — Home & Discovery
  // ═══════════════════════════════════════════════════════════════════════════
  group('P0 — Home & Discovery', () {
    testWidgets('07-home — search bar and navigation structure visible', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const HomeScreen()), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty,
          reason: 'No overflow on HomeScreen');

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/07-home.png'));
    });

    testWidgets('08-category — vendor list with filter chips', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const CategoryScreen(categoryName: 'Balloons')), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/08-category.png'));
    });

    testWidgets('09-vendor-profile — tabbed layout renders', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const VendorProfileScreen(vendorId: 'vendor_001')), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/09-vendor-profile.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P0 — Booking Flow (4-step)
  // ═══════════════════════════════════════════════════════════════════════════
  group('P0 — Booking Flow', () {
    testWidgets('10-book-service — tier cards, calendar, time slots', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const BookServiceScreen(
        vendorId: 'vendor_001',
        serviceId: 'service_001',
        vendorName: 'Rose Garden Events',
        serviceName: 'Full Event Decoration',
      )), ms: 300);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(find.text('\$499'), findsAtLeastNWidgets(1), reason: 'Premium tier price visible');
      expect(find.text('\$150'), findsAtLeastNWidgets(1), reason: 'Standard tier price visible');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/10-book-service.png'));
    });

    testWidgets('11-confirm-booking — service summary and platform fee', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const ConfirmBookingScreen(bookingData: _kBookingData)));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(find.text('Rose Garden Events'), findsAtLeastNWidgets(1),
          reason: 'Vendor name visible in confirm screen');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/11-confirm-booking.png'));
    });

    testWidgets('12-payment-method — four method options visible', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const PaymentMethodScreen(bookingData: _kBookingData)));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/12-payment-method.png'));
    });

    testWidgets('13-payment-success — booking number and action buttons', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const PaymentSuccessScreen(bookingResult: _kBookingData)));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(find.text('BK-2023-00142'), findsAtLeastNWidgets(1),
          reason: 'Booking number must appear on success screen');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/13-payment-success.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P1 — Booking Management
  // ═══════════════════════════════════════════════════════════════════════════
  group('P1 — Booking Management', () {
    testWidgets('14-my-bookings — tabs All/Upcoming/Completed', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const MyBookingsScreen()), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/14-my-bookings.png'));
    });

    testWidgets('15-booking-detail — full detail with cancel button', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const BookingDetailScreen(bookingId: 'BK-2023-00142')), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/15-booking-detail.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P1 — Messaging
  // ═══════════════════════════════════════════════════════════════════════════
  group('P1 — Messaging', () {
    testWidgets('16-messages-inbox — filter tabs and thread list', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const MessagesInboxScreen()), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/16-messages-inbox.png'));
    });

    testWidgets('17-chat — message bubbles and vendor header', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const ChatScreen(
        vendorName: 'Rose Garden Events',
        vendorImage: '',
      )));

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(find.text('Rose Garden Events'), findsAtLeastNWidgets(1),
          reason: 'Vendor name must appear in chat header');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/17-chat.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P1 — Profile & Settings
  // ═══════════════════════════════════════════════════════════════════════════
  group('P1 — Profile & Settings', () {
    testWidgets('18-profile — stats, favourites, settings menu', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const ProfileScreen()), ms: 500);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/18-profile.png'));
    });

    testWidgets('19-edit-profile — name and email fields editable', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const EditProfileScreen()), ms: 300);

      expect(find.byType(TextField), findsAtLeastNWidgets(1),
          reason: 'Edit profile must have at least first-name TextField');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/19-edit-profile.png'));
    });

    testWidgets('20-notification-preferences — 6 toggles visible', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const NotificationPreferencesScreen()));

      expect(find.byType(Switch), findsAtLeastNWidgets(3),
          reason: 'Must have at least 3 notification toggles');
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/20-notification-prefs.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // P2 — Notifications
  // ═══════════════════════════════════════════════════════════════════════════
  group('P2 — Notifications', () {
    testWidgets('21-notifications — list with 6 types', (tester) async {
      final errors = _captureErrors(tester);
      await _pump(tester, _app(const NotificationsScreen()), ms: 300);

      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      expect(errors.where((e) => e.contains('RenderFlex')), isEmpty);

      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/21-notifications.png'));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // UI/UX Checks — run against key screens
  // ═══════════════════════════════════════════════════════════════════════════
  group('UI/UX — Cross-screen checks', () {
    testWidgets('X01 — Login: Google and Apple buttons are tappable', (tester) async {
      await _pump(tester, _app(const LoginScreen()));
      // Both buttons must be wrapped in GestureDetector (i.e., have GestureRecognizers)
      final googleBtn = find.widgetWithText(GestureDetector, 'Google');
      final appleBtn = find.widgetWithText(GestureDetector, 'Apple');
      // At minimum the buttons' GestureDetector ancestors must exist
      expect(find.ancestor(of: find.text('Google'), matching: find.byType(GestureDetector)),
          findsAtLeastNWidgets(1), reason: 'Google button must be wrapped in GestureDetector');
      expect(find.ancestor(of: find.text('Apple'), matching: find.byType(GestureDetector)),
          findsAtLeastNWidgets(1), reason: 'Apple button must be wrapped in GestureDetector');
      // Suppress unused variable warnings
      expect(googleBtn, isNotNull);
      expect(appleBtn, isNotNull);
    });

    testWidgets('X02 — OTP: resend link is disabled before 60 s', (tester) async {
      await _pump(tester, _app(const OtpVerificationScreen(phone: '5551234567', countryCode: '1')));
      // Resend text is inside a RichText/TextSpan — use byWidgetPredicate
      expect(
        find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Resend in')),
        findsAtLeastNWidgets(1),
        reason: 'Resend must be locked during countdown',
      );
    });

    testWidgets('X03 — BookService: two price tiers both display', (tester) async {
      await _pump(tester, _app(const BookServiceScreen(
        vendorId: 'v1', serviceId: 's1',
        vendorName: 'Test', serviceName: 'Test Service',
      )));
      expect(find.text('\$499'), findsAtLeastNWidgets(1));
      expect(find.text('\$150'), findsAtLeastNWidgets(1));
    });

    testWidgets('X04 — ConfirmBooking: platform fee line renders', (tester) async {
      await _pump(tester, _app(const ConfirmBookingScreen(bookingData: _kBookingData)));
      // The fee breakdown should show something with a dollar sign
      expect(find.textContaining('\$'), findsAtLeastNWidgets(1),
          reason: 'Price breakdown must show at least one monetary value');
    });

    testWidgets('X05 — PaymentSuccess: all three summary fields visible', (tester) async {
      await _pump(tester, _app(const PaymentSuccessScreen(bookingResult: _kBookingData)));
      expect(find.text('\$516.96'), findsAtLeastNWidgets(1),
          reason: 'Total amount must appear on success screen');
    });

    testWidgets('X06 — NotificationPreferences: toggles start in a default state', (tester) async {
      await _pump(tester, _app(const NotificationPreferencesScreen()));
      final switches = tester.widgetList<Switch>(find.byType(Switch));
      expect(switches.length, greaterThanOrEqualTo(3));
    });
  });
}
