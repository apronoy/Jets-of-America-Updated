import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/models/booked_flight_model.dart';
import 'package:intl/intl.dart';

class FlightCard extends StatelessWidget {
  final BookedFlight flight;

  const FlightCard({Key? key, required this.flight}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine status color
    Color statusColor;
    Color statusBgColor;
    String status = flight.status.toLowerCase();

    if (status == 'confirmed') {
      statusColor = Colors.green;
      statusBgColor = Colors.green.withOpacity(0.2);
    } else if (status == 'pending') {
      statusColor = Colors.orange;
      statusBgColor = Colors.orange.withOpacity(0.2);
    } else if (status == 'canceled' || status == 'cancelled') {
      statusColor = Colors.red;
      statusBgColor = Colors.red.withOpacity(0.2);
    } else {
      statusColor = Colors.grey;
      statusBgColor = Colors.grey.withOpacity(0.2);
    }

    final double priceVal = double.tryParse(flight.amount) ?? 0.0;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Appcolors.loginForegroundColor, // Using a box/card color
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Appcolors.profileContainerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  flight.status.toUpperCase(),
                  style: GoogleFonts.montserrat(
                    fontSize: 10.sp,
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${flight.currency} ${priceVal.toStringAsFixed(0)}',
                style: GoogleFonts.montserrat(
                  fontSize: 16.sp,
                  color: Appcolors.whiteColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flight.flightData.depAirport?.cityName ?? 'Departure',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18.sp,
                        color: Appcolors.whiteColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      flight.flightData.depAirport?.iata ?? '',
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Appcolors.whiteColor.withOpacity(0.8),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(flight.flightData.fromDateUtc),
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        color: Appcolors.whiteColor.withOpacity(0.6),
                      ),
                    ),

                    Text(
                      _formatTime(flight.flightData.fromDateUtc),
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        color: Appcolors.whiteColor.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.flight_takeoff,
                color: Appcolors.homeTabBar,
                size: 24.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      flight.flightData.arrAirport?.cityName ?? 'Arrival',
                      textAlign: TextAlign.end,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18.sp,
                        color: Appcolors.whiteColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      flight.flightData.arrAirport?.iata ?? '',
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Appcolors.whiteColor.withOpacity(0.8),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _formatDate(flight.flightData.toDateUtc),
                      textAlign: TextAlign.end,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        color: Appcolors.whiteColor.withOpacity(0.6),
                      ),
                    ),

                    Text(
                      _formatTime(flight.flightData.toDateUtc),
                      textAlign: TextAlign.end,
                      style: GoogleFonts.montserrat(
                        fontSize: 12.sp,
                        color: Appcolors.whiteColor.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: Appcolors.whiteColor.withOpacity(0.1)),
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(
                Icons.airplanemode_active,
                color: Appcolors.whiteColor.withOpacity(0.7),
                size: 16.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                flight.flightData.aircraftType,
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  color: Appcolors.whiteColor.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(String dateTimeStr) {
    try {
      if (dateTimeStr.isEmpty) return "";
      final dateTime = DateTime.parse(dateTimeStr);
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return "";
    }
  }

  String _formatDate(String dateTimeStr) {
    try {
      if (dateTimeStr.isEmpty) return "Date TBD";
      final dateTime = DateTime.parse(dateTimeStr);
      return DateFormat('EEE, MMM d, y').format(dateTime);
    } catch (e) {
      return "Date TBD";
    }
  }
}
