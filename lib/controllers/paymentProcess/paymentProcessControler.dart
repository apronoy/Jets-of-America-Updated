import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:jets_of_america/services/authentication/payment_service.dart';
import 'package:jets_of_america/utils/appColors.dart';

class BookingController extends GetxController {
  final currentStep = 0.obs;
  final totalSteps = 4;

  void next() {
    if (currentStep.value < totalSteps - 1) {
      currentStep.value++;
    }
  }

  void back() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  bool get isLast => currentStep.value == totalSteps - 1;
}

// class PaymentControler extends GetxController {
//   final paymentservice = PaymentServices();

//   var isloading = false.obs;

//   Future<void> Makepayment(String availabilityId) async {
//     try {
//       isloading(true);
//       final client_secret = await paymentservice.createPaymentInit(
//         availabilityId,
//       );

//       await Stripe.instance.initPaymentSheet(
//         paymentSheetParameters: SetupPaymentSheetParameters(
//           paymentIntentClientSecret: client_secret,
//           merchantDisplayName: "Pronoy Sarkar",
//         ),
//       );

//       await Stripe.instance.presentPaymentSheet();

//       Get.snackbar(
//         'Success',
//         'Payment is completed successfully',
//         backgroundColor: Appcolors.green,
//         colorText: Appcolors.whiteColor,
//       );
//     } on StripeException catch (e) {
//       print('Stripe Error: $e');
//       if (e.error.code == FailureCode.Canceled) {
//         Get.snackbar(
//           'Payment Cancelled',
//           'The payment process was cancelled.',
//           backgroundColor: Colors.red,
//           colorText: Appcolors.whiteColor,
//           snackPosition: SnackPosition.TOP,
//         );
//       } else {
//         Get.snackbar(
//           'Payment Failed',
//           e.error.localizedMessage ?? 'An unknown error occurred',
//           backgroundColor: Colors.red,
//           colorText: Appcolors.whiteColor,
//           snackPosition: SnackPosition.TOP,
//         );
//       }
//     } catch (e) {
//       print('The error is $e');
//       Get.snackbar(
//         'Payment Error',
//         e.toString(),
//         backgroundColor: Colors.red,
//         colorText: Appcolors.whiteColor,
//         snackPosition: SnackPosition.TOP,
//       );
//     } finally {
//       isloading(false);
//     }
//   }
// }
class PaymentControler extends GetxController {
  final paymentservice = PaymentServices();

  var isloading = false.obs;
  var isChecked = false.obs;

  Future<void> Makepayment(Map<String, dynamic> bookingData) async {
    // Validate checkbox before processing payment
    if (!isChecked.value) {
      Get.snackbar(
        'Privacy Policy Required',
        'Please accept the Privacy Policy and Terms of Conditions to proceed',
        backgroundColor: Colors.orange,
        colorText: Appcolors.whiteColor,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    try {
      isloading(true);

      // Payment intent client secret from backend
      final client_secret = await paymentservice.createPaymentInit(
        bookingData,
      );

      // Initialize stripe payment sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: client_secret,
          merchantDisplayName: "Pronoy Sarkar",
        ),
      );

      // Present payment sheet
      await Stripe.instance.presentPaymentSheet();

      // Payment Success
      Get.snackbar(
        'Success',
        'Payment is completed successfully',
        backgroundColor: Appcolors.green,
        colorText: Appcolors.whiteColor,
        snackPosition: SnackPosition.TOP,
      );

      // Navigate to HomePage after success
      Get.offAllNamed('/HomePage'); // HomePage route
    } on StripeException catch (e) {
      print('Stripe Error: $e');

      String message = '';
      if (e.error.code == FailureCode.Canceled) {
        message = 'The payment process was cancelled.';
        Get.snackbar(
          'Payment Cancelled',
          message,
          backgroundColor: Colors.red,
          colorText: Appcolors.whiteColor,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        message = e.error.localizedMessage ?? 'An unknown error occurred';
        Get.snackbar(
          'Payment Failed',
          message,
          backgroundColor: Colors.red,
          colorText: Appcolors.whiteColor,
          snackPosition: SnackPosition.TOP,
        );
      }

      // 🔥 Stay on Payment page, optionally you can reload page or enable retry
      // Example: stay on page and let user retry
      // No navigation here
    } catch (e) {
      print('The error is $e');

      if (e.toString().contains('This flight has already been booked')) {
        Get.snackbar(
          'Already Booked',
          'This flight has already been booked.',
          backgroundColor: Appcolors.green,
          colorText: Appcolors.whiteColor,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Payment Error',
          e.toString(),
          backgroundColor: Colors.red,
          colorText: Appcolors.whiteColor,
          snackPosition: SnackPosition.TOP,
        );
      }

      // 🔥 Stay on Payment page
    } finally {
      isloading(false);
    }
  }
}
