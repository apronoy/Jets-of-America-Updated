import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:jets_of_america/controllers/homeScreen/jetDetails_controler.dart';
import 'package:jets_of_america/controllers/homeScreen/jet_details_tab_Controler.dart';
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';
import 'package:jets_of_america/models/aircraft_availability.dart';
import 'package:jets_of_america/models/charter_aircraft.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/boking_section.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/specification_card.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/JetdetailsTabBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';

class JetDetails extends StatelessWidget {
  final JetdetailsControler imageController = Get.put(JetdetailsControler());
  final HomeControler homeController = Get.find<HomeControler>();

  JetDetails({super.key}) {
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      if (args['charterData'] is CharterAircraft) {
        final CharterAircraft data = args['charterData'];
        imageController.reset();
        final imgList = data.images.map((e) => e.media.path).toList();
        if (imgList.isNotEmpty) {
          imageController.images.assignAll(imgList);
          imageController.selectedImage.value = imgList.first;
        }
      } else if (args['availability'] is Availability) {
        final Availability avail = args['availability'];
        imageController.reset();

        // Use images from availability if available
        if (avail.images.isNotEmpty) {
          imageController.images.assignAll(avail.images);
          imageController.selectedImage.value = avail.images.first;
        } else {
          // Fallback: fetch generic images for this aircraft type
          imageController.fetchDetails(avail.aircraftType);
        }
      } else if (args['aircraftName'] != null) {
        imageController.fetchDetails(args['aircraftName']);
      }
    }
  }

  String _formatDateTime(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy HH:mm').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabBarController = Get.put(TabBarController());
    final args = Get.arguments as Map<String, dynamic>?;
    final CharterAircraft? passedData = args?['charterData'];
    final AircraftAvailability? availData = args?['aircraftData'];
    final Availability? emptyLegData = args?['availability'];

    if (emptyLegData != null) {
      // Update Overview with flight specific details
      final overviewText =
          "Empty Leg Flight Opportunity\n\n"
          "Departure: ${_formatDateTime(emptyLegData.fromDateUtc)}\n"
          "Arrival/Expires: ${_formatDateTime(emptyLegData.toDateUtc)}\n\n"
          "Route: ${emptyLegData.depAirport.city.name} (${emptyLegData.depAirportIcao}) to "
          "${emptyLegData.arrAirport.city.name} (${emptyLegData.arrivalAirportIcao})\n\n"
          "This ${emptyLegData.aircraftType} offers a luxurious experience for up to "
          "${emptyLegData.passengerCapacity} passengers.";

      // Use addPostFrameCallback to avoid updating state during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        tabBarController.updateOverview(overviewText);
      });
    } else if (args?['departureAirport'] != null &&
        args?['arrivalAirport'] != null) {
      // Round trip flight details
      final depAirport = args!['departureAirport'] as String;
      final arrAirport = args['arrivalAirport'] as String;
      final depDate = args['departureDate'] as String?;
      final arrDate = args['arrivalDate'] as String?;

      final aircraftName =
          passedData?.aircraftType.name ??
          args['aircraftName'] ??
          'This Aircraft';
      final capacity =
          passedData?.passengersMax.toString() ??
          availData?.passengerCapacity.toString() ??
          'multiple';

      String overviewText = "Flight Details\n\n";

      if (depDate != null && depDate.isNotEmpty) {
        overviewText += "Departure Date: $depDate\n";
      }

      if (arrDate != null && arrDate.isNotEmpty) {
        overviewText += "Return Date: $arrDate\n\n";
      } else {
        overviewText += "\n";
      }

      overviewText += "Route: $depAirport → $arrAirport\n\n";
      overviewText +=
          "$aircraftName offers a luxurious travel experience for up to $capacity passengers with premium amenities and exceptional service.";

      // Use addPostFrameCallback to avoid updating state during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        tabBarController.updateOverview(overviewText);
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              C_AppBar(showjet: false, shownotification: false),

              // Top Section (Loading / Image)
              Builder(
                builder: (context) {
                  if (passedData != null) {
                    return _buildMainImageStack();
                  } else {
                    return Obx(() {
                      if (homeController.isDetailsLoading.value) {
                        return SizedBox(
                          height: 320.h,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return _buildMainImageStack();
                    });
                  }
                },
              ),

              SizedBox(height: 30.h),

              // Thumbnails
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                child: Transform.translate(
                  offset: Offset(0, -32),
                  child: SizedBox(
                    height: 90.h,
                    child: Obx(
                      () => ListView.builder(
                        itemCount: imageController.images.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          final imagepath = imageController.images[index];
                          return _buildThumbnailImage(imagepath);
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Info Section
              Padding(
                padding: EdgeInsets.all(16.0.w),
                child: Builder(
                  builder: (context) {
                    if (passedData != null) {
                      return _buildInfoContent(
                        passedData,
                        availData,
                        args,
                        emptyLegData,
                      );
                    } else {
                      return Obx(() {
                        final details =
                            homeController.charterAircraftResults.isNotEmpty
                            ? homeController.charterAircraftResults.first
                            : null;
                        return _buildInfoContent(
                          details,
                          availData,
                          args,
                          emptyLegData,
                        );
                      });
                    }
                  },
                ),
              ),

              JetDetailsTabBar(),

              // Booking Section
              Builder(
                builder: (context) {
                  if (passedData != null) {
                    return _buildBookingSection(
                      passedData,
                      availData,
                      args,
                      emptyLegData,
                    );
                  } else {
                    return Obx(() {
                      final details =
                          homeController.charterAircraftResults.isNotEmpty
                          ? homeController.charterAircraftResults.first
                          : null;
                      return _buildBookingSection(
                        details,
                        availData,
                        args,
                        emptyLegData,
                      );
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainImageStack() {
    return SizedBox(
      width: double.infinity,
      height: 320.h,
      child: Stack(
        children: [
          _buildMainImage(),
          Positioned(
            right: 10.w,
            top: 10.h,
            child: Container(
              padding: EdgeInsets.all(5.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.r),
                color: Appcolors.TitleTextColor,
              ),
              child: Text(
                'Special Deal Available ',
                style: GoogleFonts.montserrat(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Appcolors.blackColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingSection(
    CharterAircraft? details,
    AircraftAvailability? availData,
    Map<String, dynamic>? args,
    Availability? emptyLegData,
  ) {
    int priceValue = 0;
    String currency = 'USD';
    String? aircraftId;
    String type = "charter";
    List<Map<String, dynamic>>? legs;

    if (details != null) {
      priceValue = details.estimatedPrice?.toInt() ?? 0;
      currency = details.currencyCode ?? 'USD';
      aircraftId = details.id.toString();
      type = "charter";
      legs = homeController.getCurrentLegs(overridePax: details.passengersMax);
    } else if (availData != null) {
      priceValue = availData.price.toInt();
      currency = availData.currencyCode;
      aircraftId = availData.id.toString();
      type = "availability";
    } else if (emptyLegData != null) {
      priceValue = emptyLegData.price.toInt();
      currency = emptyLegData.currencyCode;
      aircraftId = emptyLegData.id.toString();
      type = "empty_legs";
    } else if (args?['price'] != null) {
      final p = args!['price'];
      if (p is num) {
        priceValue = p.toInt();
      } else if (p is String) {
        final cleaned = p.replaceAll(RegExp(r'[^0-9\.]'), '');
        priceValue = double.tryParse(cleaned)?.toInt() ?? 0;
      }
      currency = args['currency'] ?? 'USD';
      aircraftId = args['aircraftId']?.toString();
      type = "charter";
      legs = homeController.getCurrentLegs(overridePax: details?.passengersMax);
    }

    print(
      "Booking Section Prep - Type: $type, ID: $aircraftId, Price: $priceValue, Legs: ${legs?.length ?? 0}",
    );

    return booking_Section(
      price: priceValue > 0 ? '$currency $priceValue' : null,
      aircraftId: aircraftId,
      type: type,
      currencyCode: currency,
      legs: legs,
    );
  }

  Widget _buildInfoContent(
    CharterAircraft? details,
    AircraftAvailability? availData,
    Map<String, dynamic>? args,
    Availability? emptyLegData,
  ) {
    final displayName =
        details?.aircraftType.name ??
        availData?.aircraftType ??
        emptyLegData?.aircraftType ??
        args?['aircraftName'] ??
        'Unknown Aircraft';

    final displaySubtitle = details != null
        ? 'YOM ${details.yearOfProduction} • Ref: ${details.registrationNumber}'
        : emptyLegData != null
        ? '${emptyLegData.passengerCapacity} PAX • Empty Leg'
        : 'Ultra long Range'; // Fallback

    final capacity =
        details?.passengersMax.toString() ??
        availData?.passengerCapacity.toString() ??
        emptyLegData?.passengerCapacity.toString() ??
        '16';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayName,
          style: GoogleFonts.playfairDisplay(
            fontSize: 26.sp,
            fontWeight: FontWeight.w700,
            color: Appcolors.TitleTextColor,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          displaySubtitle,
          style: GoogleFonts.montserrat(
            fontSize: 18.sp,
            fontWeight: FontWeight.w400,
            color: Appcolors.TitleTextColor.withOpacity(0.5),
          ),
        ),
        SizedBox(height: 10.sp),
        Row(
          children: [
            jet_details_specification_card(
              iconpath: 'assets/icons/person_icon.svg',
              title: 'Capacity',
              capacity: capacity,
            ),
            SizedBox(width: 10.w),
            jet_details_specification_card(
              iconpath: 'assets/icons/world.svg',
              title: 'Range',
              capacity:
                  '4000 km', // Dynamic data not available for empty legs in this model
            ),
            SizedBox(width: 10.w),
            jet_details_specification_card(
              iconpath: 'assets/icons/airplan.svg',
              title: 'Crew',
              capacity: '2 pilots',
            ),
          ],
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _buildMainImage() {
    return Obx(() {
      final imagePath = imageController.selectedImage.value;
      if (imagePath.startsWith('http')) {
        return NetworkService.instance.loadImage(
          url: imagePath,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 320.h,
          errorWidget: const Center(child: Text('Image error')),
        );
      } else {
        return Image.asset(
          imagePath,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 320.h,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              'assets/images/homePage/5.png',
              fit: BoxFit.cover,
            );
          },
        );
      }
    });
  }

  Widget _buildThumbnailImage(String imagePath) {
    return Obx(
      () => GestureDetector(
        onTap: () => imageController.setselectedImage(imagePath),
        child: Container(
          height: 80.h,
          width: 100.w,
          margin: EdgeInsets.symmetric(horizontal: 5.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            border: imageController.selectedImage.value == imagePath
                ? Border.all(color: Appcolors.selectedImage)
                : Border.all(color: Colors.transparent),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: imagePath.startsWith('http')
                ? NetworkService.instance.loadImage(
                    url: imagePath,
                    fit: BoxFit.cover,
                  )
                : Image.asset(imagePath, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
