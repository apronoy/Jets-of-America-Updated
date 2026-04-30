import 'dart:convert';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart' show Inst;
import 'package:http/http.dart' as http;
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';

class PricingService {
  // static const String _apiToken = "SpPqhOCm5XVDDSEgQKv7LSb9sKnUqSt8rdkr";
  static final HomeControler _homecontroler = Get.find<HomeControler>();
  static final String _apiToken = _homecontroler.apiToken;
  static const String _baseUrl = "https://api.aviapages.com/v3/charter_prices/";

  Future<Map<String, dynamic>?> getCharterPrice({
    required List<Map<String, dynamic>> legs,
    required String acClass,
    String currencyCode = "USD",
  }) async {
    try {
      final body = jsonEncode({
        "legs": legs,
        "aircraft": [
          {"ac_class": acClass},
        ],
        "currency_code": currencyCode,
      });

      print('Calling Pricing API: $_baseUrl');
      print('Body: $body');

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Token $_apiToken',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      print('Pricing API Status: ${response.statusCode}');
      print('Pricing API Response: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Pricing API Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Pricing API Exception: $e");
      return null;
    }
  }
}
