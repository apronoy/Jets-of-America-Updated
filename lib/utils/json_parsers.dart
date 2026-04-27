import 'package:jets_of_america/models/aircraft_availability.dart';
import 'package:jets_of_america/models/charter_aircraft.dart';
import 'package:jets_of_america/models/booked_flight_model.dart' as booked;
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart'
    as smart;

/// Top-level functions for background JSON parsing using compute()

List<AircraftAvailability> parseAvailability(dynamic responseBody) {
  if (responseBody is List) {
    return responseBody
        .whereType<Map<String, dynamic>>()
        .map((json) => AircraftAvailability.fromJson(json))
        .toList();
  }

  if (responseBody is Map<String, dynamic>) {
    if (responseBody['results'] is List) {
      final results = responseBody['results'] as List;
      return results
          .whereType<Map<String, dynamic>>()
          .map((json) => AircraftAvailability.fromJson(json))
          .toList();
    }

    // Support single availability object
    if (responseBody.containsKey('aircraft_type') &&
        responseBody.containsKey('price')) {
      return [AircraftAvailability.fromJson(responseBody)];
    }
  }

  return [];
}

List<CharterAircraft> parseCharterList(dynamic responseBody) {
  if (responseBody is Map<String, dynamic> && responseBody['results'] != null) {
    final results = responseBody['results'] as List;
    return results.map((json) => CharterAircraft.fromJson(json)).toList();
  }
  return [];
}

List<String> parseAirports(dynamic responseBody) {
  if (responseBody is Map<String, dynamic> && responseBody['results'] != null) {
    final results = responseBody['results'] as List;
    return results.map<String>((e) {
      final name = e['name'] ?? '';
      final city = e['city_name'] ?? '';
      final icao = e['icao'] ?? '';
      final iata = e['iata'] ?? '';
      return "$name • $city ($icao${iata.isNotEmpty ? ' / $iata' : ''})";
    }).toList();
  }
  return [];
}

List<String> parseAircraftTypeImages(dynamic responseBody) {
  if (responseBody is Map<String, dynamic> && responseBody['results'] != null) {
    final results = responseBody['results'] as List?;

    if (results != null && results.isNotEmpty) {
      final aircraft = results.first;
      final images = aircraft['images'] as List?;

      if (images != null && images.isNotEmpty) {
        return images
            .map((img) {
              if (img is String) return img;
              if (img is Map) {
                return (img['image'] ??
                        img['url'] ??
                        img['path'] ??
                        img['media']?['path'] ??
                        img['file'])
                    ?.toString();
              }
              return null;
            })
            .where((item) => item != null)
            .cast<String>()
            .toList();
      }
    }
  }
  return [];
}

Map<String, dynamic> parseJsonResponse(dynamic responseBody) {
  if (responseBody is Map<String, dynamic>) {
    return responseBody;
  }
  return {};
}

int parseUserId(dynamic data) {
  if (data is Map && data['id'] != null) {
    final id = data['id'];
    return id is int ? id : int.tryParse(id.toString()) ?? 0;
  } else if (data is List && data.isNotEmpty && data[0]['id'] != null) {
    final id = data[0]['id'];
    return id is int ? id : int.tryParse(id.toString()) ?? 0;
  }
  return 0;
}

List<booked.BookedFlight> parseBookedFlights(dynamic decodedData) {
  List<dynamic> data = [];

  if (decodedData is Map<String, dynamic> &&
      decodedData.containsKey('results')) {
    data = decodedData['results'];
  } else if (decodedData is List) {
    data = decodedData;
  }

  return data.map((json) => booked.BookedFlight.fromJson(json)).toList();
}

smart.AvailabilityResponse? parseAvailabilityResponse(dynamic decodedData) {
  if (decodedData is Map<String, dynamic>) {
    return smart.AvailabilityResponse.fromJson(decodedData);
  }
  return null;
}

List<CharterAircraft> parseCharterSearches(dynamic responseBody) {
  List<dynamic> sourceData = [];

  if (responseBody is List) {
    sourceData = responseBody;
  } else if (responseBody is Map<String, dynamic>) {
    // Case 1: Companies wrapper
    if (responseBody['companies'] is List) {
      // Need to flatten aircraft from companies
      final companies = responseBody['companies'] as List;
      List<CharterAircraft> allAircraft = [];
      for (var companyJson in companies) {
        if (companyJson is Map<String, dynamic>) {
          final aircraftList = companyJson['aircraft'] as List?;
          if (aircraftList != null) {
            final String companyName = companyJson['name'] ?? 'Unknown Company';
            final int companyId = companyJson['id'] ?? 0;
            for (var acJson in aircraftList) {
              if (acJson is Map<String, dynamic>) {
                allAircraft.add(
                  _mapAcJsonToCharter(acJson, companyId, companyName),
                );
              }
            }
          }
        }
      }
      return allAircraft;
    }
    // Case 2: Results wrapper (for direct aircraft lists or nested companies)
    else if (responseBody['results'] is List) {
      sourceData = responseBody['results'] as List;
    }
  }

  // If we ended up with a list (either top level or from results), check if they are companies or aircraft
  if (sourceData.isNotEmpty) {
    if (sourceData[0] is Map<String, dynamic> &&
        sourceData[0]['aircraft'] != null) {
      // This is a list of companies
      List<CharterAircraft> allAircraft = [];
      for (var companyJson in sourceData) {
        final aircraftList = companyJson['aircraft'] as List?;
        if (aircraftList != null) {
          final String companyName = companyJson['name'] ?? 'Unknown Company';
          final int companyId = companyJson['id'] ?? 0;
          for (var acJson in aircraftList) {
            if (acJson is Map<String, dynamic>) {
              allAircraft.add(
                _mapAcJsonToCharter(acJson, companyId, companyName),
              );
            }
          }
        }
      }
      return allAircraft;
    } else {
      // This is likely a list of aircraft directly
      return sourceData
          .whereType<Map<String, dynamic>>()
          .map((ac) => _mapAcJsonToCharter(ac, 0, 'Unknown'))
          .toList();
    }
  }

  return [];
}

List<CharterPrice> parseCharterPrices(dynamic responseBody) {
  final items = _extractCharterPriceItems(responseBody);
  return items.map((json) => CharterPrice.fromJson(json)).toList();
}

List<Map<String, dynamic>> _extractCharterPriceItems(dynamic responseBody) {
  if (responseBody is List) {
    return responseBody.whereType<Map<String, dynamic>>().toList();
  }

  if (responseBody is Map<String, dynamic>) {
    if (responseBody['results'] is List) {
      return (responseBody['results'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (responseBody['data'] is List) {
      return (responseBody['data'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (responseBody['prices'] is List) {
      return (responseBody['prices'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (responseBody['charter_prices'] is List) {
      return (responseBody['charter_prices'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }

    // Support single-item price responses that are returned as a map.
    if (responseBody.containsKey('price') ||
        responseBody.containsKey('currency_code') ||
        responseBody.containsKey('aircraft_id') ||
        responseBody.containsKey('slug') ||
        responseBody.containsKey('aircraft_slug')) {
      return [responseBody];
    }
  }

  return [];
}

double? _parsePriceValue(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9\.-]'), '');
    return double.tryParse(cleaned);
  }
  if (value is Map<String, dynamic>) {
    return _parsePriceValue(
      value['price'] ??
          value['amount'] ??
          value['total_price'] ??
          value['value'],
    );
  }
  return null;
}

String? _normalizeString(dynamic value) {
  if (value == null) return null;
  if (value is String && value.trim().isNotEmpty) return value.trim();
  if (value is Map<String, dynamic>) {
    return _normalizeString(value['name'] ?? value['type']);
  }
  return value.toString();
}

int? _parseIntValue(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  if (value is num) return value.toInt();
  return null;
}

class CharterPrice {
  final int? aircraftId;
  final String? aircraftSlug;
  final String? aircraftType;
  final double? price;
  final String? currency;

  CharterPrice({
    this.aircraftId,
    this.aircraftSlug,
    this.aircraftType,
    this.price,
    this.currency,
  });

  factory CharterPrice.fromJson(Map<String, dynamic> json) {
    final aircraftData = json['aircraft'] as Map<String, dynamic>?;

    return CharterPrice(
      aircraftId: _parseIntValue(
        json['aircraft_id'] ?? json['id'] ?? aircraftData?['id'],
      ),
      aircraftSlug: _normalizeString(
        json['aircraft_slug'] ??
            json['slug'] ??
            aircraftData?['slug'] ??
            aircraftData?['registration_number'],
      ),
      aircraftType: _normalizeString(
        json['aircraft_type'] ??
            json['aircraft_type_name'] ??
            json['type'] ??
            aircraftData?['aircraft_type'] ??
            aircraftData?['type'],
      ),
      price: _parsePriceValue(
        json['price'] ??
            json['price_min'] ??
            json['price_max'] ??
            json['total_price'] ??
            json['min_price'] ??
            json['estimated_price'] ??
            json['amount'] ??
            json['value'],
      ),
      currency: _normalizeString(
        json['currency'] ?? json['currency_code'] ?? json['price_currency'],
      ),
    );
  }
}

// Helper for mapping individual aircraft JSON
CharterAircraft _mapAcJsonToCharter(
  Map<String, dynamic> acJson,
  int companyId,
  String companyName,
) {
  // Map images
  final imagesJson = acJson['images'] as List?;
  List<AircraftImage> images = [];
  if (imagesJson != null) {
    for (var imgJson in imagesJson) {
      if (imgJson is! Map<String, dynamic>) continue;
      images.add(
        AircraftImage(
          position: imgJson['position'] ?? 0,
          media: Media(id: 0, path: imgJson['url'] ?? ''),
          tag: ImageTag(value: imgJson['image_type'] ?? ''),
        ),
      );
    }
  }

  // Handle nested aircraft_type
  String typeName = 'Unknown Type';
  if (acJson['aircraft_type'] is Map) {
    typeName = acJson['aircraft_type']['name'] ?? 'Unknown Type';
  } else if (acJson['ac_type'] != null) {
    typeName = acJson['ac_type'].toString();
  }

  // Handle nested base_airport
  String baseAirportName = 'Unknown';
  if (acJson['base_airport'] is Map) {
    baseAirportName = acJson['base_airport']['name'] ?? 'Unknown';
  }

  // Handle nested company (if present in aircraft object)
  if (acJson['company'] is Map) {
    companyName = acJson['company']['name'] ?? companyName;
    companyId = acJson['company']['id'] ?? companyId;
  }

  return CharterAircraft(
    id: acJson['id'] ?? 0,
    passengersMax: acJson['max_passengers'] ?? acJson['passengers_max'] ?? 0,
    registrationNumber:
        acJson['registration_number'] ??
        acJson['tail_number'] ??
        acJson['slug'] ??
        '',
    yearOfProduction: acJson['year_of_production'] ?? 0,
    slug: acJson['slug'] ?? '',
    aircraftType: acJson['aircraft_type'] is Map<String, dynamic>
        ? AircraftType.fromJson(acJson['aircraft_type'])
        : AircraftType(id: 0, name: typeName, icao: ''),
    company: Company(id: companyId, name: companyName),
    baseAirport: BaseAirport(id: 0, name: baseAirportName),
    images: images,
    estimatedPrice: _parsePriceValue(
      acJson['price'] ??
          acJson['estimated_price'] ??
          acJson['min_price'] ??
          acJson['total_price'],
    ),
    currencyCode: acJson['currency'] ?? acJson['currency_code'] ?? 'USD',
  );
}
