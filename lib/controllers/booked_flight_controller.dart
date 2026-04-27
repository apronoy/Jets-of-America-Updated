import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:jets_of_america/models/booked_flight_model.dart';
import 'package:jets_of_america/utils/json_parsers.dart' as parser;

class BookedFlightController extends GetxController {
  var isLoading = true.obs;
  var bookedFlights = <BookedFlight>[].obs;
  final storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchBookedFlights();
  }

  void fetchBookedFlights() async {
    try {
      isLoading(true);
      final token = storage.read('accessToken');

      final response = await http.get(
        Uri.parse(
          'https://babylike-unrotary-apollo.ngrok-free.dev/booked/api/booked-models/',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);

        // 🔥 Parse in background isolate
        final list = await compute(parser.parseBookedFlights, decodedData);

        // Update GetX observable
        bookedFlights.assignAll(list);
      } else {
        print('Failed to load booked flights: ${response.statusCode}');
        // Optional: Get.snackbar('Error', 'Failed to fetch booked flights');
      }
    } catch (e) {
      print('Error fetching booked flights: $e');
    } finally {
      isLoading(false);
    }
  }

  int get confirmedCount => confirmedFlights.length;

  int get pendingCount => pendingFlights.length;

  List<BookedFlight> get confirmedFlights => bookedFlights
      .where((flight) => flight.status.toLowerCase() == 'confirmed')
      .toList();

  List<BookedFlight> get pendingFlights => bookedFlights
      .where((flight) => flight.status.toLowerCase() == 'pending')
      .toList();

  List<BookedFlight> get canceledFlights => bookedFlights
      .where(
        (flight) =>
            flight.status.toLowerCase() == 'canceled' ||
            flight.status.toLowerCase() == 'cancelled',
      )
      .toList();
}
