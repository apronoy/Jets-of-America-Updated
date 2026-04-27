import 'package:flutter/material.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/models/aircraft_availability.dart';
import 'package:jets_of_america/models/charter_aircraft.dart';

class AllAircraftCard extends StatelessWidget {
  final CharterAircraft? charterData;
  final AircraftAvailability? availabilityData;
  final String? img;
  final String? title;
  final int? price;
  final bool showPrice;
  final String? departureAirport;
  final String? arrivalAirport;
  final String? departureDate;
  final String? arrivalDate;

  const AllAircraftCard({
    super.key,
    this.charterData,
    this.img,
    this.title,
    this.price,
    this.showPrice = true,
    this.departureAirport,
    this.arrivalAirport,
    this.departureDate,
    this.arrivalDate,
    this.availabilityData,
  });

  @override
  Widget build(BuildContext context) {
    // Determine Display Data
    String displayImage = img ?? 'assets/images/homePage/5.png';
    String displayTitle = title ?? 'Aircraft';
    String displayCurrency = 'USD';
    int passengerCapacity = 16;
    final bool hasAvailabilityPrice = availabilityData?.price != null;
    final bool hasCharterPrice = charterData?.estimatedPrice != null;
    final bool hasPrice =
        hasAvailabilityPrice || hasCharterPrice || price != null;

    final int displayPrice = hasAvailabilityPrice
        ? availabilityData!.price.round()
        : hasCharterPrice
        ? charterData!.estimatedPrice!.round()
        : (price ?? 0);

    final String displayDepartureAirport =
        departureAirport ?? availabilityData?.depAirport.displayName ?? '';
    final String displayArrivalAirport =
        arrivalAirport ?? availabilityData?.arrAirport.displayName ?? '';
    final String displayDepartureDate =
        departureDate ??
        availabilityData?.fromDateUtc ??
        availabilityData?.toDateUtc ??
        '';

    if (availabilityData != null) {
      displayTitle = availabilityData!.aircraftType;
      displayCurrency = availabilityData!.currencyCode;
      passengerCapacity = availabilityData!.passengerCapacity;
    } else if (charterData != null) {
      if (charterData!.exteriorImages.isNotEmpty) {
        displayImage = charterData!.exteriorImages.first;
      } else if (charterData!.images.isNotEmpty) {
        displayImage = charterData!.images.first.media.path;
      }

      displayTitle = charterData!.aircraftType.name;
      displayCurrency = charterData!.currencyCode ?? 'USD';
      passengerCapacity = charterData!.passengersMax;
    }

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
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10.r),
                    topRight: Radius.circular(10.r),
                  ),
                  child: displayImage.startsWith('http')
                      ? NetworkService.instance.loadImage(
                          url: displayImage,
                          fit: BoxFit.cover,
                          errorWidget: Image.asset(
                            'assets/images/homePage/5.png',
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(displayImage, fit: BoxFit.cover),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  style: GoogleFonts.montserrat(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Appcolors.TitleTextColor,
                  ),
                ),
                Text(
                  charterData != null
                      ? 'YOM ${charterData!.yearOfProduction} • ${charterData!.registrationNumber}'
                      : 'Luxury Charter',
                  style: GoogleFonts.montserrat(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Appcolors.TitleTextColor,
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: Appcolors.TitleTextColor,
                          size: 20.sp,
                        ),
                        SizedBox(width: 5.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Passengers',
                              style: GoogleFonts.montserrat(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w400,
                                color: Appcolors.TitleTextColor.withOpacity(
                                  0.7,
                                ),
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              '$passengerCapacity Persons',
                              style: GoogleFonts.montserrat(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: Appcolors.TitleTextColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Speed',
                          style: GoogleFonts.montserrat(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w400,
                            color: Appcolors.TitleTextColor.withOpacity(0.7),
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          'High Speed',
                          style: GoogleFonts.montserrat(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Appcolors.TitleTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'From',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w200,
                              color: Appcolors.TitleTextColor,
                            ),
                          ),

                          (showPrice && hasPrice)
                              ? Text(
                                  displayCurrency == 'USD'
                                      ? '\$$displayPrice'
                                      : '$displayCurrency $displayPrice',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Appcolors.TitleTextColor,
                                  ),
                                )
                              : Text(
                                  'N/A',
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 22.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Appcolors.TitleTextColor.withOpacity(
                                      0.8,
                                    ),
                                  ),
                                ),
                          if (displayDepartureAirport.isNotEmpty ||
                              displayArrivalAirport.isNotEmpty) ...[
                            SizedBox(height: 8.h),
                            Text(
                              displayDepartureAirport.isNotEmpty &&
                                      displayArrivalAirport.isNotEmpty
                                  ? '$displayDepartureAirport → $displayArrivalAirport'
                                  : displayDepartureAirport.isNotEmpty
                                  ? displayDepartureAirport
                                  : displayArrivalAirport,
                              style: GoogleFonts.montserrat(
                                fontSize: 12.sp,
                                color: Appcolors.TitleTextColor.withOpacity(
                                  0.7,
                                ),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                          if (displayDepartureDate.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              displayDepartureDate,
                              style: GoogleFonts.montserrat(
                                fontSize: 11.sp,
                                color: Appcolors.TitleTextColor.withOpacity(
                                  0.6,
                                ),
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    InkWell(
                      onTap: () {
                        // Pass the Full Object to Details Page
                        Get.toNamed(
                          '/jetDetails',
                          arguments: {
                            'aircraftName': displayTitle,
                            'aircraftId': charterData?.id,
                            'charterData': charterData,
                            'price': displayPrice,
                            'currency': displayCurrency,
                            'departureAirport': departureAirport,
                            'arrivalAirport': arrivalAirport,
                            'departureDate': departureDate,
                            'arrivalDate': arrivalDate,
                          },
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
                              'View Details',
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
