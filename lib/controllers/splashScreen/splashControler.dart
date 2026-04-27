import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SplashControler extends GetxController
    with GetSingleTickerProviderStateMixin {
  final double rectWidth = 250.0;
  final double rectHeight = 400.0;

  RxBool slideUp = false.obs;

  @override
  void onInit() async {
    super.onInit();

    Future.delayed(const Duration(milliseconds: 2000), () {
      slideUp.value = true;
    });

    checkLoginstatus();
  }

  void checkLoginstatus() async {
    await Future.delayed(Duration(seconds: 3));

    final user = FirebaseAuth.instance.currentUser;
    final storedToken = GetStorage().read('accessToken');

    print("Firebase user: $user");
    print("Stored JWT token: $storedToken");

    if (user != null ||
        (storedToken != null && storedToken.toString().isNotEmpty)) {
      Get.offAllNamed('/HomePage');
    } else {
      // Allow guest access - go to Home instead of Login
      Get.offAllNamed('/HomePage');
    }
  }
}
