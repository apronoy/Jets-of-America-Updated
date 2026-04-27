import 'package:flutter/material.dart';
import 'package:jets_of_america/services/network_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/controllers/profileScreen/profile_controler.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/editprofile/editprofile.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/paymentmethods/payment_methods.dart';
import 'package:jets_of_america/views/bottomNavigationBar/profile_screen/settings/settings.dart';
import 'package:jets_of_america/services/authentication/auth_service.dart';
import 'package:jets_of_america/controllers/authentication/loginControler/login_Controler.dart';
import 'package:jets_of_america/controllers/booked_flight_controller.dart';
import 'package:jets_of_america/models/booked_flight_model.dart';
import 'package:jets_of_america/widgets/flight_card.dart';

class Profile extends StatelessWidget {
  Profile({super.key});
  final controler = Get.put(ProfileControler());
  final bookedFlightController = Get.put(BookedFlightController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Appcolors.splashBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Appcolors.iconColor),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Obx(() {
                                final loginController =
                                    Get.find<LoginController>();
                                String displayImage =
                                    controler.userimage.value.isNotEmpty
                                    ? controler.userimage.value
                                    : loginController.userImage.value;
                                return CircleAvatar(
                                  radius: 50.r,
                                  backgroundColor: Appcolors.blackColor,
                                  child: displayImage.isNotEmpty
                                      ? ClipOval(
                                          child: NetworkService.instance
                                              .loadImage(
                                                url: displayImage,
                                                width: 100.r,
                                                height: 100.r,
                                                fit: BoxFit.cover,
                                              ),
                                        )
                                      : null,
                                );
                              }),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Obx(() {
                                  final loginController =
                                      Get.find<LoginController>();
                                  String displayName =
                                      controler.userName.value.isNotEmpty
                                      ? controler.userName.value
                                      : loginController.userName.value;
                                  return Text(
                                    displayName.isNotEmpty
                                        ? displayName
                                        : 'Not Logged In',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Appcolors.whiteColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  );
                                }),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Obx(() {
                            final loginController = Get.find<LoginController>();
                            String displayEmail =
                                controler.userEmail.value.isNotEmpty
                                ? controler.userEmail.value
                                : loginController.userEmail.value;
                            return _InfoRow(
                              icon: Icons.email,
                              text: displayEmail.isNotEmpty ? displayEmail : '',
                            );
                          }),
                          SizedBox(height: 10.h),
                          Obx(() {
                            final loginController = Get.find<LoginController>();
                            String displayPhone =
                                controler.userphone.value.isNotEmpty
                                ? controler.userphone.value
                                : loginController.userphone.value;
                            return _InfoRow(
                              icon: Icons.phone,
                              text: displayPhone.isNotEmpty ? displayPhone : '',
                            );
                          }),

                          // SizedBox(height: 6),
                          // _InfoRow(
                          //   icon: Icons.calendar_today,
                          //   text: '7 January 2005',
                          // ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Stats
                    // Stats
                    Obx(
                      () => Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              value: bookedFlightController.confirmedCount
                                  .toString(),
                              label: 'Total Flight',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              value: bookedFlightController.pendingCount
                                  .toString(),
                              label: 'Pending',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Menu
                    _MenuTile(
                      icon: Icons.edit,
                      title: 'Edit Profile',
                      ontap: () {
                        Get.to(EditProfileScreen());
                        print('this is edit page ');
                      },
                    ),
                    const SizedBox(height: 10),
                    _MenuTile(
                      ontap: () {
                        Get.to(Booked_flight());
                      },
                      icon: Icons.airplane_ticket,
                      title: 'Booked Flights',
                    ),
                    const SizedBox(height: 10),
                    _MenuTile(
                      icon: Icons.settings,
                      title: 'Settings',
                      ontap: () {
                        Get.to(SettingsPage());
                      },
                    ),
                    const SizedBox(height: 10),
                    _MenuTile(
                      ontap: () {
                        Get.defaultDialog(
                          title: "Logout",
                          middleText: "Are you sure you want to logout?",
                          textConfirm: "Yes",
                          textCancel: "No",
                          confirmTextColor: Colors.black,
                          buttonColor: Appcolors.whiteColor,
                          onConfirm: () async {
                            await AuthService().signOut();
                            Get.find<LoginController>().logout();
                            Get.back(); // Close dialog
                            Get.offAllNamed('/loginScreen');
                            Get.snackbar(
                              "Logged Out",
                              "Logged out successfully",
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                            );
                          },
                        );
                      },
                      icon: Icons.logout,
                      title: 'Log Out',
                      color: Colors.redAccent,
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      child: Obx(
                        () => Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Appcolors.browsePlaneDorder,
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(color: Appcolors.iconColor),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  _TabItem(title: 'Upcomming', index: 0),
                                  _TabItem(title: 'Jet Share', index: 1),
                                  _TabItem(title: 'Past', index: 2),
                                ],
                              ),
                            ),
                            SizedBox(height: 10.h),
                            if (controler.selectedInd.value == 0) ...[
                              _buildFlightTab(
                                bookedFlightController.confirmedFlights,
                                'No Upcoming Flights',
                                'Start planning your next journey',
                                'assets/icons/airplan.svg',
                              ),
                            ] else if (controler.selectedInd.value == 1) ...[
                              profile_tabBar(
                                'No Data Recorded',
                                'Start planning your next journey',
                                'assets/icons/book_icon.svg',
                              ),
                            ] else if (controler.selectedInd.value == 2) ...[
                              _buildFlightTab(
                                bookedFlightController.canceledFlights,
                                'No Past History',
                                'Start planning your next journey',
                                'assets/icons/world.svg',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _TabItem({required String title, required int index}) {
    final isSelected = controler.selectedInd.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controler.changeTab(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Appcolors.blackColor : Colors.transparent,
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.montserrat(
                fontSize: 14.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? Appcolors.whiteColor
                    : Appcolors.whiteColor.withOpacity(0.7),
              ),
            ),
          ),
        ),
      ),
    );
  }

  profile_tabBar(String title, String subtitle, String iconurl) {
    return SizedBox(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 15.h),
            child: SvgPicture.asset(
              iconurl,
              height: 35.h,
              color: Appcolors.TitleTextColor,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 24.sp,
              color: Appcolors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            subtitle,
            style: GoogleFonts.montserrat(
              fontSize: 18.sp,
              color: Appcolors.whiteColor,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 15.h),

          // GestureDetector(
          //   onTap: () {
          //     Get.toNamed('home');
          //   },
          //   child: Container(
          //     padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          //     decoration: BoxDecoration(
          //       color: Appcolors.whiteColor,
          //       borderRadius: BorderRadius.circular(10.r),
          //     ),
          //     child: Text(
          //       'Book Flight',
          //       style: GoogleFonts.montserrat(
          //         fontSize: 20.sp,
          //         fontWeight: FontWeight.w600,
          //         color: Appcolors.blackColor,
          //       ),
          //     ),
          //   ),
          // ),
          SizedBox(height: 15.h),
        ],
      ),
    );
  }

  Widget _buildFlightTab(
    List<BookedFlight> flights,
    String emptyTitle,
    String emptySubtitle,
    String iconUrl,
  ) {
    if (flights.isEmpty) {
      return profile_tabBar(emptyTitle, emptySubtitle, iconUrl);
    }
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: flights.length,
      itemBuilder: (context, index) {
        return FlightCard(flight: flights[index]);
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.h, color: Colors.white70),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: Appcolors.whiteColor.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.h,
      decoration: BoxDecoration(
        color: Appcolors.splashBackground,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Appcolors.profileContainerBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Appcolors.whiteColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback ontap;
  const _MenuTile({
    required this.icon,
    required this.title,
    this.color,
    required this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Appcolors.splashBackground,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Appcolors.profileContainerBorder),
      ),
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.white),
        title: Text(
          title,
          style: GoogleFonts.montserrat(color: color ?? Colors.white),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: ontap,
      ),
    );
  }
}
