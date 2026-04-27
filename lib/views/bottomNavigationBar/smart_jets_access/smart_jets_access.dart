import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/smart_jets_access/EmptyLegFlights.dart';
import 'package:jets_of_america/views/bottomNavigationBar/smart_jets_access/widgets/smart_jet_access_card.dart';
import 'package:get/get.dart';
import 'package:jets_of_america/controllers/smartJetAccess/smart_jet_access_controler.dart';

class SmartJetsAccess extends StatelessWidget {
  SmartJetsAccess({super.key});

  final SmartJetAccessControler controller = Get.put(SmartJetAccessControler());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: true, shownotification: true),
            Expanded(
              child: Stack(
                children: [
                  // Fixed header section
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.0.r,
                      vertical: 10.h,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Appcolors.whiteColor),
                            borderRadius: BorderRadius.circular(10.r),
                            color: Appcolors.icon_bg_color.withOpacity(0.1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Get.to(() => EmptyLegFlights());
                                },
                                child: Container(
                                  width: double.maxFinite,
                                  child: Text(
                                    // 'What are Empty Leg Flights?',
                                    'Go to Empty Leg Flights',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Appcolors.TitleTextColor,
                                    ),
                                  ),
                                ),
                              ),
                              // SizedBox(height: 10.h),
                              // Text(
                              //   'Empty leg flights occur when a jet needs to reposition. Book these for the same luxury experience at up to 75% off regular rates. Limited availability!',
                              //   style: GoogleFonts.montserrat(
                              //     fontSize: 16.sp,
                              //     fontWeight: FontWeight.w400,
                              //     color: Appcolors.TitleTextColor.withOpacity(
                              //       0.7,
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Scrollable list section
                  Positioned(
                    top: 70
                        .h, // Adjust this value based on the height of your header
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 16.0.r),
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (controller.availabilities.isEmpty) {
                          return Center(
                            child: Text(
                              'No deals available at the moment.',
                              style: TextStyle(color: Appcolors.TitleTextColor),
                            ),
                          );
                        } else {
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.availabilities.length,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 15.h),
                            itemBuilder: (context, index) {
                              final availability =
                                  controller.availabilities[index];
                              return SmartJetAccessCard(
                                availability: availability,
                              );
                            },
                          );
                        }
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
