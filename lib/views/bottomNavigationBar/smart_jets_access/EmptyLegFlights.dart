import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:jets_of_america/controllers/smartJetAccess/empty_leg_flights_controller.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/smart_jets_access/widgets/smart_jet_access_card.dart';

class EmptyLegFlights extends StatelessWidget {
  EmptyLegFlights({super.key});

  final EmptyLegFlightsController controller = Get.put(
    EmptyLegFlightsController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: true, shownotification: true),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Appcolors.whiteColor,
                    ),
                  );
                }

                if (controller.emptyLegs.isEmpty) {
                  return Center(
                    child: Text(
                      "No empty leg flights available",
                      style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 20.h,
                  ),
                  itemCount: controller.emptyLegs.length,
                  separatorBuilder: (context, index) => SizedBox(height: 20.h),
                  itemBuilder: (context, index) {
                    final flight = controller.emptyLegs[index];
                    return SmartJetAccessCard(availability: flight);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
