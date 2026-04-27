import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jets_of_america/controllers/paymentProcess/paymentProcessControler.dart';
import 'package:jets_of_america/utils/appColors.dart';
import 'package:jets_of_america/views/bottomNavigationBar/homeScreen/widgets/appBar.dart';

class BookingPage extends StatelessWidget {
  BookingPage({super.key});

  final BookingController controller = Get.put(BookingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            C_AppBar(showjet: false, shownotification: false),

            const SizedBox(height: 25),
            Padding(
              padding: const EdgeInsets.only(left: 45),
              child: Obx(() => _stepProgress()),
            ),

            const SizedBox(height: 20),

            // PAGES
            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.currentStep.value,
                  children: const [
                    _FlightPage(),
                    _PassengerPage(),
                    _PaymentPage(),
                    _DonePage(),
                  ],
                ),
              ),
            ),

            // BUTTONS
            Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(() => _buttons()),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _stepProgress() {
    return Row(
      children: List.generate(4, (index) {
        final active = index <= controller.currentStep.value;
        return Expanded(
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? Colors.white : Colors.transparent,
                  border: Border.all(
                    color: active ? Colors.white : Colors.grey,
                  ),
                ),
                child: active
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
              ),
              if (index != 3)
                Expanded(
                  child: Container(
                    height: 2,
                    color: index < controller.currentStep.value
                        ? Colors.white
                        : Colors.grey,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  
Widget _buttons() {
   
  if (controller.isLast) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.r)
          )
        ),
        onPressed: () {
                      Get.offAllNamed('/home');
    
        },
        child:  Text("Done",style: GoogleFonts.montserrat(color: Appcolors.blackColor,fontWeight: FontWeight.w400)),
      ),
    );
  }

 
  return Container(
    padding: EdgeInsets.only(top: 20.h),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: Appcolors.whiteColor)),
      borderRadius: BorderRadius.circular(10)
    ),
    child: Row(
      children: [
        
        if (controller.currentStep.value > 0)
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.r))
              ),
              onPressed: controller.back,
              child:Text("Back",style: GoogleFonts.montserrat(color: Appcolors.whiteColor)),
            ),
          ),
        if (controller.currentStep.value > 0)
          const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.r)
              )
            ),
            onPressed: controller.next,
            child:Text("Continue",style: GoogleFonts.montserrat(color: Appcolors.blackColor,fontWeight: FontWeight.w400)),
          ),
        ),
      ],
    ),
  );
}

}



class _FlightPage extends StatelessWidget {
  const _FlightPage();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Center(child: Text('Flight Details',style: GoogleFonts.montserrat(fontSize: 16.sp,color: Appcolors.whiteColor,fontWeight: FontWeight.w400))),
   
      SizedBox(height: 20.h),
      Container(
        width: double.maxFinite,
        padding: EdgeInsets.all(15.sp),
        decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: Appcolors.homeTabBG
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.sp),
            Text('Where are you flying?',style: GoogleFonts.playfairDisplay(fontSize: 22.sp,fontWeight: FontWeight.w600,color: Appcolors.whiteColor)),

            SizedBox(height: 40.h),
              _field(
            label: "From - To",
            value: "Lahore - Karachi",
            trailing: const Icon(Icons.swap_vert,
                color: Colors.white70),
          ),

          SizedBox(height: 15.h),
          _field(
            label: "Depart - Return",
            value: "07 Nov 22 - 13 Nov 22",
          ),

            SizedBox(height: 15.h),

          _field(
            label: "Passenger - Class",
            value: "1 Passenger",
            trailing: const Icon(Icons.keyboard_arrow_down,
                color: Colors.white70),
          ),

            SizedBox(height: 15.h),

          _field(
            label: "Type of Traveler",
            value: "Corporate",
            trailing: const Icon(Icons.keyboard_arrow_down,
                color: Colors.white70),
          ),
          
            SizedBox(height: 30.h),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "+ Add Promo Code",
              style: GoogleFonts.montserrat(
                color: Colors.white70,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600
              ),
            ),
          ),
          SizedBox(height: 30.h),
          ],
        ),
      )
    ]);
  }

  
}

class _PassengerPage extends StatelessWidget {
  const _PassengerPage();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Center(child: Text('Passenger Details',style: GoogleFonts.montserrat(fontSize: 16.sp,color: Appcolors.whiteColor,fontWeight: FontWeight.w400))),
   
      SizedBox(height: 20.h),
      Container(
        width: double.maxFinite,
        padding: EdgeInsets.all(15.sp),
        decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: Appcolors.homeTabBG
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.sp),
            Text('Personal Information',style: GoogleFonts.playfairDisplay(fontSize: 22.sp,fontWeight: FontWeight.w600,color: Appcolors.whiteColor)),

            SizedBox(height: 40.h),
              _field(
            label: "Full Name",
            value: "John Don",
         
          ),

          SizedBox(height: 15.h),
          _field(
            label: "Email-Address",
            value: "johndon11@gmail.com",
          ),

            SizedBox(height: 15.h),

          _field(
            label: "Phone-Number",
            value: "00 +3251648695",
          
          ),

            SizedBox(height: 15.h),

          ],
        ),
      )
    ]);
  }
}



class _PaymentPage extends StatelessWidget {
  const _PaymentPage();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Center(child: Text('Payment Details',style: GoogleFonts.montserrat(fontSize: 16.sp,color: Appcolors.whiteColor,fontWeight: FontWeight.w400))),
   
      SizedBox(height: 20.h),
      Container(
        width: double.maxFinite,
        padding: EdgeInsets.all(15.sp),
        decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.r),
        color: Appcolors.homeTabBG
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
Container(
  width: double.maxFinite,
  padding: EdgeInsets.all(15.sp),
  decoration: BoxDecoration(border: Border.all(color: Appcolors.whiteColor), borderRadius: BorderRadius.circular(15.r),color: Appcolors.strokeLineColor.withOpacity(0.04)),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Booking Summary',style: GoogleFonts.montserrat(fontSize: 16.sp,color: Appcolors.whiteColor ,fontWeight: FontWeight.w400)),
       _row("Aircraft", "Bombardier Global 7500"),
          _row(
            "Route",
            "",
            trailingIcon: Icons.arrow_forward_ios,
          ),
          _row("Passengers", ""),
          const Divider(color: Colors.white24, height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:   [
              Text(
                "Total",
                style: GoogleFonts.montserrat(color: Colors.white70),
              ),
              Text(
                "\$46,000",
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              )])
    ],
  ),
),

SizedBox(height: 20.h),
         Text('Payment Details',style: GoogleFonts.playfairDisplay(fontSize: 22.sp,fontWeight: FontWeight.w600,color: Appcolors.whiteColor)),
          SizedBox(height: 20.h),
          
            

          _inputField(label: 'Card Number', hint: '2541 0000 0000 5214'),
             const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _inputField(
                  label: "Expiry Date",
                  hint: "MM/YY",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputField(
                  label: "CVV",
                  hint: "123",
                ),
              ),
            ],
          ),


          ],
        ),
      )
    ]);
  }
}


  Widget _inputField({
    required String label,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.montserrat(
            color: Appcolors.whiteColor.withOpacity(0.6),
            fontSize: 14.sp,
          ),
        ),
         SizedBox(height: 10.h),
        TextField(
          cursorColor: Appcolors.whiteColor.withOpacity(0.8),
          style:  GoogleFonts.montserrat(
            color: Appcolors.whiteColor.withOpacity(0.8),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:  GoogleFonts.montserrat(
            color: Appcolors.whiteColor.withOpacity(0.8),
          ),
            filled: true,
            fillColor: const Color(0xFF22252B),
            contentPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }


 Widget _row(String title, String value,
      {IconData? trailingIcon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          Row(
            children: [
              if (value.isNotEmpty)
                Text(
                  value,
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
            
              if (trailingIcon != null)
                Icon(trailingIcon,
                    color: Colors.white70, size: 16),
            ],
          ),
        ],
      ),
    );
  }

class _DonePage extends StatelessWidget {
  const _DonePage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:   [
          Container(padding: EdgeInsets.all(10.sp), decoration: BoxDecoration(shape: BoxShape.circle,color: Appcolors.strokeLineColor.withOpacity(0.15)), child: Icon(Icons.check, color: Colors.white, size: 70)),
          SizedBox(height: 20),
          Text(
            "Booking Confirmed!",
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: 350.w,
            child: Text(
              "Your flight has been booked successfully. Check your email for confirmation details.",
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                color: Colors.white.withOpacity(0.5),
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- COMMON PAGE UI ----------------

 Widget _field({
      String ? label,
    required String value,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF22252B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              
              
                Text(
                  label ?? '',
                  style: GoogleFonts.montserrat(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                Text(
                  value,
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
