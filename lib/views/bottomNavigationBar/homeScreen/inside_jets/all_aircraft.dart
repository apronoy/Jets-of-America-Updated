import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/widgets/all_aircraft_card.dart';

class AllAircraft extends StatefulWidget {
  const AllAircraft({super.key});

  @override
  State<AllAircraft> createState() => _AllAircraftState();
}

class _AllAircraftState extends State<AllAircraft> {
  int selectedFlightTab = 0; // 0 = Outbound, 1 = Return

  @override
  void initState() {
    super.initState();
    final homeController = Get.find<HomeControler>();
    // Fetch departing soon flights when page loads
    homeController.fetchDepartingSoonFlights();
  }

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeControler>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: true, shownotification: true),
            SizedBox(height: 15.h),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      // Container(
                      //   decoration: BoxDecoration(
                      //     color: Appcolors.loginForegroundColor,
                      //     borderRadius: BorderRadius.circular(10.r),
                      //   ),
                      //   child: Padding(
                      //     padding: EdgeInsets.all(10.0.r),
                      //     child: TextField(
                      //       cursorColor: Appcolors.whiteColor,
                      //       style: GoogleFonts.montserrat(
                      //         color: Appcolors.whiteColor,
                      //       ),
                      //       decoration: InputDecoration(
                      //         prefixIcon: Icon(
                      //           Icons.search,
                      //           color: Appcolors.whiteColor,
                      //         ),
                      //         hintText: 'Search jets...',
                      //         hintStyle: GoogleFonts.montserrat(
                      //           fontSize: 20.sp,
                      //           color: Appcolors.whiteColor,
                      //         ),
                      //         enabledBorder: InputBorder.none,
                      //         focusedBorder: InputBorder.none,
                      //         disabledBorder: InputBorder.none,
                      //         suffixIcon: Icon(
                      //           Icons.filter_list_rounded,
                      //           color: Appcolors.whiteColor,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: 10.h),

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

                        // Check if it's a round trip search
                        final isRoundTrip =
                            homeController.selectedTab.value == 1;

                        if (homeController.charterAircraftResults.isNotEmpty) {
                          final charterResults =
                              homeController.charterAircraftResults;

                          return Column(
                            children: [
                              SizedBox(height: 12.h),
                              ...charterResults.map((aircraft) {
                                return Column(
                                  children: [
                                    AllAircraftCard(
                                      charterData: aircraft,
                                      showPrice: true,
                                    ),
                                    SizedBox(height: 10.h),
                                  ],
                                );
                              }).toList(),
                            ],
                          );
                        }

                        if (isRoundTrip) {
                          // Show departure and return flights with tab bar
                          final departureFlights =
                              homeController.departureFlights;
                          final returnFlights = homeController.returnFlights;

                          return Column(
                            children: [
                              SizedBox(height: 12.h),

                              // Tab Bar for Outbound/Return Flights
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedFlightTab = 0;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selectedFlightTab == 0
                                              ? Appcolors.homeTabBar
                                              : Appcolors.loginForegroundColor,
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Outbound Flights (${departureFlights.length})',
                                            style: GoogleFonts.montserrat(
                                              color: selectedFlightTab == 0
                                                  ? Colors.black
                                                  : Appcolors.whiteColor,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedFlightTab = 1;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selectedFlightTab == 1
                                              ? Appcolors.homeTabBar
                                              : Appcolors.loginForegroundColor,
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Return Flights (${returnFlights.length})',
                                            style: GoogleFonts.montserrat(
                                              color: selectedFlightTab == 1
                                                  ? Colors.black
                                                  : Appcolors.whiteColor,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),

                              // Show selected tab content
                              if (selectedFlightTab == 0) ...[
                                // Outbound Flights
                                if (departureFlights.isNotEmpty) ...[
                                  ...departureFlights.map((aircraft) {
                                    return Column(
                                      children: [
                                        AllAircraftCard(
                                          charterData: aircraft,
                                          showPrice: true,
                                          departureAirport:
                                              homeController.fromAirport.value,
                                          arrivalAirport:
                                              homeController.toAirport.value,
                                          departureDate: homeController
                                              .departureDate
                                              .value,
                                        ),
                                        SizedBox(height: 10.h),
                                      ],
                                    );
                                  }).toList(),
                                ] else ...[
                                  SizedBox(),
                                ],
                              ] else ...[
                                // Return Flights
                                if (returnFlights.isNotEmpty) ...[
                                  ...returnFlights.map((aircraft) {
                                    return Column(
                                      children: [
                                        AllAircraftCard(
                                          charterData: aircraft,
                                          showPrice: true,
                                          departureAirport:
                                              homeController.toAirport.value,
                                          arrivalAirport:
                                              homeController.fromAirport.value,
                                          departureDate:
                                              homeController.returnDate.value,
                                        ),
                                        SizedBox(height: 10.h),
                                      ],
                                    );
                                  }).toList(),
                                ] else ...[
                                  SizedBox(),
                                ],
                              ],
                            ],
                          );
                        } else {
                          // One-way or Multi-city - use original logic
                          final results = homeController.charterAircraftResults;

                          return Column(
                            children: [
                              SizedBox(height: 12.h),

                              // Display search results
                              if (results.isNotEmpty) ...[
                                ...results.map((aircraft) {
                                  return Column(
                                    children: [
                                      AllAircraftCard(
                                        charterData: aircraft,
                                        showPrice: true,
                                      ),
                                      SizedBox(height: 10.h),
                                    ],
                                  );
                                }).toList(),
                              ] else ...[
                                SizedBox(),
                              ],
                            ],
                          );
                        }
                      }),

                      // Departing Soon Section (now "All Flights")
                      // SizedBox(height: 30.h),
                      Obx(() {
                        final departingSoon =
                            homeController.departingSoonFlights;
                        final isLoading =
                            homeController.isDepartingSoonLoading.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'All Flights ',
                                  style: GoogleFonts.montserrat(
                                    color: Appcolors.whiteColor,
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (!isLoading && departingSoon.isNotEmpty)
                                  Text(
                                    '${departingSoon.length} flights',
                                    style: GoogleFonts.montserrat(
                                      color: Appcolors.whiteColor.withOpacity(
                                        0.7,
                                      ),
                                      fontSize: 14.sp,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Catch these flights with your requirements',
                              style: GoogleFonts.montserrat(
                                color: Appcolors.whiteColor.withOpacity(0.6),
                                fontSize: 13.sp,
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Loading or Content
                            if (isLoading) ...[
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 40.h),
                                  child: CircularProgressIndicator(
                                    color: Appcolors.TitleTextColor,
                                  ),
                                ),
                              ),
                            ] else if (departingSoon.isNotEmpty) ...[
                              ...departingSoon.map((aircraft) {
                                return Column(
                                  children: [
                                    AllAircraftCard(charterData: aircraft),
                                    SizedBox(height: 10.h),
                                  ],
                                );
                              }).toList(),
                            ] else ...[
                              SizedBox(),
                            ],
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
