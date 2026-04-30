import 'dart:convert';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:http/http.dart' as http;
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';

void main() async {
  final HomeControler _homecontroler = Get.find<HomeControler>();
  final String apiToken = _homecontroler.apiToken;
  // const apiToken = "SpPqhOCm5XVDDSEgQKv7LSb9sKnUqSt8rdkr";

  // Test charter_searches with minimal parameters
  print('Testing charter_searches with minimal params...');
  final searchUrl = 'https://api.aviapages.com/v3/charter_searches/';
  final searchBody = jsonEncode({
    'dep_airport_code_in': 'JFK',
    'arr_airport_code_in': 'LAX',
  });

  try {
    final searchResponse = await http.post(
      Uri.parse(searchUrl),
      headers: {
        'Authorization': 'Token $apiToken',
        'Content-Type': 'application/json',
      },
      body: searchBody,
    );

    print('Search response status: ${searchResponse.statusCode}');
    if (searchResponse.statusCode == 200) {
      final decoded = jsonDecode(searchResponse.body);
      print(
        'Search successful, found ${decoded['results']?.length ?? 0} results',
      );
      print('Response keys: ${decoded.keys}');
      if (decoded['results'] != null && decoded['results'].isNotEmpty) {
        print('First result type: ${decoded['results'][0].runtimeType}');
        print('First result keys: ${(decoded['results'][0] as Map).keys}');
      }
    } else {
      print('Search failed: ${searchResponse.body}');
    }
  } catch (e) {
    print('Search error: $e');
  }

  // Test charter_searches with current date
  print('\nTesting charter_searches with current date...');
  final now = DateTime.now();
  final tomorrow = now.add(Duration(days: 1));
  final fromDate =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}T00:00';
  final toDate =
      '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}T00:00';

  final searchBody2 = jsonEncode({
    'dep_airport_code_in': 'JFK',
    'arr_airport_code_in': 'LAX',
    'from_date_utc': fromDate,
    'to_date_utc': toDate,
  });

  try {
    final searchResponse2 = await http.post(
      Uri.parse(searchUrl),
      headers: {
        'Authorization': 'Token $apiToken',
        'Content-Type': 'application/json',
      },
      body: searchBody2,
    );

    print('Search2 response status: ${searchResponse2.statusCode}');
    if (searchResponse2.statusCode == 200) {
      final decoded = jsonDecode(searchResponse2.body);
      print(
        'Search2 successful, found ${decoded['results']?.length ?? 0} results',
      );
    } else {
      print('Search2 failed: ${searchResponse2.body}');
    }
  } catch (e) {
    print('Search2 error: $e');
  }
}
