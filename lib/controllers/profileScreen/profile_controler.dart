import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:jets_of_america/services/core/endpoint.dart';
import 'package:jets_of_america/controllers/authentication/loginControler/login_Controler.dart';
import 'package:jets_of_america/utils/json_parsers.dart' as parser;

class ProfileControler extends GetxController {
  var selectedInd = 0.obs;

  var userName = ''.obs;
  var userEmail = ''.obs;
  var userphone = ''.obs;
  var userimage = ''.obs;
  var userId = 0.obs;

  var isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    userinfo();
    loadUserId();
  }

  void changeTab(int index) {
    selectedInd.value = index;
  }

  Future<void> fetchUserProfileId() async {
    try {
      final storage = GetStorage();
      final token = storage.read('accessToken');
      if (token == null) return;

      final url = Uri.parse(
        '${Endpoints.baseUrl}/accounts/auth/api/user-profiles/',
      );
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      print('--- Profile Sync Debug ---');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 🔥 parse user_id in background isolate
        final id = await compute(parser.parseUserId, data);

        if (id != 0) {
          storage.write('user_id', id);
          userId.value = id;
          print('Synced user_id from API: ${userId.value}');
        } else {
          print('User ID not found in API response');
        }
      }
    } catch (e) {
      debugPrint('Error fetching user profile ID: $e');
    }
  }

  Future<void> loadUserId() async {
    try {
      final storage = GetStorage();
      final userIdVal = storage.read('user_id');

      print('--- ProfileControler Debug ---');
      print('Raw user_id from storage: $userIdVal');

      if (userIdVal != null) {
        if (userIdVal is int) {
          userId.value = userIdVal;
        } else {
          userId.value = int.tryParse(userIdVal.toString()) ?? 0;
        }
      }

      // Fallback 1: Try to fetch from API if not in storage
      if (userId.value == 0) {
        await fetchUserProfileId();
      }

      // Fallback 2: If still 0, try to get from LoginController
      if (userId.value == 0 && Get.isRegistered<LoginController>()) {
        final loginCtrl = Get.find<LoginController>();
        if (loginCtrl.userId.value != 0) {
          userId.value = loginCtrl.userId.value;
          print('Loaded user_id from LoginController: ${userId.value}');
        }
      }

      print('Final loaded userId: ${userId.value}');
      print('-----------------------------');
    } catch (e) {
      debugPrint('Error loading user ID: $e');
    }
  }

  Future<void> loadUserData() async {
    final storage = GetStorage();
    if (storage.hasData('userName')) {
      userName.value = storage.read('userName') ?? '';
    }
    if (storage.hasData('userphone')) {
      userphone.value = storage.read('userphone') ?? '';
    }
    if (storage.hasData('userEmail')) {
      userEmail.value = storage.read('userEmail') ?? '';
    }
    if (storage.hasData('userImage')) {
      userimage.value = storage.read('userImage') ?? '';
    }
  }

  void userinfo() async {
    // First load from local storage for instant update
    await loadUserData();

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          var userData = doc.data() as Map<String, dynamic>;
          // Only update if local storage isn't already reflecting manual edits
          if (userName.value.isEmpty)
            userName.value = userData['name'] ?? user.displayName ?? '';
          if (userEmail.value.isEmpty)
            userEmail.value = userData['email'] ?? user.email ?? '';
          if (userphone.value.isEmpty)
            userphone.value = userData['phone'] ?? user.phoneNumber ?? '';
          userimage.value = userData['image'] ?? user.photoURL ?? '';

          // Store these in case local storage was empty
          final storage = GetStorage();
          storage.write('userName', userName.value);
          storage.write('userphone', userphone.value);
          storage.write('userEmail', userEmail.value);
          storage.write('userImage', userimage.value);
        } else {
          if (userName.value.isEmpty) userName.value = user.displayName ?? '';
          if (userEmail.value.isEmpty) userEmail.value = user.email ?? '';
          if (userphone.value.isEmpty) userphone.value = user.phoneNumber ?? '';
          userimage.value = user.photoURL ?? '';
        }
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    // Re-verify userId before update
    if (userId.value == 0) {
      await loadUserId();
    }

    if (userId.value == 0) {
      Get.snackbar(
        'Error',
        'User ID not found. Please log out and log in again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    isUpdating.value = true;

    try {
      final storage = GetStorage();
      final token = storage.read('accessToken');

      final url = Uri.parse(
        '${Endpoints.baseUrl}${Endpoints.userProfile(userId.value)}',
      );

      print('Updating profile at: $url');
      print('Full Name: $fullName');
      print('Phone: $phone');

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'full_name': fullName, 'phone': phone}),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        // Update local state
        userName.value = fullName;
        userphone.value = phone;

        // Persist the changes locally so they survive app restart
        storage.write('userName', fullName);
        storage.write('userphone', phone);

        // Also sync with LoginController if it exists
        if (Get.isRegistered<LoginController>()) {
          final loginCtrl = Get.find<LoginController>();
          loginCtrl.userName.value = fullName;
          loginCtrl.userphone.value = phone;
        }

        Get.snackbar(
          'Success',
          'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        return true;
      } else {
        final errorData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          errorData['detail'] ?? 'Failed to update profile',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isUpdating.value = false;
    }
  }
}
