import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/services/controllers/signup_controller.dart';
import 'package:jets_of_america/controllers/authentication/forget_controller/forget_controller.dart';
import 'set_new_password_screen.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  late SignupController signupController;
  final String email = Get.arguments ?? "user@email.com";
  bool isFromRegistration = Get.arguments != null;

  @override
  void initState() {
    super.initState();
    try {
      signupController = Get.find<SignupController>();
    } catch (e) {
      signupController = Get.put(SignupController());
      isFromRegistration = false;
    }

    // Ensure ForgotController is initialized to avoid dependency error
    if (!Get.isRegistered<ForgotController>()) {
      Get.put(ForgotController());
    }
  }

  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          _bg(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  Text(
                    "Check your email",
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Appcolors.whiteColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: "We sent a verification code to ",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Appcolors.whiteColor.withOpacity(.6),
                          ),
                          children: [
                            TextSpan(
                              text: email,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Appcolors.whiteColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Enter the code below.",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Appcolors.whiteColor.withOpacity(.6),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  /// OTP INPUT
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) => _otpBox(index)),
                  ),

                  const SizedBox(height: 30),

                  Obx(() {
                    final forgotController = Get.find<ForgotController>();
                    return _primaryButton(
                      signupController.isLoading.value ||
                              forgotController.isLoading.value
                          ? "Verifying..."
                          : "Verify Code",
                      () {
                        String code = _controllers.map((c) => c.text).join();
                        if (code.length < 6) {
                          Get.snackbar(
                            'Error',
                            'Please enter the full 6-digit code',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }

                        if (isFromRegistration) {
                          signupController.activateAccount(email, code);
                        } else {
                          // Forward to password reset screen with email and code
                          Get.to(
                            () => const SetNewPasswordScreen(),
                            arguments: {'email': email, 'code': code},
                          );
                        }
                      },
                    );
                  }),

                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Didn’t receive the email? ",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Appcolors.whiteColor.withOpacity(.6),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            signupController.resendOtp(email);
                          },
                          child: Text(
                            "Click to resend",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Appcolors.whiteColor, // brighter
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpBox(int index) {
    return SizedBox(
      height: 50,
      width: 50,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: GoogleFonts.inter(color: Appcolors.whiteColor, fontSize: 18),
        decoration: InputDecoration(
          counterText: "",
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Appcolors.whiteColor),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          }
          if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }
}

Widget _bg() => Container(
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
);

Widget _primaryButton(String text, VoidCallback onTap) => SizedBox(
  width: double.infinity,
  height: 48,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: Appcolors.whiteColor,
      foregroundColor: Appcolors.loginForegroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    onPressed: onTap,
    child: Text(
      text,
      style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
    ),
  ),
);
