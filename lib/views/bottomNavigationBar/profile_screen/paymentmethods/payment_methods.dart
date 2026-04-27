import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/controllers/booked_flight_controller.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/models/booked_flight_model.dart';
import 'package:jets_of_america/widgets/flight_card.dart';
import 'package:intl/intl.dart';

class Booked_flight extends StatelessWidget {
  Booked_flight({super.key});

  final BookedFlightController controller = Get.put(BookedFlightController());

  @override
  Widget build(BuildContext context) {
    controller.fetchBookedFlights();
    return Scaffold(
      backgroundColor: Colors.black, // Assuming dark theme background
      body: RefreshIndicator(
        child: SafeArea(
          child: Column(
            children: [
              C_AppBar(showjet: false, shownotification: false),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 5.h),
                child: Text(
                  'My Flights',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    color: Appcolors.whiteColor,
                  ),
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.bookedFlights.isEmpty) {
                    return Center(
                      child: Text(
                        "No flights found",
                        style: GoogleFonts.montserrat(
                          fontSize: 16.sp,
                          color: Appcolors.TitleTextColor.withOpacity(0.6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    itemCount: controller.bookedFlights.length,
                    itemBuilder: (context, index) {
                      final flight = controller.bookedFlights[index];
                      return FlightCard(flight: flight);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        onRefresh: () async {
          controller.fetchBookedFlights();
        },
      ),
    );
  }
}
