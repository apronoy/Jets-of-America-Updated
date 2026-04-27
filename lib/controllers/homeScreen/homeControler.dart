import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:jets_of_america/models/aircraft_availability.dart';
import 'package:jets_of_america/models/charter_aircraft.dart';
import 'package:jets_of_america/services/pricing_service.dart';
import 'package:jets_of_america/utils/json_parsers.dart' as parser;

class MultiCityFlight {
  var fromAirport = "".obs;
  var toAirport = "".obs;
  var date = "".obs;
  var passengers = 1.obs;

  MultiCityFlight({
    required String from,
    required String to,
    required String date,
    required int passengers,
  }) {
    this.fromAirport.value = from;
    this.toAirport.value = to;
    this.date.value = date;
    this.passengers.value = passengers;
  }
}

class HomeControler extends GetxController {
  final PricingService _pricingService = PricingService();

  // tab - One-way,Round Trip,Multi-city
  var selectedTab = 0.obs;

  void changeTab(int index) {
    selectedTab.value = index;
    if (index != 2) {
      if (multiCityFlights.length < 2) {
        _resetMultiCityFlights();
      }
    }
  }
  // No changes needed here, just removing local parsing methods that are now in utility file

  // airport api call ...

  final String apiToken = "ZbaQ59c57S7K00impjnhBof3R5sqEGskaIAF";

  RxList availableAirports = <String>[].obs;
  var isAirportLoading = false.obs;

  Future<void> searchAirports(String query) async {
    if (query.length < 2) return;

    try {
      isAirportLoading.value = true;

      final url = "https://api.aviapages.com/v3/airports/?search=$query";

      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'Token $apiToken'},
      );

      final decoded = jsonDecode(response.body);

      // 🔥 Parse airports in background isolate
      final results = await compute(parser.parseAirports, decoded);
      availableAirports.value = results;
    } catch (e) {
      print("Airport API Error: $e");
    } finally {
      isAirportLoading.value = false;
    }
  }

  // selected airports

  var fromAirport = "".obs;
  var toAirport = "".obs;

  void setFromAirport(String airport) => fromAirport.value = airport;
  void setToAirport(String airport) => toAirport.value = airport;

  // passengers

  final int maxPassengers = 50;
  final int minPassengers = 1;

  var passengersOneWay = 1.obs;
  var passengersDeparture = 1.obs;
  var passengersReturn = 1.obs;

  void increaseOneWay() {
    if (passengersOneWay.value < maxPassengers) passengersOneWay.value++;
  }

  void decreaseOneWay() {
    if (passengersOneWay.value > minPassengers) passengersOneWay.value--;
  }

  void increaseDeparture() {
    if (passengersDeparture.value < maxPassengers) passengersDeparture.value++;
  }

  void decreaseDeparture() {
    if (passengersDeparture.value > minPassengers) passengersDeparture.value--;
  }

  void increaseReturn() {
    if (passengersReturn.value < maxPassengers) passengersReturn.value++;
  }

  void decreaseReturn() {
    if (passengersReturn.value > minPassengers) passengersReturn.value--;
  }

  //date ...

  var departureDate = "".obs;
  var returnDate = "".obs;

  void setDepartureDate(String date) => departureDate.value = date;
  void setReturnDate(String date) => returnDate.value = date;

  // multi city ...

  var multiCityFlights = <MultiCityFlight>[].obs;

  @override
  void onInit() {
    super.onInit();
    _resetMultiCityFlights();
  }

  void _resetMultiCityFlights() {
    multiCityFlights.clear();
    multiCityFlights.add(
      MultiCityFlight(from: "", to: "", date: "", passengers: 1),
    );
    multiCityFlights.add(
      MultiCityFlight(from: "", to: "", date: "", passengers: 1),
    );
  }

  void addFlightSegment() {
    if (multiCityFlights.length < 5) {
      multiCityFlights.add(
        MultiCityFlight(from: "", to: "", date: "", passengers: 1),
      );
    }
  }

  void removeFlightSegment(int index) {
    if (multiCityFlights.length > 1) {
      multiCityFlights.removeAt(index);
    }
  }

  void increaseMultiCityPassengers(int index) {
    var count = multiCityFlights[index].passengers.value;
    if (count < maxPassengers) {
      multiCityFlights[index].passengers.value++;
    }
  }

  void decreaseMultiCityPassengers(int index) {
    var count = multiCityFlights[index].passengers.value;
    if (count > minPassengers) {
      multiCityFlights[index].passengers.value--;
    }
  }

  // Aircraft Availability Search
  var searchResults = <AircraftAvailability>[].obs;
  var isSearching = false.obs;
  var searchError = ''.obs;

  // Separate results for round trip
  var departureFlights = <CharterAircraft>[].obs;
  var returnFlights = <CharterAircraft>[].obs;

  // Departing Soon flights
  var departingSoonFlights = <CharterAircraft>[].obs;
  var isDepartingSoonLoading = false.obs;

  /// Extract ICAO or IATA code.
  /// Handles formats like:
  /// "Name (ICAO / IATA)" -> returns ICAO
  /// "Name ( / IATA)" -> returns IATA
  /// "Name (ICAO)" -> returns ICAO
  String? extractAirportCode(String airportString) {
    // Try to match the first code inside the parenthesis
    // Matches "(ABCD" or "( ABC" (skip spaces)
    final firstMatch = RegExp(
      r'\(\s*([A-Z0-9]{3,4})',
    ).firstMatch(airportString);
    if (firstMatch != null) {
      return firstMatch.group(1);
    }

    // If first part is missing/empty, try matching after a slash
    // Matches "/ IATA)"
    final secondMatch = RegExp(
      r'/\s*([A-Z0-9]{3,4})',
    ).firstMatch(airportString);
    return secondMatch?.group(1);
  }

  /// Convert date from DD/MM/YYYY to API format YYYY-MM-DDTHH:mm
  /// Always uses 00:00 as time to ensure whole-day search logic unless specific shift is requested.
  /// [shiftDays] allows adding days to the date (e.g. 1 for next day)
  String? formatDateForApi(String dateString, {int shiftDays = 0}) {
    try {
      // Ignore any time part if present, we want whole day logic (starting at 00:00)
      final dtParts = dateString.split(' ');
      final datePart = dtParts[0];

      final parts = datePart.split('/');
      if (parts.length == 3) {
        int day = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int year = int.parse(parts[2]);

        DateTime date = DateTime(year, month, day);
        if (shiftDays != 0) {
          date = date.add(Duration(days: shiftDays));
        }

        final d = date.day.toString().padLeft(2, '0');
        final m = date.month.toString().padLeft(2, '0');
        final y = date.year;

        // Force 00:00 time
        return '$y-$m-${d}T00:00';
      }
    } catch (e) {
      print('Date format error: $e');
    }
    return null;
  }

  Future<void> searchAircraftAvailability() async {
    print('🔍 SEARCH METHOD CALLED');
    String? depCode;
    String? arrCode;
    String? fromDate;
    int requiredPassengers = 1;

    if (selectedTab.value == 0) {
      // One-way
      depCode = extractAirportCode(fromAirport.value);
      arrCode = extractAirportCode(toAirport.value);
      fromDate = formatDateForApi(departureDate.value);
      requiredPassengers = passengersOneWay.value;
    } else if (selectedTab.value == 1) {
      // Round trip - Handle with two separate API calls
      await _searchRoundTrip();
      return;
    } else {
      // Multi-city - use first segment for now
      if (multiCityFlights.isNotEmpty) {
        depCode = extractAirportCode(multiCityFlights[0].fromAirport.value);
        arrCode = extractAirportCode(multiCityFlights[0].toAirport.value);
        fromDate = formatDateForApi(multiCityFlights[0].date.value);
        requiredPassengers = multiCityFlights[0].passengers.value;
      }
    }

    // Validate required fields
    if (depCode == null || depCode.isEmpty) {
      searchError.value = 'Please select departure airport';
      Get.snackbar(
        'Error',
        'Please select departure airport',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (arrCode == null || arrCode.isEmpty) {
      searchError.value = 'Please select arrival airport';
      Get.snackbar(
        'Error',
        'Please select arrival airport',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (fromDate == null || fromDate.isEmpty) {
      searchError.value = 'Please select date';
      Get.snackbar(
        'Error',
        'Please select date',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSearching.value = true;
      searchError.value = '';
      searchResults.clear();
      charterAircraftResults.clear();

      final url = 'https://api.aviapages.com/v3/charter_aircraft/';

      print('Searching charter aircraft (GET): $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print(
          'Charter aircraft API response: ${decoded['results']?.length ?? 0} aircraft found',
        );

        // 🔥 Parse in background isolate
        final List<CharterAircraft> finalResults = await compute(
          parser.parseCharterList,
          decoded,
        );

        print('Parsed ${finalResults.length} charter aircraft results');

        // Prepare legs for pricing API
        List<Map<String, dynamic>> pricingLegs = [];
        if (selectedTab.value == 0) {
          // One-way leg
          pricingLegs.add({
            "departure_airport": {
              depCode.length == 3 ? "iata" : "icao": depCode,
            },
            "arrival_airport": {arrCode.length == 3 ? "iata" : "icao": arrCode},
            "pax": requiredPassengers,
            "departure_datetime": fromDate,
          });
        } else if (selectedTab.value == 2) {
          // Multi-city: include all segments
          for (var segment in multiCityFlights) {
            final sc = extractAirportCode(segment.fromAirport.value);
            final ac = extractAirportCode(segment.toAirport.value);
            final fd = formatDateForApi(segment.date.value);
            if (sc != null && ac != null && fd != null) {
              pricingLegs.add({
                "departure_airport": {sc.length == 3 ? "iata" : "icao": sc},
                "arrival_airport": {ac.length == 3 ? "iata" : "icao": ac},
                "pax": segment.passengers.value,
                "departure_datetime": fd,
              });
            }
          }
        }

        // Fetch real prices from Aviapages API
        await _fetchRealPricesForAircraftResults(
          aircraftList: finalResults,
          legs: pricingLegs,
        );

        final sortedResults = _sortByPassengerCapacity(
          finalResults,
          requiredPassengers,
        );

        charterAircraftResults.assignAll(sortedResults);

        if (sortedResults.isEmpty) {
          searchError.value = 'No aircraft found';
          Get.snackbar(
            'No Results',
            'No aircraft found',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          print('Found ${sortedResults.length} aircraft');
          for (var aircraft in sortedResults.take(3)) {
            print(
              'Aircraft: ${aircraft.aircraftType.name}, Price: ${aircraft.estimatedPrice}, Passengers: ${aircraft.passengersMax}',
            );
          }
          Get.snackbar(
            'Success',
            'Found ${sortedResults.length} aircraft',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        searchError.value = 'Failed to fetch aircraft data';
        print(
          'Charter aircraft failed: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('Aircraft search error: $e');
      searchError.value = 'Error: $e';
    } finally {
      isSearching.value = false;
    }
  }

  /// Handle round-trip search with two separate API calls
  Future<void> _searchRoundTrip() async {
    final depCode = extractAirportCode(fromAirport.value);
    final arrCode = extractAirportCode(toAirport.value);

    // Validate required fields
    if (depCode == null || depCode.isEmpty) {
      searchError.value = 'Please select departure airport';
      Get.snackbar(
        'Error',
        'Please select departure airport',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (arrCode == null || arrCode.isEmpty) {
      searchError.value = 'Please select arrival airport';
      Get.snackbar(
        'Error',
        'Please select arrival airport',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (departureDate.value.isEmpty) {
      searchError.value = 'Please select departure date';
      Get.snackbar(
        'Error',
        'Please select departure date',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (returnDate.value.isEmpty) {
      searchError.value = 'Please select return date';
      Get.snackbar(
        'Error',
        'Please select return date',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSearching.value = true;
      searchError.value = '';
      departureFlights.clear();
      returnFlights.clear();

      // ===== FIRST API CALL: Departure (from -> to) =====
      final String? fromDateDep = formatDateForApi(departureDate.value);
      final String? fromDateRet = formatDateForApi(returnDate.value);

      if (fromDateDep == null || fromDateRet == null) {
        searchError.value = 'Invalid date format';
        Get.snackbar(
          'Error',
          'Invalid date format',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final urlDeparture = 'https://api.aviapages.com/v3/charter_aircraft/';
      print('Searching departure charter aircraft (GET): $urlDeparture');

      final responseDep = await http.get(
        Uri.parse(urlDeparture),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
        },
      );

      if (responseDep.statusCode == 200) {
        final decodedDep = jsonDecode(responseDep.body);

        // 🔥 Parse in background isolate
        final List<CharterAircraft> depFlights = await compute(
          parser.parseCharterList,
          decodedDep,
        );

        final List<Map<String, dynamic>> rtLegs = [
          {
            "departure_airport": {
              depCode.length == 3 ? "iata" : "icao": depCode,
            },
            "arrival_airport": {arrCode.length == 3 ? "iata" : "icao": arrCode},
            "pax": passengersDeparture.value,
            "departure_datetime": fromDateDep,
          },
          {
            "departure_airport": {
              arrCode.length == 3 ? "iata" : "icao": arrCode,
            },
            "arrival_airport": {depCode.length == 3 ? "iata" : "icao": depCode},
            "pax": passengersReturn.value,
            "departure_datetime":
                fromDateRet, // fromDateRet is after fromDateDep
          },
        ];

        await _fetchRealPricesForAircraftResults(
          aircraftList: depFlights,
          legs: rtLegs,
        );

        departureFlights.assignAll(
          _sortByPassengerCapacity(depFlights, passengersDeparture.value),
        );
      }

      // SWAP the airports for return flight

      final urlReturn = 'https://api.aviapages.com/v3/charter_aircraft/';
      print('Searching return charter aircraft (GET): $urlReturn');

      final responseRet = await http.get(
        Uri.parse(urlReturn),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
        },
      );

      if (responseRet.statusCode == 200) {
        final decodedRet = jsonDecode(responseRet.body);

        // 🔥 Parse in background isolate
        final List<CharterAircraft> retFlights = await compute(
          parser.parseCharterList,
          decodedRet,
        );

        final List<Map<String, dynamic>> rtLegs = [
          {
            "departure_airport": {
              depCode.length == 3 ? "iata" : "icao": depCode,
            },
            "arrival_airport": {arrCode.length == 3 ? "iata" : "icao": arrCode},
            "pax": passengersDeparture.value,
            "departure_datetime": fromDateDep,
          },
          {
            "departure_airport": {
              arrCode.length == 3 ? "iata" : "icao": arrCode,
            },
            "arrival_airport": {depCode.length == 3 ? "iata" : "icao": depCode},
            "pax": passengersReturn.value,
            "departure_datetime": fromDateRet,
          },
        ];

        await _fetchRealPricesForAircraftResults(
          aircraftList: retFlights,
          legs: rtLegs,
        );

        returnFlights.assignAll(
          _sortByPassengerCapacity(retFlights, passengersReturn.value),
        );
      }

      // Show results summary
      if (departureFlights.isEmpty && returnFlights.isEmpty) {
        Get.snackbar(
          'No Results',
          'No flights available for the selected route and dates',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Success',
          'Found ${departureFlights.length} departure and ${returnFlights.length} return flights',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print('Round trip search error: $e');
      searchError.value = 'Error: $e';
      Get.snackbar(
        'Error',
        'Failed to search flights: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSearching.value = false;
    }
  }

  List<CharterAircraft> _sortByPassengerCapacity(
    List<CharterAircraft> aircraftList,
    int requiredPassengers,
  ) {
    final sorted = List<CharterAircraft>.from(aircraftList);

    sorted.sort((a, b) {
      final aFits = a.passengersMax >= requiredPassengers;
      final bFits = b.passengersMax >= requiredPassengers;
      if (aFits != bFits) {
        return aFits ? -1 : 1;
      }

      final aDiff = (a.passengersMax - requiredPassengers).abs();
      final bDiff = (b.passengersMax - requiredPassengers).abs();
      if (aDiff != bDiff) {
        return aDiff.compareTo(bDiff);
      }

      final aPrice = a.estimatedPrice ?? double.infinity;
      final bPrice = b.estimatedPrice ?? double.infinity;
      return aPrice.compareTo(bPrice);
    });

    return sorted;
  }

  Future<void> _fetchRealPricesForAircraftResults({
    required List<CharterAircraft> aircraftList,
    required List<Map<String, dynamic>> legs,
  }) async {
    if (legs.isEmpty) return;
    print('Fetching real prices for ${aircraftList.length} aircraft...');

    // Cache to avoid redundant API calls for the same aircraft class
    Map<String, double?> classPriceCache = {};

    for (final aircraft in aircraftList) {
      String? acClass = aircraft.aircraftType.aircraftClass?.name;

      if (acClass == null || acClass.isEmpty) {
        acClass = "Midsize";
      }

      // If we already fetched price (or null) for this class, reuse it
      if (classPriceCache.containsKey(acClass)) {
        aircraft.estimatedPrice = classPriceCache[acClass];
        aircraft.currencyCode = 'USD';
        continue;
      }

      print(
        'Requesting price for class: $acClass for aircraft ${aircraft.registrationNumber}',
      );

      final priceData = await _pricingService.getCharterPrice(
        legs: legs,
        acClass: acClass,
        currencyCode: 'USD',
      );

      if (priceData != null &&
          (priceData['price'] != null || priceData['price_min'] != null)) {
        double price = ((priceData['price'] ?? priceData['price_min']) as num)
            .toDouble();
        aircraft.estimatedPrice = price;
        aircraft.currencyCode = priceData['currency_code'] ?? 'USD';

        // Cache the result
        classPriceCache[acClass] = price;
        print('Price for $acClass: $price');
      } else {
        print('Failed to get real price for $acClass');
        aircraft.estimatedPrice = null;
        // Cache the failure as null so we don't keep calling for the same class
        classPriceCache[acClass] = null;
      }
    }

    print('Finished fetching real prices');
  }

  void _applyCharterPricesToAircraft(
    List<CharterAircraft> aircraftList,
    List<parser.CharterPrice> prices,
  ) {
    int pricesAttached = 0;
    for (final aircraft in aircraftList) {
      if (aircraft.estimatedPrice != null && aircraft.estimatedPrice! > 0) {
        continue;
      }

      final matchedPrice = prices.firstWhere((price) {
        if (price.aircraftId != null && price.aircraftId == aircraft.id) {
          return true;
        }
        if (price.aircraftSlug != null &&
            price.aircraftSlug!.isNotEmpty &&
            price.aircraftSlug!.toLowerCase() == aircraft.slug.toLowerCase()) {
          return true;
        }
        if (price.aircraftType != null && price.aircraftType!.isNotEmpty) {
          final aircraftTypeLower = aircraft.aircraftType.name
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]'), '');
          final priceTypeLower = price.aircraftType!.toLowerCase().replaceAll(
            RegExp(r'[^a-z0-9]'),
            '',
          );
          if (aircraftTypeLower.contains(priceTypeLower) ||
              priceTypeLower.contains(aircraftTypeLower)) {
            return true;
          }
        }
        return false;
      }, orElse: () => parser.CharterPrice());

      if (matchedPrice.price != null && matchedPrice.price! > 0) {
        aircraft.estimatedPrice = matchedPrice.price;
        aircraft.currencyCode =
            matchedPrice.currency ?? aircraft.currencyCode ?? 'USD';
        pricesAttached++;
      }
    }
    print(
      'Attached prices to $pricesAttached out of ${aircraftList.length} aircraft',
    );
  }

  Future<List<String>> fetchAircraftTypeImages(String aircraftType) async {
    try {
      final searchQuery = Uri.encodeComponent(aircraftType);
      final url =
          'https://api.aviapages.com/v3/aircraft_types/?search=$searchQuery';

      print('Fetching images for: $aircraftType');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // 🔥 Parse images in background isolate
        final images = await compute(parser.parseAircraftTypeImages, decoded);
        return images;
      }
    } catch (e) {
      print('Error fetching images for $aircraftType: $e');
    }
    return [];
  }

  // Charter Aircraft Details Search
  var charterAircraftResults = <CharterAircraft>[].obs;
  var isDetailsLoading = false.obs;
  var detailsError = ''.obs;

  /// Fetch aircraft details (images, etc) by aircraft name
  Future<CharterAircraft?> fetchAircraftDetails(String aircraftName) async {
    isDetailsLoading.value = true;
    detailsError.value = '';
    charterAircraftResults.clear();

    try {
      // Encode the search term
      final searchQuery = Uri.encodeComponent(aircraftName);
      final url =
          'https://api.aviapages.com/v3/charter_aircraft/?search=$searchQuery';

      print('Fetching details for: $aircraftName at $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('Details Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        // 🔥 Parse charter list in background isolate
        final aircraftList = await compute(parser.parseCharterList, decoded);

        if (aircraftList.isNotEmpty) {
          charterAircraftResults.assignAll(aircraftList);
          return aircraftList.first;
        } else {
          print('No details found for $aircraftName');
          return null;
        }
      } else {
        detailsError.value = 'Failed to load details: ${response.statusCode}';
        print('Error: ${response.body}');
        return null;
      }
    } catch (e) {
      detailsError.value = 'Error fetching details: $e';
      print('Exception: $e');
      return null;
    } finally {
      isDetailsLoading.value = false;
    }
  }

  /// Fetch departing soon flights
  Future<void> fetchDepartingSoonFlights() async {
    try {
      isDepartingSoonLoading.value = true;
      departingSoonFlights.clear();

      final url = 'https://api.aviapages.com/v3/charter_searches/';

      print('Fetching departing soon flights (POST): $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Token $apiToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({}), // Empty filters to get default list
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        // 🔥 Parse in background isolate using new parser
        final List<CharterAircraft> allAircraft = await compute(
          parser.parseCharterSearches,
          decoded,
        );

        departingSoonFlights.assignAll(allAircraft);
        print('Processed ${allAircraft.length} flights for listing');
      } else {
        print('Failed to fetch departing soon flights: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching departing soon flights: $e');
    } finally {
      isDepartingSoonLoading.value = false;
    }
  }

  /// Get current flight legs as a list of maps for the booking/pricing API
  List<Map<String, dynamic>> getCurrentLegs({int? overridePax}) {
    List<Map<String, dynamic>> legs = [];
    if (selectedTab.value == 0) {
      // One-way
      final dep = extractAirportCode(fromAirport.value);
      final arr = extractAirportCode(toAirport.value);
      final date = formatDateForApi(departureDate.value);
      if (dep != null && arr != null && date != null) {
        legs.add({
          "departure_airport": {dep.length == 3 ? "iata" : "icao": dep},
          "arrival_airport": {arr.length == 3 ? "iata" : "icao": arr},
          "pax": overridePax ?? passengersOneWay.value,
          "departure_datetime": date,
        });
      }
    } else if (selectedTab.value == 1) {
      // Round trip
      final dep = extractAirportCode(fromAirport.value);
      final arr = extractAirportCode(toAirport.value);
      final dateDep = formatDateForApi(departureDate.value);
      final dateRet = formatDateForApi(returnDate.value);
      if (dep != null && arr != null && dateDep != null && dateRet != null) {
        legs.add({
          "departure_airport": {dep.length == 3 ? "iata" : "icao": dep},
          "arrival_airport": {arr.length == 3 ? "iata" : "icao": arr},
          "pax": overridePax ?? passengersDeparture.value,
          "departure_datetime": dateDep,
        });
        legs.add({
          "departure_airport": {arr.length == 3 ? "iata" : "icao": arr},
          "arrival_airport": {dep.length == 3 ? "iata" : "icao": dep},
          "pax": overridePax ?? passengersReturn.value,
          "departure_datetime": dateRet,
        });
      }
    } else if (selectedTab.value == 2) {
      // Multi-city
      for (var segment in multiCityFlights) {
        final dep = extractAirportCode(segment.fromAirport.value);
        final arr = extractAirportCode(segment.toAirport.value);
        final date = formatDateForApi(segment.date.value);
        if (dep != null && arr != null && date != null) {
          legs.add({
            "departure_airport": {dep.length == 3 ? "iata" : "icao": dep},
            "arrival_airport": {arr.length == 3 ? "iata" : "icao": arr},
            "pax": overridePax ?? segment.passengers.value,
            "departure_datetime": date,
          });
        }
      }
    }
    return legs;
  }
}
