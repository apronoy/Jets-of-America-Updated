import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';
import 'package:jets_of_america/firebase_options.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/homeScreen.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/all_aircraft.dart';
import 'package:jets_of_america/services/bindings/bindings.dart';
import 'package:jets_of_america/views/authenticaionPages/loginPages/loginScreen.dart';
import 'package:jets_of_america/views/authenticaionPages/signupPages/signupScreen.dart';
import 'package:jets_of_america/views/bottomNavigationBar/bottomNavBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/f1.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/jet_details.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/notification.dart';
import 'package:jets_of_america/views/bottomNavigationBar/jetShare_Screen/jetShare.dart';
import 'package:jets_of_america/views/bottomNavigationBar/jetShare_Screen/jetShare_details.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/editprofile/editprofile.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/paymentmethods/payment_process/payment_process.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/profile.dart';
import 'package:jets_of_america/views/authenticaionPages/forget_password/set_new_password_screen.dart';
import 'package:jets_of_america/views/authenticaionPages/forget_password/verify_code_screen.dart';
import 'package:jets_of_america/views/splashScreen/splashScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Stripe.publishableKey =
      'pk_test_51S7Im3Jy6xrDDgiXC5uPZDKkBZLViVOYxTnDA1KogrPMXyHDORSLuUA8QF0sC6BywuxzP4bNYsqvRlZSN4fMIoEw00V4oMIlRs';

  await dotenv.load(fileName: "lib/services/env/keys.env");
  await Stripe.instance.applySettings();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') {
      rethrow;
    }
  }
  await GetStorage.init();
  Get.put(HomeControler());
  runApp(const MyApp());
}

// ...
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(430, 932),
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: "Inter",
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            actionsIconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  Brightness.light, // White icons on Android
              statusBarBrightness: Brightness.dark, // White icons on iOS
            ),
          ),
          colorScheme: ColorScheme.dark(
            primary: Appcolors.redtext,
            onPrimary: Colors.white,
            secondary: Appcolors.blueLiteColor,
          ),
        ),

        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: "Inter",
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            actionsIconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  Brightness.light, // White icons on Android
              statusBarBrightness: Brightness.dark, // White icons on iOS
            ),
          ),
          colorScheme: ColorScheme.dark(
            primary: Appcolors.redtext,
            secondary: Appcolors.blueLiteColor,
          ),
        ),

        initialRoute: '/splashScreen',
        getPages: [
          GetPage(name: '/splashScreen', page: () => const Splashscreen()),
          GetPage(name: '/home', page: () => const Homescreen()),
          GetPage(
            name: '/loginScreen',
            page: () => Loginscreen(),
            binding: AllBinding(),
          ),
          GetPage(
            name: '/signupScreen',
            page: () => const SignupScreen(),
            binding: AllBinding(),
          ),
          GetPage(
            name: '/HomePage',
            page: () => const Bottomnavbar(),
            binding: AllBinding(),
          ),
          GetPage(name: '/jetDetails', page: () => JetDetails()),
          GetPage(name: '/notification', page: () => NotificationPage()),
          GetPage(name: '/stepOne', page: () => StepOnePage()),
          GetPage(name: '/allAircraft', page: () => AllAircraft()),
          GetPage(name: '/jetShare', page: () => Jetshare()),
          GetPage(name: '/profile', page: () => Profile()),
          GetPage(name: '/EditProfileScreen', page: () => EditProfileScreen()),
          GetPage(name: '/BookingPage', page: () => BookingPage()),
          GetPage(name: '/JetShare_details', page: () => JetShareDetails()),
          GetPage(
            name: '/verifyCodeScreen',
            page: () => const VerifyCodeScreen(),
          ),
          GetPage(
            name: '/setNewPassword',
            page: () => const SetNewPasswordScreen(),
          ),
        ],
      ),
    );
  }
}
