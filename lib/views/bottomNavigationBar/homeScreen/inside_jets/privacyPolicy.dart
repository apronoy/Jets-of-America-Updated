import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
          style: GoogleFonts.montserrat(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white, // Changed text color to white
          ),
        ),
        backgroundColor: Colors.transparent, // Transparent app bar
        elevation: 0, // No shadow
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jet Of America (“we,” “our,” or “us”) respects your privacy and is committed to protecting your personal information. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use the Jet Of America mobile application and related services.',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n1. Information We Collect',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We may collect the following types of information:\n\n'
                'a. Personal Information\n'
                'When you use the app, we may collect:\n'
                '• Name\n'
                '• Email address\n'
                '• Phone number\n'
                '• Payment-related information (processed securely by third-party payment providers)\n\n'
                'b. Usage Data\n'
                'We may collect information about how the app is accessed and used, such as:\n'
                '• Device type and operating system\n'
                '• App interactions and features used\n'
                '• IP address and general location (non-precise)\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n2. How We Use Your Information',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We use your information to:\n'
                '• Provide and operate the Jet Of America platform\n'
                '• Facilitate booking requests and user communication\n'
                '• Improve app functionality and user experience\n'
                '• Ensure security, fraud prevention, and compliance\n'
                '• Communicate important updates or support messages\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n3. Payments',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'Jet Of America does not store your full payment card details.\n'
                'All payments are processed securely by trusted third-party payment processors that comply with industry security standards.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n4. Data Sharing and Disclosure',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We do not sell your personal data.\n'
                'We may share limited information with:\n'
                '• Third-party service providers (e.g., payment processors, cloud hosting, analytics)\n'
                '• Aircraft operators, only as necessary to process a booking request\n'
                '• Legal authorities, if required by law or to protect our rights\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n5. Data Retention',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We retain personal information only for as long as necessary to:\n'
                '• Provide our services\n'
                '• Comply with legal obligations\n'
                '• Resolve disputes\n'
                '• Enforce agreements\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n6. Data Security',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We implement reasonable administrative, technical, and physical safeguards to protect your information.\n'
                'However, no method of transmission over the internet is 100% secure.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n7. User Rights',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'Depending on your location, you may have the right to:\n'
                '• Access your personal information\n'
                '• Request correction or deletion of your data\n'
                '• Withdraw consent where applicable\n'
                'Requests can be made by contacting us directly.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n8. Children’s Privacy',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'Jet Of America is not intended for users under the age of 18.\n'
                'We do not knowingly collect personal information from children.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n9. Third-Party Links',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'The app may contain links to third-party websites or services.\n'
                'We are not responsible for the privacy practices of those third parties.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n10. Changes to This Policy',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'We may update this Privacy Policy from time to time.\n'
                'Any changes will be posted within the app or on our website with an updated effective date.\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 10),
              Text(
                '\n11. Contact Us',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'If you have any questions about this Privacy Policy, please contact us:\n'
                'Jet Of America\n'
                'Email: support@jetofamerica.com\n'
                'Website: https://www.jetofamerica.com\n',
                style: GoogleFonts.montserrat(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white, // Changed text color to white
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
