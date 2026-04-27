import 'package:dio/dio.dart';
import 'package:jets_of_america/services/core/endpoint.dart';
import 'package:get/get.dart';
import 'package:jets_of_america/controllers/authentication/loginControler/login_Controler.dart';

class PaymentServices {
  final Endpoints endpoints = Endpoints();
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      headers: {'Content-Type': 'application/json'},
    ),
  );
  String get token => Get.find<LoginController>().accessToken;
  final publictoken =
      'pk_test_51S7Im3Jy6xrDDgiXC5uPZDKkBZLViVOYxTnDA1KogrPMXyHDORSLuUA8QF0sC6BywuxzP4bNYsqvRlZSN4fMIoEw00V4oMIlRs';
  Future<String> createPaymentInit(Map<String, dynamic> bookingData) async {
    try {
      final response = await dio.post(
        Endpoints.stripePayment,
        options: Options(headers: {'Authorization': "Bearer $token"}),
        data: bookingData,
      );

      return response.data['client_secret'];
    } on DioException catch (e) {
      String errorMessage = "Payment initialization failed";
      if (e.response != null && e.response!.data != null) {
        if (e.response!.data is Map) {
          errorMessage =
              e.response!.data['message'] ??
              e.response!.data['error'] ??
              e.response!.data.values.join('\n');
        } else {
          errorMessage = e.response!.data.toString();
        }
      }
      throw errorMessage;
    } catch (e) {
      throw "An unexpected error occurred: $e";
    }
  }
}
