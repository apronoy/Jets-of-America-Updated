import 'package:flutter/material.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/get_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/jet_details.dart';
import 'package:jets_of_america/models/aircraft_availability.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';

class Aircarft_Card extends StatelessWidget {
  final String? aircarftName;
  final String? aircarftImage;
  final String? aircarftRange;
  final int? aircarftPrice;
  final bool deal;
  final AircraftAvailability? aircraftData;
  final Availability? availabilityData; // Add Smart Jet Access data

  const Aircarft_Card({
    super.key,
    this.aircarftName = 'Gulfstream G650',
    this.aircarftImage = 'assets/images/homePage/5.png',
    this.aircarftRange = 'Ultra Long Range',
    this.aircarftPrice = 1700,
    this.deal = true,
    this.aircraftData,
    this.availabilityData, // Add to constructor
  });

  @override
  Widget build(BuildContext context) {
    // Priority: availabilityData > aircraftData > defaults
    final displayName =
        availabilityData?.aircraftType ??
        aircraftData?.aircraftType ??
        aircarftName ??
        'Gulfstream G650';

    // Use network image from availabilityData if available
    final String? networkImage =
        availabilityData != null && availabilityData!.images.isNotEmpty
        ? availabilityData!.images.first
        : null;

    final displayRange = availabilityData != null
        ? '${availabilityData!.depAirport.city.name} → ${availabilityData!.arrAirport.city.name}'
        : aircraftData != null
        ? '${aircraftData!.depAirport.city.name} → ${aircraftData!.arrAirport.city.name}'
        : (aircarftRange ?? 'Ultra Long Range');

    final displayPrice =
        availabilityData?.price.toInt() ??
        aircraftData?.price.toInt() ??
        aircarftPrice ??
        1700;

    final displayCurrency =
        availabilityData?.currencyCode ?? aircraftData?.currencyCode ?? 'USD';

    final showDeal = availabilityData == null && aircraftData == null
        ? deal
        : false; // Only show deal for demo cards

    final passengerInfo =
        availabilityData?.comment ?? aircraftData?.comment ?? '';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Appcolors.iconColor),
        ),
        child: GestureDetector(
          onTap: () {
            if (availabilityData != null) {
              Get.to(
                () => JetDetails(),
                arguments: {'availability': availabilityData},
              );
            } else {
              Get.to(() => JetDetails());
            }
          },
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Stack(
                  children: [
                    SizedBox(
                      height: 150.h,
                      width: 200.w,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: networkImage != null
                            ? NetworkService.instance.loadImage(
                                url: networkImage,
                                height: 130.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorWidget: Image.asset(
                                  aircarftImage ??
                                      'assets/images/homePage/5.png',
                                  height: 130.h,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Image.asset(
                                aircarftImage ?? 'assets/images/homePage/5.png',
                                height: 130.h,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    // showDeal
                    //     ? Positioned(
                    //         top: 5.h,
                    //         right: 5.w,
                    //         child: Container(
                    //           padding: EdgeInsets.symmetric(
                    //             horizontal: 10.r,
                    //             vertical: 3.r,
                    //           ),
                    //           decoration: BoxDecoration(
                    //             color: Appcolors.TitleTextColor,
                    //             borderRadius: BorderRadius.circular(5.r),
                    //           ),
                    //           child: Text(
                    //             'Deal',
                    //             style: GoogleFonts.montserrat(
                    //               fontSize: 14.sp,
                    //               fontWeight: FontWeight.w600,
                    //               color: Appcolors.blackColor,
                    //             ),
                    //           ),
                    //         ),
                    //       )
                    //     : SizedBox(),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 10.0.r,
                    left: 15.0.r,
                    right: 5.r,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: GoogleFonts.montserrat(
                          fontSize: 18.sp,
                          color: Appcolors.TitleTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        displayRange,
                        style: GoogleFonts.montserrat(
                          fontSize: 14.sp,
                          color: Appcolors.TitleTextColor,
                          fontWeight: FontWeight.w300,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Text(
                            'From',
                            style: GoogleFonts.montserrat(
                              fontSize: 16.sp,
                              color: Appcolors.TitleTextColor,
                              fontWeight: FontWeight.w300,
                            ),
                          ),

                          SizedBox(
                            height: 15,
                            child: Icon(
                              Icons.arrow_forward,
                              color: Appcolors.whiteColor.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 5.h),
                      Row(
                        children: [
                          Text(
                            displayCurrency == 'USD'
                                ? '\$$displayPrice'
                                : '$displayCurrency $displayPrice',
                            style: GoogleFonts.montserrat(
                              fontSize: 18.sp,
                              color: Appcolors.TitleTextColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (passengerInfo.isNotEmpty) ...[
                            SizedBox(width: 8.w),
                            Text(
                              '• $passengerInfo',
                              style: GoogleFonts.montserrat(
                                fontSize: 12.sp,
                                color: Appcolors.TitleTextColor.withOpacity(
                                  0.7,
                                ),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
