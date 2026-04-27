import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jets_of_america/services/core/endpoint.dart';
import 'package:jets_of_america/views/authenticaionPages/forget_password/verify_code_screen.dart';

import 'package:get_storage/get_storage.dart';

class SignupController extends GetxController {
  final storage = GetStorage();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  RxBool isLoading = false.obs;
  RxBool isPasswordVisible = false.obs;
  RxBool isChecked = false.obs;
  RxString selectedCountryCode = '+1'.obs;
  RxString selectedCountryName = 'United States'.obs;

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.toggle();
  }

  void toggleCheckbox() {
    isChecked.toggle();
  }

  void setCountryCode(String code, String countryName) {
    selectedCountryCode.value = code;
    selectedCountryName.value = countryName;
  }

  bool validateInputs() {
    if (name.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your full name',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (email.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your email',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (phone.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your phone number',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your password',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (confirmPassword.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please confirm your password',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.text != confirmPassword.text) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!isChecked.value) {
      Get.snackbar(
        'Error',
        'Please agree to Terms & Conditions',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  Future<void> registerUser() async {
    if (!validateInputs()) return;

    isLoading.value = true;

    try {
      final String fullPhone = selectedCountryCode.value + phone.text.trim();
      String countryCode = _getCountryCodeFromName(selectedCountryName.value);

      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.register}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.text.trim(),
          'full_name': name.text.trim(),
          'phone': fullPhone,
          'country_code': countryCode,
          'password': password.text.trim(),
          'confirm_password': confirmPassword.text.trim(),
        }),
      );

      if (response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);

        // Save user ID if available in registration response
        if (jsonResponse['user'] != null &&
            jsonResponse['user']['id'] != null) {
          storage.write('user_id', jsonResponse['user']['id']);
        } else if (jsonResponse['id'] != null) {
          storage.write('user_id', jsonResponse['id']);
        }

        final userEmail = email.text.trim();
        clearFields();

        Get.snackbar(
          'Success',
          jsonResponse['message'] ?? 'User registered successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        await Future.delayed(const Duration(seconds: 2));
        Get.to(() => const VerifyCodeScreen(), arguments: userEmail);
      } else if (response.statusCode == 400) {
        final errorResponse = jsonDecode(response.body);

        String errorMessage = 'Registration failed';
        bool isAlreadyRegisteredButInactive = false;

        if (errorResponse is Map) {
          // Check if error is specifically about already registered but inactive user
          // You might need to adjust this check based on your API's exact error message
          errorMessage = errorResponse.entries
              .map((e) => '${e.value}')
              .join('\n');

          if (errorMessage.toLowerCase().contains("already") &&
              errorMessage.toLowerCase().contains("inactive")) {
            isAlreadyRegisteredButInactive = true;
          }
        }

        if (isAlreadyRegisteredButInactive) {
          final userEmail = email.text.trim();
          clearFields();

          // Trigger resend code
          await resendOtp(userEmail);

          await Future.delayed(const Duration(seconds: 1));
          Get.to(() => const VerifyCodeScreen(), arguments: userEmail);
        } else {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
        }
      } else {
        Get.snackbar(
          'Error',
          'Something went wrong. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Network error: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      print('Registration Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> activateAccount(String email, String code) async {
    if (email.isEmpty || email == "user@email.com") {
      Get.snackbar(
        'Error',
        'Email is missing. Please try registering again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.activate}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code}),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // Save user ID if available in activation response
        if (jsonResponse['user'] != null &&
            jsonResponse['user']['id'] != null) {
          storage.write('user_id', jsonResponse['user']['id']);
        } else if (jsonResponse['id'] != null) {
          storage.write('user_id', jsonResponse['id']);
        }

        Get.snackbar(
          'Success',
          jsonResponse['message'] ?? 'Account activated successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        await Future.delayed(const Duration(seconds: 2));
        Get.offAllNamed('/loginScreen');
      } else {
        final errorResponse = jsonDecode(response.body);
        String errorMessage = 'Activation failed';
        if (errorResponse is Map && errorResponse.containsKey('message')) {
          errorMessage = errorResponse['message'];
        } else if (errorResponse is Map) {
          errorMessage = errorResponse.values.join('\n');
        }

        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Network error: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp(String email) async {
    // Note: If you don't have a separate resend API, we could potentially call register again
    // but usually there's a specific endpoint for resending OTP.
    // Based on user request, I'll assume it's /accounts/auth/api/resend/ or similar.
    // However, the user said "he try to signup with the same email, he will be redirect".

    isLoading.value = true;
    try {
      // If there is no specific resend endpoint, you might need to build one or use registration again.
      // Re-using registration payload for resend if necessary, or a dedicated resend endpoint:
      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.activate}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          'Success',
          'Verification code sent again to $email',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to resend code. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Network error: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void clearFields() {
    name.clear();
    email.clear();
    phone.clear();
    password.clear();
    confirmPassword.clear();
  }

  String _getCountryCodeFromName(String countryName) {
    final countryCodeMap = {
      'United States': 'US',
      'United Kingdom': 'GB',
      'Canada': 'CA',
      'India': 'IN',
      'Australia': 'AU',
      'Germany': 'DE',
      'France': 'FR',
      'Japan': 'JP',
      'China': 'CN',
      'Brazil': 'BR',
      'Bangladesh': 'BD',
      'Egypt': 'EG',
      'South Africa': 'ZA',
    };
    return countryCodeMap[countryName] ?? 'US';
  }
}
