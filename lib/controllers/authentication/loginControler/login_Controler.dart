import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jets_of_america/services/core/endpoint.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:jets_of_america/utils/json_parsers.dart' as parser;

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordVisible = false.obs;
  var isLoading = false.obs; // For Email login
  var isGoogleLoading = false.obs; // For Google login
  var isPhoneLogin = false.obs; // Toggle for Phone login
  var selectedCountryCode = '+880'.obs;
  var selectedCountryName = 'Bangladesh'.obs;
  final phoneController = TextEditingController();

  void toggleLoginMethod() {
    isPhoneLogin.value = !isPhoneLogin.value;
    emailController.clear();
    phoneController.clear();
  }

  void setCountryCode(String code, String countryName) {
    selectedCountryCode.value = code;
    selectedCountryName.value = countryName;
  }

  // Profile data
  var userName = ''.obs;
  var userEmail = ''.obs;
  var userImage = ''.obs;
  var userphone = ''.obs;
  var userId = 0.obs;

  // Storage for the JWT access token
  String accessToken = '';
  final storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    // Load saved token and data on startup
    accessToken = storage.read('accessToken') ?? '';
    userName.value = storage.read('userName') ?? '';
    userEmail.value = storage.read('userEmail') ?? '';
    userImage.value = storage.read('userImage') ?? '';
    userphone.value = storage.read('userphone') ?? '';

    final storedId = storage.read('user_id');
    if (storedId != null) {
      userId.value = storedId is int
          ? storedId
          : int.tryParse(storedId.toString()) ?? 0;
    }
  }

  void togglePassword() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // void login() async {
  //   final email = emailController.text.trim();
  //   final phone = phoneController.text.trim();
  //   final password = passwordController.text.trim();

  //   if (isPhoneLogin.value) {
  //     if (phone.isEmpty || password.isEmpty) {
  //       Get.snackbar(
  //         "Error",
  //         "Phone number and password are required",
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //       return;
  //     }
  //   } else {
  //     if (email.isEmpty || password.isEmpty) {
  //       Get.snackbar(
  //         "Error",
  //         "Email and password are required",
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //       return;
  //     }
  //   }

  //   isLoading.value = true;

  //   try {
  //     final String loginIdentifier = isPhoneLogin.value
  //         ? phoneController.text.trim()
  //         : email;
  //     final String countryCode = _getCountryCodeFromName(
  //       selectedCountryName.value,
  //     );

  //     final Map<String, dynamic> requestBody = {
  //       'email_or_phone': loginIdentifier,
  //       'password': password,
  //     };

  //     if (isPhoneLogin.value) {
  //       requestBody['country_code'] = countryCode;
  //     }

  //     final response = await http.post(
  //       Uri.parse('${Endpoints.baseUrl}${Endpoints.login}'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(requestBody),
  //     );

  //     if (response.statusCode == 200) {
  //       final jsonResponse = jsonDecode(response.body);

  //       // Save the access token for dynamic use in services
  //       accessToken = jsonResponse['access'] ?? '';
  //       storage.write('accessToken', accessToken);

  //       // Save user profile data from the API response
  //       if (jsonResponse['user'] != null) {
  //         final userData = jsonResponse['user'];
  //         userName.value = userData['full_name'] ?? userData['email'] ?? '';
  //         userEmail.value = userData['email'] ?? '';
  //         userImage.value = userData['profile_image'] ?? '';
  //         userphone.value = userData['phone'] ?? '';

  //         final userIdVal = userData['id'];
  //         if (userIdVal != null) {
  //           storage.write('user_id', userIdVal);
  //           userId.value = userIdVal is int
  //               ? userIdVal
  //               : int.tryParse(userIdVal.toString()) ?? 0;
  //         }

  //         storage.write('userName', userName.value);
  //         storage.write('userEmail', userEmail.value);
  //         storage.write('userImage', userImage.value);
  //         storage.write('userphone', userphone.value);
  //       }

  //       debugPrint('Logged in.Access token and profile saved.');

  //       Get.snackbar(
  //         'Success',
  //         jsonResponse['message'] ?? 'Login successful',
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );

  //       await Future.delayed(const Duration(seconds: 1));

  //       // Check if we need to return to the previous screen (e.g. for booking)
  //       if (Get.arguments != null &&
  //           Get.arguments['returnToPrevious'] == true) {
  //         Get.back(result: true);
  //       } else {
  //         Get.offAllNamed('/HomePage');
  //       }
  //     } else {
  //       final errorResponse = jsonDecode(response.body);
  //       String errorMessage = 'Login failed';
  //       if (errorResponse is Map) {
  //         errorMessage =
  //             errorResponse['message'] ??
  //             errorResponse.values.join('\n') ??
  //             'Invalid credentials';
  //       }

  //       Get.snackbar(
  //         'Error',
  //         errorMessage,
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     Get.snackbar(
  //       'Error',
  //       'Network error: ${e.toString()}',
  //       snackPosition: SnackPosition.TOP,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  void login() async {
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();

    // ---------------- VALIDATION ----------------
    if (isPhoneLogin.value) {
      if (phone.isEmpty || password.isEmpty) {
        Get.snackbar(
          "Error",
          "Phone number and password are required",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    } else {
      if (email.isEmpty || password.isEmpty) {
        Get.snackbar(
          "Error",
          "Email and password are required",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    isLoading.value = true;

    try {
      final String loginIdentifier = isPhoneLogin.value ? phone : email;

      final String countryCode = _getCountryCodeFromName(
        selectedCountryName.value,
      );

      final Map<String, dynamic> requestBody = {
        'email_or_phone': loginIdentifier,
        'password': password,
      };

      if (isPhoneLogin.value) {
        requestBody['country_code'] = countryCode;
      }

      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.login}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      // ---------------- SUCCESS ----------------
      // if (response.statusCode == 200) {
      //   final jsonResponse = jsonDecode(response.body);

      //   // Save token
      //   accessToken = jsonResponse['access'] ?? '';
      //   storage.write('accessToken', accessToken);

      //   // Save user data
      //   if (jsonResponse['user'] != null) {
      //     final userData = jsonResponse['user'];

      //     userName.value = userData['full_name'] ?? userData['email'] ?? '';
      //     userEmail.value = userData['email'] ?? '';
      //     userImage.value = userData['profile_image'] ?? '';
      //     userphone.value = userData['phone'] ?? '';

      //     final userIdVal = userData['id'];
      //     if (userIdVal != null) {
      //       storage.write('user_id', userIdVal);
      //       userId.value = userIdVal is int
      //           ? userIdVal
      //           : int.tryParse(userIdVal.toString()) ?? 0;
      //     }

      //     storage.write('userName', userName.value);
      //     storage.write('userEmail', userEmail.value);
      //     storage.write('userImage', userImage.value);
      //     storage.write('userphone', userphone.value);
      //   }

      //   Get.snackbar(
      //     'Success',
      //     jsonResponse['message'] ?? 'Login successful',
      //     snackPosition: SnackPosition.TOP,
      //     backgroundColor: Colors.green,
      //     colorText: Colors.white,
      //   );

      //   await Future.delayed(const Duration(milliseconds: 800));

      //   // 🔥 CLEAR STACK & GO HOME
      //   Get.offAllNamed('/HomePage');
      // }
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // 🔥 Parse in background isolate
        final jsonResponse = await compute(parser.parseJsonResponse, decoded);

        // Save token
        accessToken = jsonResponse['access'] ?? '';
        storage.write('accessToken', accessToken);

        // Save user profile data from the API response
        if (jsonResponse['user'] != null) {
          final userData = jsonResponse['user'];
          userName.value = userData['full_name'] ?? userData['email'] ?? '';
          userEmail.value = userData['email'] ?? '';
          userImage.value = userData['profile_image'] ?? '';
          userphone.value = userData['phone'] ?? '';

          final userIdVal = userData['id'];
          if (userIdVal != null) {
            storage.write('user_id', userIdVal);
            userId.value = userIdVal is int
                ? userIdVal
                : int.tryParse(userIdVal.toString()) ?? 0;
          }

          storage.write('userName', userName.value);
          storage.write('userEmail', userEmail.value);
          storage.write('userImage', userImage.value);
          storage.write('userphone', userphone.value);
        }

        debugPrint('Logged in.Access token and profile saved.');

        Get.snackbar(
          'Success',
          jsonResponse['message'] ?? 'Login successful',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        await Future.delayed(const Duration(milliseconds: 800));

        final bool shouldReturn =
            Get.arguments != null && Get.arguments['returnToPrevious'] == true;
        if (shouldReturn) {
          Get.back(result: true);
        } else {
          Get.offAllNamed('/HomePage');
        }
      }
      // ---------------- ERROR ----------------
      else {
        final errorResponse = jsonDecode(response.body);
        String errorMessage = 'Login failed';

        if (errorResponse is Map) {
          errorMessage =
              errorResponse['message'] ??
              errorResponse.values.join('\n') ??
              'Invalid credentials';
        }

        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
    // ---------------- NETWORK ERROR ----------------
    catch (e) {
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

  // Future<void> loginWithGoogle() async {
  //   isGoogleLoading.value = true;
  //   try {
  //     final GoogleSignInAccount? googleUser = await GoogleSignIn(
  //       serverClientId:
  //           '502014633172-9l86ctdhakt86bnq6qodb2aecabm86vs.apps.googleusercontent.com',
  //     ).signIn();

  //     if (googleUser == null) {
  //       isGoogleLoading.value = false;
  //       return;
  //     }

  //     final GoogleSignInAuthentication googleAuth =
  //         await googleUser.authentication;
  //     final String? idToken = googleAuth.idToken;

  //     if (idToken == null) {
  //       Get.snackbar(
  //         "Error",
  //         "Could not get ID token from Google",
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //       isGoogleLoading.value = false;
  //       return;
  //     }

  //     final response = await http.post(
  //       Uri.parse('${Endpoints.baseUrl}${Endpoints.googleLogin}'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({'id_token': idToken}),
  //     );

  //     if (response.statusCode == 200) {
  //       final jsonResponse = jsonDecode(response.body);

  //       accessToken = jsonResponse['access'] ?? '';
  //       storage.write('accessToken', accessToken);

  //       // Save Google user data
  //       if (jsonResponse['user'] != null) {
  //         final userData = jsonResponse['user'];
  //         userName.value =
  //             userData['full_name'] ?? googleUser.displayName ?? '';
  //         userEmail.value = userData['email'] ?? googleUser.email;
  //         userImage.value =
  //             userData['profile_image'] ?? googleUser.photoUrl ?? '';

  //         final userIdVal = userData['id'];
  //         if (userIdVal != null) {
  //           storage.write('user_id', userIdVal);
  //           userId.value = userIdVal is int
  //               ? userIdVal
  //               : int.tryParse(userIdVal.toString()) ?? 0;
  //         }
  //       } else {
  //         userName.value = googleUser.displayName ?? '';
  //         userEmail.value = googleUser.email;
  //         userImage.value = googleUser.photoUrl ?? '';
  //       }

  //       storage.write('userName', userName.value);
  //       storage.write('userEmail', userEmail.value);
  //       storage.write('userImage', userImage.value);

  //       debugPrint('Google Login Success. Access token saved.');

  //       Get.snackbar(
  //         'Success',
  //         'Logged in with Google',
  //         snackPosition: SnackPosition.TOP,
  //         backgroundColor: Colors.green,
  //         colorText: Colors.white,
  //       );

  //       await Future.delayed(const Duration(seconds: 1));
  //       print("hello");
  //       // Check if we need to return to the previous screen
  //       if (Get.arguments != null &&
  //           Get.arguments['returnToPrevious'] == true) {
  //         print("Hello");
  //         Navigator.pop(Get.context!);
  //       } else {
  //         Get.offAllNamed('/HomePage');
  //       }
  //     } else {
  //       final errorResponse = jsonDecode(response.body);
  //       String errorMessage = 'Google Login failed';
  //       if (errorResponse is Map) {
  //         errorMessage =
  //             errorResponse['message'] ??
  //             errorResponse.values.join('\n') ??
  //             'Authentication failed';
  //       }
  //       Get.snackbar(
  //         "Error",
  //         errorMessage,
  //         backgroundColor: Colors.red,
  //         colorText: Colors.white,
  //       );
  //     }
  //   } catch (e) {
  //     Get.snackbar(
  //       "Error",
  //       "Network error: ${e.toString()}",
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   } finally {
  //     isGoogleLoading.value = false;
  //   }
  // }
  Future<void> loginWithGoogle() async {
    isGoogleLoading.value = true;

    try {
      print("🔵 Starting Google Sign In...");

      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        serverClientId:
            '502014633172-9l86ctdhakt86bnq6qodb2aecabm86vs.apps.googleusercontent.com',
      ).signIn();

      if (googleUser == null) {
        print("❌ User cancelled Google Sign In");
        isGoogleLoading.value = false;
        return;
      }

      print("✅ Google User: ${googleUser.email}");

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print("🔐 AccessToken: ${googleAuth.accessToken}");
      print("🔐 IdToken: ${googleAuth.idToken}");

      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        print("❌ ID TOKEN IS NULL");
        Get.snackbar(
          "Error",
          "Could not get ID token from Google",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      print("📡 Sending token to backend...");

      final response = await http.post(
        Uri.parse('${Endpoints.baseUrl}${Endpoints.googleLogin}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      print("📨 Status Code: ${response.statusCode}");
      print("📨 Raw Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print("✅ Parsed Response: $jsonResponse");

        accessToken = jsonResponse['access'] ?? '';
        storage.write('accessToken', accessToken);

        // Save Google user data
        if (jsonResponse['user'] != null) {
          final userData = jsonResponse['user'];
          userName.value =
              userData['full_name'] ?? googleUser.displayName ?? '';
          userEmail.value = userData['email'] ?? googleUser.email;
          userImage.value =
              userData['profile_image'] ?? googleUser.photoUrl ?? '';

          final userIdVal = userData['id'];
          if (userIdVal != null) {
            storage.write('user_id', userIdVal);
            userId.value = userIdVal is int
                ? userIdVal
                : int.tryParse(userIdVal.toString()) ?? 0;
          }
        } else {
          userName.value = googleUser.displayName ?? '';
          userEmail.value = googleUser.email;
          userImage.value = googleUser.photoUrl ?? '';
        }

        storage.write('userName', userName.value);
        storage.write('userEmail', userEmail.value);
        storage.write('userImage', userImage.value);

        debugPrint('Google Login Success. Access token saved.');

        Get.snackbar(
          'Success',
          'Logged in with Google',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        final bool shouldReturn =
            Get.arguments != null && Get.arguments['returnToPrevious'] == true;
        if (shouldReturn) {
          Get.back(result: true);
        } else {
          Get.offAllNamed('/HomePage');
        }
      } else {
        print("❌ Backend error");
        final errorResponse = jsonDecode(response.body);
        print("❌ Error JSON: $errorResponse");

        String errorMessage = 'Google Login failed';
        if (errorResponse is Map) {
          errorMessage =
              errorResponse['message'] ??
              errorResponse.values.join('\n') ??
              'Authentication failed';
        }

        Get.snackbar(
          "Error",
          errorMessage,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print("🔥 Exception: $e");
      Get.snackbar(
        "Error",
        "Network error: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isGoogleLoading.value = false;
      print("🔚 Google login finished");
    }
  }

  void logout() {
    accessToken = '';
    userName.value = '';
    userEmail.value = '';
    userImage.value = '';
    storage.remove('accessToken');
    storage.remove('userName');
    storage.remove('userEmail');
    storage.remove('userImage');
    storage.remove('userphone');
    storage.remove('user_id');
    emailController.clear();
    passwordController.clear();
    debugPrint('Logged out. Memory and Storage cleared.');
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
