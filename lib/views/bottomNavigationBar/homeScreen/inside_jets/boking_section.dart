import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:jets_of_america/controllers/paymentProcess/paymentProcessControler.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/privacyPolicy.dart';

class booking_Section extends StatelessWidget {
  final String? price;
  final String? aircraftId;
  final String type;
  final String currencyCode;
  final List<Map<String, dynamic>>? legs;

  const booking_Section({
    super.key,
    this.price,
    this.aircraftId,
    this.type = "charter",
    this.currencyCode = "USD",
    this.legs,
  });

  @override
  Widget build(BuildContext context) {
    final PaymentControler paymentControler = Get.put(PaymentControler());
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Appcolors.whiteColor)),
        borderRadius: BorderRadius.circular(10.r),
      ),

      child: Column(
        children: [
          Container(
            // padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: Appcolors.loginForegroundColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10.sp),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Appcolors.loginForegroundColor,
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/fly_icon.svg',
                    height: 25.sp,
                  ),
                ),
                SizedBox(width: 15.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Special Deals',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24.sp,
                        color: Appcolors.TitleTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Save up to 75%',
                      style: GoogleFonts.montserrat(
                        fontSize: 18.sp,
                        color: Appcolors.TitleTextColor.withOpacity(0.7),
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 10.h),
          Row(
            children: [
              Obx(
                () => Checkbox(
                  value: paymentControler.isChecked.value,
                  onChanged: (bool? value) {
                    paymentControler.isChecked.value = value ?? false;
                  },
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Check ',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Appcolors.UnselectedNavBarcolor,
                      ),
                    ),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PrivacyPolicyPage(),
                            ),
                          );
                        },
                    ),
                    TextSpan(
                      text: ' and Terms of Conditions',
                      style: GoogleFonts.montserrat(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Appcolors.UnselectedNavBarcolor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Starting from',
                        style: GoogleFonts.montserrat(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: Appcolors.UnselectedNavBarcolor,
                        ),
                      ),
                      SizedBox(height: 2.sp),
                      if (price == null) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              color: Appcolors.whiteColor,
                              size: 24.sp,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Price on Request',
                              style: GoogleFonts.montserrat(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Appcolors.UnselectedNavBarcolor,
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Text(
                          price!,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            color: Appcolors.whiteColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              Expanded(
                child: Obx(() {
                  if (paymentControler.isloading.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Appcolors.whiteColor,
                      ),
                    );
                  }
                  return Obx(() {
                    final isPrivacyAccepted = paymentControler.isChecked.value;
                    // Book Now is only tappable when price is available AND privacy is accepted
                    final bool canBook = price != null && isPrivacyAccepted;
                    return GestureDetector(
                      onTap: canBook
                          ? () async {
                              final user = FirebaseAuth.instance.currentUser;
                              final storedToken = GetStorage().read(
                                'accessToken',
                              );

                              if (user != null ||
                                  (storedToken != null &&
                                      storedToken.toString().isNotEmpty)) {
                                final Map<String, dynamic> bookingData = {
                                  "availability_id": aircraftId ?? "0",
                                  "type": type,
                                  "aircraft_id":
                                      int.tryParse(aircraftId ?? "0") ?? 0,
                                  "price": price?.split(' ').last ?? "0",
                                  "currency_code": currencyCode.toLowerCase(),
                                };

                                if (type == "charter" && legs != null) {
                                  bookingData["legs"] = legs;
                                }

                                print("Booking Data for $type: $bookingData");

                                paymentControler.Makepayment(bookingData);
                              } else {
                                await Get.toNamed(
                                  '/loginScreen',
                                  arguments: {'returnToPrevious': true},
                                );

                                // Check login status checking token from storage
                                final updatedToken = GetStorage().read(
                                  'accessToken',
                                );
                                if (updatedToken != null &&
                                    updatedToken.toString().isNotEmpty) {
                                  final Map<String, dynamic> bookingData = {
                                    "availability_id": aircraftId ?? "0",
                                    "type": type,
                                    "aircraft_id":
                                        int.tryParse(aircraftId ?? "0") ?? 0,
                                    "price": price?.split(' ').last ?? "0",
                                    "currency_code": currencyCode.toLowerCase(),
                                  };

                                  if (type == "charter" && legs != null) {
                                    bookingData["legs"] = legs;
                                  }

                                  print(
                                    "Booking Data for $type (after login): $bookingData",
                                  );

                                  paymentControler.Makepayment(bookingData);
                                }
                              }
                            }
                          : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.sp),
                          color: canBook
                              ? Appcolors.whiteColor
                              : Appcolors.whiteColor.withOpacity(0.3),
                        ),
                        child: Center(
                          child: price == null
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      color: Appcolors.blackColor.withOpacity(
                                        0.4,
                                      ),
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Book',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Appcolors.blackColor.withOpacity(
                                          0.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Book',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: canBook
                                        ? Appcolors.blackColor
                                        : Appcolors.blackColor.withOpacity(0.5),
                                  ),
                                ),
                        ),
                      ),
                    );
                  });
                }),
              ),
            ],
          ),

          SizedBox(height: 30.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10.sp),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.sp),
              border: Border.all(color: Appcolors.whiteColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Empty Leg Deal',
                  style: GoogleFonts.montserrat(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Appcolors.UnselectedNavBarcolor,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0.r),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$25,000',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: Appcolors.whiteColor,
                        ),
                      ),

                      Icon(
                        Icons.arrow_forward_ios,
                        color: Appcolors.homeTabBar,
                        size: 22.sp,
                      ),
                    ],
                  ),
                ),
                Text(
                  'New York (TEB) → London (LHR)',
                  style: GoogleFonts.montserrat(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Appcolors.UnselectedNavBarcolor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
