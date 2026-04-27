import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jets_of_america/services/core/endpoint.dart';

class ForgotController extends GetxController {
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  // Top-level function for compute
  Map<String, dynamic> parseOtpResponse(dynamic responseBody) {
    return responseBody is Map<String, dynamic> ? responseBody : {};
  }

  var useEmail = true.obs;
  var isLoading = false.obs;

  void toggleMethod() {
    useEmail.value = !useEmail.value;
  }

  // Step 1: Request OTP
  Future<void> requestOtp() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter your email",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.forgotPassword}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // 🔥 Parse in background isolate
        final jsonResponse = await compute(parseOtpResponse, decoded);

        Get.snackbar(
          "Success",
          jsonResponse['success'] ?? "OTP sent successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to verify screen with email argument
        Get.toNamed('/verifyCodeScreen', arguments: email);
      } else {
        final errorResponse = jsonDecode(response.body);
        Get.snackbar(
          "Error",
          errorResponse['message'] ?? "Failed to send OTP",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Network error: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Step 2: Reset Password (using code)
  Future<void> resetPassword(String email, String code) async {
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (password.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter new password",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar(
        "Error",
        "Passwords do not match",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.resetPassword}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code, 'password': password}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        Get.snackbar(
          "Success",
          jsonResponse['success'] ?? "Password reset successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Go back to login
        Get.offAllNamed('/loginScreen');
      } else {
        final errorResponse = jsonDecode(response.body);
        Get.snackbar(
          "Error",
          errorResponse['message'] ?? "Failed to reset password",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Network error: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
