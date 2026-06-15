import 'package:mila_celebrations/services/api_service.dart';

Future<Map<String, dynamic>> sendWhatsAppOTP({
  required String phone,
  required String countryCode,
}) async {
  return ApiService.post('whatsapp/send-otp', {
    'phone': phone,
    'country_code': countryCode,
  });
}

Future<Map<String, dynamic>> verifyWhatsAppOTP({
  required String phone,
  required String countryCode,
  required String otp,
}) async {
  return ApiService.post('whatsapp/verify-otp', {
    'phone': phone,
    'country_code': countryCode,
    'otp': otp,
  });
}

Future<Map<String, dynamic>> resendWhatsAppOTP({
  required String phone,
  required String countryCode,
}) async {
  return ApiService.post('whatsapp/resend-otp', {
    'phone': phone,
    'country_code': countryCode,
  });
}

Future<Map<String, dynamic>> loginUser(Map<String, dynamic> request) async {
  return ApiService.post('login', request);
}

Future<Map<String, dynamic>> registerUser(Map<String, dynamic> request) async {
  return ApiService.post('register', request);
}

Future<Map<String, dynamic>> forgotPassword(Map<String, dynamic> request) async {
  return ApiService.post('forgot-password', request);
}
