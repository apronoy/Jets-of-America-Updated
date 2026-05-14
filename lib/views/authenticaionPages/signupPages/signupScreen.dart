import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/services/controllers/signup_controller.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/authenticaionPages/countrycode/countrycode.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SignupController controller = Get.put(SignupController());
    final List<MapEntry<String, String>> countryList = _getCountryList();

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
                center: const Alignment(0.0, -2.2),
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
                        "Sign up to fly high",
                        style: GoogleFonts.montserrat(
                          color: Appcolors.whiteColor.withOpacity(.6),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// FULL NAME
                    Text(
                      "Full Name ",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _inputField(
                      icon: Icons.person_2_outlined,
                      hint: " Enter your Full Name ",
                      controller: controller.name,
                    ),

                    const SizedBox(height: 10),

                    /// PHONE
                    Text(
                      "Phone Number",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _phoneInputField(controller, countryList),
                    const SizedBox(height: 10),

                    /// EMAIL
                    Text(
                      "Email",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _inputField(
                      icon: Icons.email_outlined,
                      hint: " Enter your email ",
                      controller: controller.email,
                    ),
                    const SizedBox(height: 10),

                    /// PASSWORD
                    Text(
                      "Password",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => _inputField(
                        icon: Icons.lock_outline,
                        hint: " Enter your Password ",
                        isPassword: true,
                        controller: controller.password,
                        isPasswordVisible: controller.isPasswordVisible.value,
                        onPasswordToggle: controller.togglePasswordVisibility,
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// CONFIRMED PASSWORD
                    Text(
                      "Confirmed Password",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => _inputField(
                        icon: Icons.lock_outline,
                        hint: " Enter your Password ",
                        isPassword: true,
                        controller: controller.confirmPassword,
                        isPasswordVisible: controller.isPasswordVisible.value,
                        onPasswordToggle: controller.togglePasswordVisibility,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Obx(
                          () => Checkbox(
                            value: controller.isChecked.value,
                            onChanged: (value) {
                              controller.toggleCheckbox();
                            },
                            side: BorderSide(
                              color: Appcolors.whiteColor.withOpacity(0.9),
                            ),
                            fillColor: WidgetStateColor.resolveWith((state) {
                              if (state.contains(WidgetState.selected)) {
                                return Appcolors.whiteColor.withOpacity(0.15);
                              }
                              return Appcolors.iconColor;
                            }),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: 'I agree with ',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w400,
                                color: Appcolors.whiteColor.withOpacity(0.6),
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      'Terms & Conditions and \nPrivacy Policy',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w500,
                                    color: Appcolors.whiteColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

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
                          onPressed: controller.isLoading.value
                              ? null
                              : controller.registerUser,
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.black,
                                    ),
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Create Account",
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
                        Text(
                          "Already have an account?",
                          style: GoogleFonts.inter(
                            color: Appcolors.whiteColor.withOpacity(0.7),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed('/loginScreen');
                          },
                          child: Text(
                            " Log In",
                            style: GoogleFonts.inter(
                              color: Appcolors.whiteColor,
                              fontSize: 14,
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

  Widget _inputField({
    required IconData icon,
    required String hint,
    bool isPassword = false,
    required TextEditingController controller,
    bool isPasswordVisible = false,
    VoidCallback? onPasswordToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Appcolors.whiteColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? !isPasswordVisible : false,
        cursorColor: Appcolors.whiteColor,
        style: GoogleFonts.montserrat(color: Colors.white),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(top: 13),
          prefixIcon: Icon(icon, color: Appcolors.whiteColor.withOpacity(0.4)),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Appcolors.whiteColor.withOpacity(0.4),
                  ),
                  onPressed: onPasswordToggle,
                )
              : null,
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            color: Appcolors.whiteColor.withOpacity(0.4),
          ),
        ),
      ),
    );
  }

  Widget _phoneInputField(
    SignupController controller,
    List<MapEntry<String, String>> countryList,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Appcolors.whiteColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: countryList.isEmpty
          ? Center(
              child: Text(
                'Loading countries...',
                style: TextStyle(color: Appcolors.whiteColor),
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
                    controller: controller.phone,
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
