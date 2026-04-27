import 'package:flutter/material.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/utils/appColors.dart';

class jetShareAllFlightCard extends StatelessWidget {
  const jetShareAllFlightCard({super.key, required this.availability});

  final Availability availability;

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTime(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return 'N/A';
    }
  }

  String _getAircraftName() {
    // Return aircraft type if available, otherwise provide a fallback name
    if (availability.aircraftType.isNotEmpty &&
        availability.aircraftType.toLowerCase() != 'unknown' &&
        availability.aircraftType.toLowerCase() != 'unknown aircraft') {
      return availability.aircraftType;
    }

    // Fallback names based on passenger capacity
    if (availability.passengerCapacity <= 6) {
      return 'Gulfstream 300';
    } else if (availability.passengerCapacity <= 10) {
      return 'Citation X';
    } else if (availability.passengerCapacity <= 14) {
      return 'Gulfstream 500';
    } else {
      return 'Gulfstream 650';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get image URL (use first image from aircraft, or fallback)
    final imageUrl = availability.images.isNotEmpty
        ? availability.images.first
        : 'assets/images/homePage/5.png';

    // Calculate savings percentage (assuming original price is 30% more than current)
    final originalPrice = availability.price * 1.3;
    final savingsPercent =
        ((originalPrice - availability.price) / originalPrice * 100).round();

    // Get passenger capacity
    final passengerCapacity = availability.passengerCapacity;

    // Get aircraft name with fallback
    final aircraftName = _getAircraftName();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Appcolors.whiteColor.withOpacity(0.15)),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 200.h,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.only(
                    topLeft: Radius.circular(10.r),
                    topRight: Radius.circular(10.r),
                  ),
                  child: imageUrl.startsWith('http')
                      ? NetworkService.instance.loadImage(
                          url: imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: Image.asset(
                            'assets/images/homePage/5.png',
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(imageUrl, fit: BoxFit.cover),
                ),
              ),
              // Positioned(
              //   top: 10.h,
              //   right: 10.w,
              //   child: Container(
              //     padding: EdgeInsets.all(5.r),
              //     decoration: BoxDecoration(
              //       borderRadius: BorderRadius.circular(5.r),
              //       color: Appcolors.green,
              //     ),
              //     child: Text(
              //       'Save $savingsPercent%',
              //       style: GoogleFonts.montserrat(
              //         fontSize: 12.sp,
              //         color: Appcolors.whiteColor,
              //         fontWeight: FontWeight.w600,
              //       ),
              //     ),
              //   ),
              // ),
              Positioned(
                top: 10.h,
                left: 10.w,
                child: Container(
                  padding: EdgeInsets.all(5.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    color: Appcolors.whiteColor,
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/person_icon.svg',
                        height: 16.h,
                      ),
                      Text(
                        ' $passengerCapacity Seat',
                        style: GoogleFonts.montserrat(
                          fontSize: 14.sp,
                          color: Appcolors.blackColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 10.h,
                bottom: 10.h,
                child: Container(
                  padding: EdgeInsets.all(5.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        aircraftName,
                        style: GoogleFonts.montserrat(
                          fontSize: 22.sp,
                          color: Appcolors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'Light Weight',
                        style: GoogleFonts.montserrat(
                          fontSize: 14.sp,
                          color: Appcolors.whiteColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsetsGeometry.symmetric(
              vertical: 20.h,
              horizontal: 20.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: Appcolors.whiteColor,
                      size: 20.h,
                    ),

                    Text(
                      '${availability.depAirport.city.name} (${availability.depAirportIcao})',
                      style: GoogleFonts.montserrat(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    SvgPicture.asset(
                      'assets/icons/airplan.svg',
                      color: Appcolors.whiteColor,
                      height: 20.h,
                    ),
                    Expanded(
                      child: Text(
                        '${availability.arrAirport.city.name} (${availability.arrivalAirportIcao})',
                        style: GoogleFonts.montserrat(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Appcolors.TitleTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 15.h),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: Appcolors.TitleTextColor,
                      size: 20.sp,
                    ),
                    Text(
                      _formatDate(availability.fromDateUtc),
                      style: GoogleFonts.montserrat(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w400,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    SizedBox(width: 15.h),
                    Icon(
                      Icons.access_time,
                      color: Appcolors.whiteColor,
                      size: 20.sp,
                    ),
                    Text(
                      _formatTime(availability.fromDateUtc),
                      // '${_formatTime(availability.fromDateUtc)} - ${_formatTime(availability.toDateUtc)}',
                      style: GoogleFonts.montserrat(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w400,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$passengerCapacity Seats available',
                      style: GoogleFonts.montserrat(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: Appcolors.TitleTextColor,
                      ),
                    ),
                    // Text(
                    //   '30% Booking',
                    //   style: GoogleFonts.montserrat(
                    //     fontSize: 16.sp,
                    //     fontWeight: FontWeight.w400,
                    //     color: Appcolors.TitleTextColor,
                    //   ),
                    // ),
                  ],
                ),
                SizedBox(height: 15.h),

                // LinearProgressIndicator(
                //   value: 0.3,
                //   backgroundColor: Appcolors.iconColor,
                //   valueColor: AlwaysStoppedAnimation(Appcolors.whiteColor),
                //   borderRadius: BorderRadius.circular(10.r),
                //   minHeight: 10.h,
                // ),
                // SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Price per person',
                          style: GoogleFonts.montserrat(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Appcolors.TitleTextColor,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${availability.currencyCode} ${availability.price.toInt()}',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w700,
                            color: Appcolors.TitleTextColor,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${availability.currencyCode} ${originalPrice.toInt()}',
                          style: GoogleFonts.montserrat(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Appcolors.TitleTextColor,
                            color: Appcolors.TitleTextColor.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          '/JetShare_details',
                          arguments: availability,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.r),
                          color: Appcolors.whiteColor,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Book Flight',
                              style: GoogleFonts.montserrat(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w600,
                                color: Appcolors.blackColor,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Icon(
                              Icons.arrow_forward,
                              size: 24.sp,
                              color: Appcolors.blackColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
