import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/instance_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/authenticaionPages/forget_password/forgot_password_screen.dart';
import 'package:jets_of_america/controllers/authentication/loginControler/login_Controler.dart';
import 'package:jets_of_america/views/authenticaionPages/countrycode/countrycode.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  final LoginController controller = Get.find<LoginController>();
  String? _emailError;
  String? _passwordError;

  // Email validation
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // Password validation
  bool _isValidPassword(String password) {
    return password.length >= 6;
  }

  // Validate all fields
  bool _validateFields() {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    bool isValid = true;

    if (controller.isPhoneLogin.value) {
      if (controller.phoneController.text.trim().isEmpty) {
        _emailError = 'Phone number cannot be empty';
        isValid = false;
      }
    } else {
      if (controller.emailController.text.trim().isEmpty) {
        _emailError = 'Email cannot be empty';
        isValid = false;
      } else if (!_isValidEmail(controller.emailController.text.trim())) {
        _emailError = 'Please enter a valid email address';
        isValid = false;
      }
    }

    if (controller.passwordController.text.isEmpty) {
      _passwordError = 'Password cannot be empty';
      isValid = false;
    } else if (!_isValidPassword(controller.passwordController.text)) {
      _passwordError = 'Password must be at least 6 characters';
      isValid = false;
    }

    setState(() {});
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Appcolors.strokeLineColor.withOpacity(0.01),
                  Appcolors.splashBackground,
                ],
                radius: 2.0,
                center: Alignment(0.0, -2.2),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SvgPicture.asset(
                        "assets/icons/AppTitle.svg",
                        height: 30,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Center(
                      child: Text(
                        "Welcome back",
                        style: TextStyle(
                          color: Appcolors.whiteColor.withOpacity(.6),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: controller.toggleLoginMethod,
                      child: Obx(
                        () => AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            key: ValueKey(controller.isPhoneLogin.value),
                            controller.isPhoneLogin.value
                                ? "Phone Number"
                                : "Email or Phone Number",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Appcolors.TitleTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: controller.isPhoneLogin.value
                            ? _phoneInputField(
                                controller,
                                _getCountryList(),
                                key: const ValueKey("phone"),
                              )
                            : Container(
                                key: const ValueKey("email"),
                                decoration: BoxDecoration(
                                  color: Appcolors.whiteColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _emailError != null
                                        ? Colors.red.withOpacity(0.5)
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: TextField(
                                  controller: controller.emailController,
                                  cursorColor: Appcolors.whiteColor,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.only(
                                      top: 13,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: Appcolors.whiteColor.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                    hintText: " Enter your email ",
                                    hintStyle: GoogleFonts.inter(
                                      color: Appcolors.whiteColor.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    if (_emailError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _emailError!,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),

                    Text(
                      "Password",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Obx(
                      () => Container(
                        decoration: BoxDecoration(
                          color: Appcolors.whiteColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _passwordError != null
                                ? Colors.red.withOpacity(0.5)
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          controller: controller.passwordController,
                          obscureText: !controller.isPasswordVisible.value,
                          cursorColor: Appcolors.whiteColor,
                          style: TextStyle(color: Appcolors.whiteColor),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.only(top: 13),
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: Appcolors.whiteColor.withOpacity(0.3),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Appcolors.whiteColor.withOpacity(0.4),
                              ),
                              onPressed: () {
                                controller.togglePassword();
                              },
                            ),
                            hintText: " Enter your Password ",
                            hintStyle: GoogleFonts.inter(
                              color: Appcolors.whiteColor.withOpacity(0.4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_passwordError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _passwordError!,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.red,
                          ),
                        ),
                      ),

                    const SizedBox(height: 15),

                    InkWell(
                      onTap: () {
                        Get.to(ForgotPasswordScreen());
                      },
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          " Forgot Password ?",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Appcolors.TitleTextColor,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 45),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: Obx(
                        () => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Appcolors.whiteColor,
                            foregroundColor: Appcolors.loginForegroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed:
                              (controller.isLoading.value ||
                                  controller.isGoogleLoading.value)
                              ? null
                              : () async {
                                  if (_validateFields()) {
                                    controller.login();
                                  }
                                },
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : Text(
                                  "Log In",
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 70,
                          child: Divider(
                            color: Appcolors.whiteColor.withOpacity(0.10),
                          ),
                        ),
                        Text(
                          "or continue with ",
                          style: GoogleFonts.inter(
                            color: Appcolors.whiteColor.withOpacity(0.4),
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: Divider(
                            color: Appcolors.whiteColor.withOpacity(0.10),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Container(
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Appcolors.whiteColor.withOpacity(0.1),
                      ),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Appcolors.whiteColor.withOpacity(0.2),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          "assets/icons/apple_icon.svg",
                          height: 22,
                        ),
                        label: const Text(
                          "Continue with Apple",
                          style: TextStyle(color: Appcolors.whiteColor),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Obx(
                      () => Container(
                        width: double.infinity,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Appcolors.whiteColor.withOpacity(0.1),
                        ),
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Appcolors.whiteColor.withOpacity(0.2),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed:
                              (controller.isLoading.value ||
                                  controller.isGoogleLoading.value)
                              ? null
                              : () => controller.loginWithGoogle(),
                          icon: controller.isGoogleLoading.value
                              ? const SizedBox.shrink()
                              : SvgPicture.asset(
                                  "assets/icons/google_icon.svg",
                                  height: 22,
                                ),
                          label: controller.isGoogleLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Continue with Google",
                                  style: TextStyle(color: Appcolors.whiteColor),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(
                            color: Appcolors.whiteColor.withOpacity(0.7),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed('/signupScreen');
                          },
                          child: Text(
                            " Sign Up",
                            style: GoogleFonts.inter(
                              color: Appcolors.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<MapEntry<String, String>> _getCountryList() {
    Map<String, String> allCountries = Countrycode().CountryCode;
    Map<String, String> uniqueCountries = {};
    Set<String> seenCodes = {};

    allCountries.forEach((country, code) {
      if (!seenCodes.contains(code)) {
        uniqueCountries[country] = code;
        seenCodes.add(code);
      }
    });

    return uniqueCountries.entries.toList();
  }

  Widget _phoneInputField(
    LoginController controller,
    List<MapEntry<String, String>> countryList, {
    Key? key,
  }) {
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: Appcolors.whiteColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: countryList.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Loading countries...',
                  style: TextStyle(color: Appcolors.whiteColor),
                ),
              ),
            )
          : Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Icon(
                    Icons.phone_outlined,
                    color: Appcolors.whiteColor.withOpacity(0.4),
                  ),
                ),
                SizedBox(
                  width: 130,
                  child: Obx(
                    () => DropdownButton<String>(
                      value: controller.selectedCountryCode.value,
                      dropdownColor: Appcolors.splashBackground,
                      underline: const SizedBox(),
                      isExpanded: true,
                      items: countryList.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4.0,
                            ),
                            child: Text(
                              '${entry.key} ${entry.value}',
                              style: TextStyle(
                                color: Appcolors.whiteColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          final selectedCountry = countryList.firstWhere(
                            (entry) => entry.value == newValue,
                            orElse: () => MapEntry('', ''),
                          );
                          controller.setCountryCode(
                            newValue,
                            selectedCountry.key,
                          );
                        }
                      },
                    ),
                  ),
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: Appcolors.whiteColor.withOpacity(0.2),
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                ),
                Expanded(
                  child: TextField(
                    controller: controller.phoneController,
                    cursorColor: Appcolors.whiteColor,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.only(left: 8),
                      hintText: " Enter phone number ",
                      hintStyle: GoogleFonts.inter(
                        color: Appcolors.whiteColor.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
