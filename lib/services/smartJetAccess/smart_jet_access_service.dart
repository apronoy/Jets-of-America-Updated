import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:http/http.dart' as http;
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';
import 'package:jets_of_america/services/core/endpoint.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/utils/json_parsers.dart' as parser;

class SmartJetAccessService {
  static final HomeControler _homecontroler = Get.find<HomeControler>();
  final String _apiKey = _homecontroler.apiToken;
  // static const String _apiKey = 'SpPqhOCm5XVDDSEgQKv7LSb9sKnUqSt8rdkr';

  Future<AvailabilityResponse?> fetchAvailabilities({String? nextUrl}) async {
    try {
      final url =
          nextUrl ??
          '${Endpoints.aviapagesBaseUrl}${Endpoints.availabilities}?has_price=true';

      final targetUri = nextUrl != null
          ? Uri.parse(nextUrl)
          : Uri.parse(
              '${Endpoints.aviapagesBaseUrl}${Endpoints.availabilities}',
            );

      final response = await http.get(
        targetUri,
        headers: {
          'accept': 'application/json',
          'Authorization': 'token $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // 🔥 Parse in background isolate
        return await compute(parser.parseAvailabilityResponse, decoded);
      } else {
        print('Failed to load availabilities: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching availabilities: $e');
      return null;
    }
  }

  Future<List<Availability>> fetchAllEmptyLegs() async {
    List<Availability> allResults = [];
    String? nextUrl = '${Endpoints.aviapagesBaseUrl}${Endpoints.emptyLegs}';

    try {
      while (nextUrl != null) {
        print('Fetching s from: $nextUrl');
        final response = await http.get(
          Uri.parse(nextUrl),
          headers: {
            'accept': 'application/json',
            'Authorization': 'token $_apiKey',
          },
        );

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          // 🔥 Parse in background isolate
          final data = await compute(parser.parseAvailabilityResponse, decoded);
          if (data == null) break;

          print('Fetched ${data.results.length} s. Next: ${data.next}');
          allResults.addAll(data.results);
          nextUrl = data.next;
        } else {
          print('Failed to load s: ${response.statusCode}');
          break;
        }
      }
    } catch (e) {
      print('Error fetching s: $e');
    }
    return allResults;
  }

  /// Fetch aircraft images from charter_aircraft API
  Future<List<String>> fetchCharterAircraftImages(String aircraftType) async {
    try {
      final searchQuery = Uri.encodeComponent(aircraftType);
      final url =
          '${Endpoints.aviapagesBaseUrl}/charter_aircraft/?search=$searchQuery';

      print('..→ API URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'accept': 'application/json',
          'Authorization': 'token $_apiKey',
        },
      );

      print('    → Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // 🔥 Parse images in background isolate
        return await compute(parser.parseAircraftTypeImages, decoded);
      } else {
        print('    → API Error: ${response.body}');
      }
    } catch (e) {
      print('    → Exception: $e');
    }
    return [];
  }

  /// Fetch aircraft images from aircraft_types API
  Future<List<String>> fetchAircraftTypeImages(String aircraftType) async {
    try {
      final searchQuery = Uri.encodeComponent(aircraftType);
      final url =
          '${Endpoints.aviapagesBaseUrl}${Endpoints.aircraftTypes}?search=$searchQuery';

      print('    → API URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'accept': 'application/json',
          'Authorization': 'token $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // 🔥 Parse images in background isolate
        return await compute(parser.parseAircraftTypeImages, decoded);
      }
    } catch (e) {
      print('    → Exception fetching aircraft type images: $e');
    }
    return [];
  }
}
