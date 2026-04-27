import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/inside_jets/privacyPolicy.dart';

import 'package:jets_of_america/controllers/paymentProcess/paymentProcessControler.dart';

class JetShareDetails extends StatelessWidget {
  const JetShareDetails({super.key});

  String _getAircraftName(Availability availability) {
    if (availability.aircraftType.isNotEmpty &&
        availability.aircraftType.toLowerCase() != 'unknown' &&
        availability.aircraftType.toLowerCase() != 'unknown aircraft') {
      return availability.aircraftType;
    }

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

  Future<void> _handleJoinFlight(
    BuildContext context,
    PaymentControler paymentController,
    Availability availability,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    final storedToken = GetStorage().read('accessToken');

    if (user != null ||
        (storedToken != null && storedToken.toString().isNotEmpty)) {
      final bookingData = {
        "availability_id": availability.id.toString(),
        "type": "availability",
        "aircraft_id": availability.id,
        "price": availability.price.toInt().toString(),
        "currency_code": availability.currencyCode.toLowerCase(),
      };
      paymentController.Makepayment(bookingData);
      return;
    }

    final result = await Get.toNamed(
      '/loginScreen',
      arguments: {'returnToPrevious': true},
    );

    if (result == true) {
      final bookingData = {
        "availability_id": availability.id.toString(),
        "type": "availability",
        "aircraft_id": availability.id,
        "price": availability.price.toInt().toString(),
        "currency_code": availability.currencyCode.toLowerCase(),
      };
      paymentController.Makepayment(bookingData);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the availability data from navigation arguments
    final Availability? availability = Get.arguments as Availability?;

    if (availability == null) {
      return Scaffold(body: Center(child: Text('No flight data available')));
    }

    // Calculate pricing
    final originalPrice = availability.price * 1.3;
    final savings = originalPrice - availability.price;

    // Get image URL
    final imageUrl = availability.images.isNotEmpty
        ? availability.images.first
        : 'assets/images/homePage/5.png';

    // Get aircraft name
    final aircraftName = _getAircraftName(availability);
    final PaymentControler paymentController = Get.put(PaymentControler());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: false, shownotification: false),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 240,
                          width: double.maxFinite,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.grey.shade800,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15.r),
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

                        Container(
                          height: 240,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(.7),
                              ],
                            ),
                          ),
                        ),

                        Positioned(
                          left: 16,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Tag(
                                text: "Light Jet",
                                bg: Colors.white,
                                textColor: Colors.black,
                              ),
                              SizedBox(height: 8),
                              Text(
                                aircraftName,
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 26.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/person_icon.svg',
                                    height: 25.h,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "${availability.passengerCapacity} Seats available",
                                    style: GoogleFonts.montserrat(
                                      color: Color(0xffCBD5E1),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // const Positioned(
                        //   top: 12,
                        //   right: 12,
                        //   child: _Tag(
                        //     text: "Save 75%",
                        //     bg: Color(0xff22C55E),
                        //     textColor: Colors.white,
                        //   ),
                        // ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _Card(
                      child: Column(
                        children: [
                          _RouteRow(availability: availability),
                          const Divider(color: Color(0xff334155)),
                          _DateRow(availability: availability),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    _YellowCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "\$ Booking Summary",
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10),
                          _PriceRow(
                            label: "Full charter price",
                            value:
                                "${availability.currencyCode} ${originalPrice.toInt()}",
                            strike: true,
                          ),
                          _PriceRow(
                            label: "Price per person",
                            value:
                                "${availability.currencyCode} ${availability.price.toInt()}",
                          ),
                          Divider(),
                          _PriceRow(
                            label: "Your Savings",
                            value:
                                "${availability.currencyCode} ${savings.toInt()}",
                            green: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // const SizedBox(height: 120),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Total per Person", style: _muted),
                                SizedBox(height: 4),
                                Text(
                                  "${availability.currencyCode} ${availability.price.toInt()}",
                                  style: GoogleFonts.montserrat(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            // _Tag(
                            //   text: "75% OFF",
                            //   bg: Color(0xff22C55E),
                            //   textColor: Colors.white,
                            // ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Obx(
                              () => Checkbox(
                                value: paymentController.isChecked.value,
                                onChanged: (bool? value) {
                                  paymentController.isChecked.value =
                                      value ?? false;
                                },
                                activeColor: Colors.white,
                                checkColor: Colors.black,
                              ),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'I agree to ',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Privacy Policy',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  PrivacyPolicyPage(),
                                            ),
                                          );
                                        },
                                    ),
                                    TextSpan(
                                      text: ' and Terms of Conditions',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: Obx(() {
                            return ElevatedButton(
                              onPressed:
                                  paymentController.isloading.value ||
                                      !paymentController.isChecked.value
                                  ? null
                                  : () async {
                                      await _handleJoinFlight(
                                        context,
                                        paymentController,
                                        availability,
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                disabledBackgroundColor: Colors.grey,
                              ),
                              child: paymentController.isloading.value
                                  ? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                  : Text(
                                      "Join This Flight",
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // bottomSheet: Container(
      //   height: MediaQuery.of(context).size.height * 0.2,
      //   padding: const EdgeInsets.all(16),
      //   decoration: const BoxDecoration(
      //     color: Color(0xff020617),
      //     border: Border(top: BorderSide(color: Color(0xff334155))),
      //   ),
      //   child: Column(
      //     children: [
      //       Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           Column(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Text("Total per Person", style: _muted),
      //               SizedBox(height: 4),
      //               Text(
      //                 "${availability.currencyCode} ${availability.price.toInt()}",
      //                 style: GoogleFonts.montserrat(
      //                   fontSize: 22,
      //                   fontWeight: FontWeight.bold,
      //                   color: Colors.white,
      //                 ),
      //               ),
      //             ],
      //           ),
      //           // _Tag(
      //           //   text: "75% OFF",
      //           //   bg: Color(0xff22C55E),
      //           //   textColor: Colors.white,
      //           // ),
      //         ],
      //       ),
      //       const SizedBox(height: 12),
      //       Row(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           Obx(
      //             () => Checkbox(
      //               value: paymentController.isChecked.value,
      //               onChanged: (bool? value) {
      //                 paymentController.isChecked.value = value ?? false;
      //               },
      //               activeColor: Colors.white,
      //               checkColor: Colors.black,
      //             ),
      //           ),
      //           Expanded(
      //             child: RichText(
      //               text: TextSpan(
      //                 children: [
      //                   TextSpan(
      //                     text: 'I agree to ',
      //                     style: GoogleFonts.montserrat(
      //                       fontSize: 14,
      //                       color: Colors.white,
      //                     ),
      //                   ),
      //                   TextSpan(
      //                     text: 'Privacy Policy',
      //                     style: GoogleFonts.montserrat(
      //                       fontSize: 14,
      //                       color: Colors.blue,
      //                       decoration: TextDecoration.underline,
      //                     ),
      //                     recognizer: TapGestureRecognizer()
      //                       ..onTap = () {
      //                         Navigator.push(
      //                           context,
      //                           MaterialPageRoute(
      //                             builder: (context) => PrivacyPolicyPage(),
      //                           ),
      //                         );
      //                       },
      //                   ),
      //                   TextSpan(
      //                     text: ' and Terms of Conditions',
      //                     style: GoogleFonts.montserrat(
      //                       fontSize: 14,
      //                       color: Colors.white,
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //       const SizedBox(height: 12),
      //       SizedBox(
      //         width: double.infinity,
      //         child: Obx(() {
      //           return ElevatedButton(
      //             onPressed:
      //                 paymentController.isloading.value ||
      //                     !paymentController.isChecked.value
      //                 ? null
      //                 : () {
      //                     paymentController.Makepayment(
      //                       availability.id.toString(),
      //                     );
      //                   },
      //             style: ElevatedButton.styleFrom(
      //               backgroundColor: Colors.white,
      //               foregroundColor: Colors.black,
      //               shape: RoundedRectangleBorder(
      //                 borderRadius: BorderRadius.circular(10),
      //               ),
      //               disabledBackgroundColor: Colors.grey,
      //             ),
      //             child: paymentController.isloading.value
      //                 ? SizedBox(
      //                     height: 20,
      //                     width: 20,
      //                     child: CircularProgressIndicator(
      //                       strokeWidth: 2,
      //                       color: Colors.black,
      //                     ),
      //                   )
      //                 : Text(
      //                     "Join This Flight",
      //                     style: GoogleFonts.montserrat(
      //                       fontWeight: FontWeight.bold,
      //                     ),
      //                   ),
      //           );
      //         }),
      //       ),
      //     ],
      //   ),
      // ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 35.w),
          const Icon(Icons.circle, size: 6, color: Color(0xffCBD5E1)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: _muted)),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool strike;
  final bool green;

  const _PriceRow({
    required this.label,
    required this.value,
    this.strike = false,
    this.green = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.playfairDisplay(
              color: green ? const Color(0xff22C55E) : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final Availability availability;

  const _RouteRow({required this.availability});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _LocationColumn(
          title: "From",
          value:
              "${availability.depAirport.city.name} (${availability.depAirportIcao})",
        ),
        SvgPicture.asset('assets/icons/fly_icon.svg', height: 25.h),
        _LocationColumn(
          title: "To",
          value:
              "${availability.arrAirport.city.name} (${availability.arrivalAirportIcao})",
        ),
      ],
    );
  }
}

class _DateRow extends StatelessWidget {
  final Availability availability;

  const _DateRow({required this.availability});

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

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _InfoColumn(
          icon: Icons.calendar_today,
          title: "Departure",
          value: _formatDate(availability.fromDateUtc),
        ),
        _InfoColumn(
          icon: Icons.access_time,
          title: "Time Window",
          value: "${_formatTime(availability.fromDateUtc)} ±2 hours",
        ),
      ],
    );
  }
}

class _LocationColumn extends StatelessWidget {
  final String title;
  final String value;

  const _LocationColumn({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _muted),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoColumn({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(title, style: _muted),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

const _muted = TextStyle(color: Color(0xffCBD5E1));
const _title = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: Colors.white,
);

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xff334155)),
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xff020617),
      ),
      child: child,
    );
  }
}

class _YellowCard extends StatelessWidget {
  final Widget child;
  const _YellowCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffFACC15).withOpacity(.08),
        border: Border.all(color: const Color(0xff334155)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color textColor;
  const _Tag({required this.text, required this.bg, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
