import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/SearchAndDiscount.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/titleAndView.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/whyUsSection.dart';
import 'package:jets_of_america/widgets/all_aircraft_card.dart';
import 'package:jets_of_america/widgets/aircarft_card.dart';
import 'package:jets_of_america/widgets/homeTabBar.dart';

import 'package:url_launcher/url_launcher.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeControler>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: true, shownotification: true),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Opacity(
                          opacity: 0.15,
                          child: Image.asset(
                            'assets/images/homePage/homehero.png',
                          ),
                        ),
                        Positioned(
                          top: 80.h,
                          left: 16.w,
                          child: Text(
                            'Fly Private Enytime',
                            style: TextStyle(
                              fontFamily: 'AvenirNextLTPro',
                              fontSize: 30.sp,
                              fontWeight: FontWeight.w700,
                              color: Appcolors.TitleTextColor,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20.w,
                          bottom: 110.h,
                          child: Text(
                            'The World Without Borders',
                            style: GoogleFonts.montserrat(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: Appcolors.TitleTextColor,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 16.w,
                          top: 10.h,
                          child: Container(
                            padding: EdgeInsets.all(10.r),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30.r),
                              color: Appcolors.TitleTextColor,
                            ),
                            child: GestureDetector(
                              onTap: () async {
                                final Uri uri = Uri(
                                  scheme: 'tel',
                                  path: '6474372646',
                                );
                                try {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } catch (e) {
                                  debugPrint('The error is : $e');
                                }
                              },
                              child: SvgPicture.asset(
                                'assets/icons/phone_logo.svg',
                                height: 35.h,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: Offset(0, -60.h),
                      child: Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 30.w,
                          child: HomeTabBar(),
                        ),
                      ),
                    ),

                    SearchAndDiscountPart(),
                    SizedBox(height: 20.h),

                    // Dynamic content based on search results
                    Obx(() {
                      if (homeController.isSearching.value) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: CircularProgressIndicator(
                            color: Appcolors.TitleTextColor,
                          ),
                        );
                      }

                      if (homeController.searchResults.isNotEmpty) {
                        // Show search results
                        return Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Search Results (${homeController.searchResults.length})',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Appcolors.TitleTextColor,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      homeController.searchResults.clear();
                                    },
                                    child: Text(
                                      'Clear',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Appcolors
                                            .TitleTextColor.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            ...homeController.searchResults.map((aircraft) {
                              return Column(
                                children: [
                                  Aircarft_Card(aircraftData: aircraft),
                                  SizedBox(height: 20.h),
                                ],
                              );
                            }).toList(),
                          ],
                        );
                      }

                      // Show default aircraft cards when no search results
                      return Column(
                        children: [
                          TitleAndView(),
                          SizedBox(height: 25.h),

                          // Dynamic featured aircraft from Smart Jet Access
                          _buildFeaturedAircraftList(),
                        ],
                      );
                    }),

                    SizedBox(height: 30.h),
                    whyChooseUs_section(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedAircraftList() {
    final homeController = Get.find<HomeControler>();

    // Ensure departing soon flights are fetched
    if (homeController.departingSoonFlights.isEmpty &&
        !homeController.isDepartingSoonLoading.value) {
      homeController.fetchDepartingSoonFlights();
    }

    return Obx(() {
      if (homeController.isDepartingSoonLoading.value) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: CircularProgressIndicator(color: Appcolors.TitleTextColor),
        );
      }

      final flights = homeController.departingSoonFlights.take(5).toList();

      if (flights.isEmpty) {
        return Padding(
          padding: EdgeInsets.all(20.h),
          child: Text(
            'No featured aircraft available',
            style: GoogleFonts.montserrat(
              fontSize: 14.sp,
              color: Appcolors.TitleTextColor.withOpacity(0.7),
            ),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: flights.map((aircraft) {
            return Column(
              children: [
                AllAircraftCard(charterData: aircraft),
                SizedBox(height: 20.h),
              ],
            );
          }).toList(),
        ),
      );
    });
  }
}
