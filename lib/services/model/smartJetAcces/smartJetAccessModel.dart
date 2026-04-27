// AvailabilityResponse model
class AvailabilityResponse {
  final int count;
  final String? next;
  final String? previous;
  final int? perPage;
  final List<Availability> results;

  AvailabilityResponse({
    required this.count,
    this.next,
    this.previous,
    this.perPage,
    required this.results,
  });

  factory AvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return AvailabilityResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      perPage: json['per_page'],
      results: json['results'] != null
          ? (json['results'] as List)
                .map((e) => Availability.fromJson(e as Map<String, dynamic>))
                .toList()
          : [],
    );
  }
}
// Availability model ..

class Availability {
  final int id;
  final String? registrationNumber;
  final String aircraftType;
  final String? company;
  final String fromDateUtc;
  final String toDateUtc;
  final String? comment;
  final double price;
  final String currencyCode;
  final Airport depAirport;
  final Airport arrAirport;
  final int availabilityId;
  final String depAirportIcao;
  final String arrivalAirportIcao;
  List<String> images; // Aircraft images from charter_aircraft API

  Availability({
    required this.id,
    this.registrationNumber,
    required this.aircraftType,
    this.company,
    required this.fromDateUtc,
    required this.toDateUtc,
    this.comment,
    required this.price,
    required this.currencyCode,
    required this.depAirport,
    required this.arrAirport,
    required this.availabilityId,
    required this.depAirportIcao,
    required this.arrivalAirportIcao,
    this.images = const [],
  });

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      id: json['id'] ?? 0,
      registrationNumber: json['registration_number'],
      aircraftType: json['aircraft_type'] ?? 'Unknown Aircraft',
      company: json['company'],
      fromDateUtc: json['from_date_utc'] ?? '',
      toDateUtc: json['to_date_utc'] ?? '',
      comment: json['comment'],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currencyCode: json['currency_code'] ?? 'USD',
      depAirport: json['dep_airport'] != null
          ? Airport.fromJson(json['dep_airport'] as Map<String, dynamic>)
          : Airport.empty(),
      arrAirport: json['arr_airport'] != null
          ? Airport.fromJson(json['arr_airport'] as Map<String, dynamic>)
          : Airport.empty(),
      availabilityId: json['availability_id'] ?? 0,
      depAirportIcao: json['dep_airport_icao'] ?? '',
      arrivalAirportIcao: json['arrival_airport_icao'] ?? '',
    );
  }

  int get passengerCapacity {
    if (comment == null) return 0;
    final match = RegExp(
      r'(\d+)\s*(?:PAX|seats|passengers)',
      caseSensitive: false,
    ).firstMatch(comment!);
    return match != null ? int.tryParse(match.group(1) ?? '0') ?? 0 : 0;
  }
}

// airport model ..
class Airport {
  final int id;
  final String name;
  final String? iata;
  final String icao;
  final String? lid;
  final String slug;
  final City city;

  Airport({
    required this.id,
    required this.name,
    this.iata,
    required this.icao,
    this.lid,
    required this.slug,
    required this.city,
  });

  factory Airport.fromJson(Map<String, dynamic> json) {
    return Airport(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      iata: json['iata'],
      icao: json['icao'] ?? '',
      lid: json['lid'],
      slug: json['slug'] ?? '',
      city: json['city'] != null
          ? City.fromJson(json['city'] as Map<String, dynamic>)
          : City.empty(),
    );
  }

  factory Airport.empty() {
    return Airport(
      id: 0,
      name: 'Unknown',
      icao: '',
      slug: '',
      city: City.empty(),
    );
  }
}
// city model ..

class City {
  final int id;
  final String name;
  final Country country;

  City({required this.id, required this.name, required this.country});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      country: json['country'] != null
          ? Country.fromJson(json['country'] as Map<String, dynamic>)
          : Country.empty(),
    );
  }

  factory City.empty() {
    return City(id: 0, name: 'Unknown', country: Country.empty());
  }
}

// country model ..

class Country {
  final int id;
  final String name;
  final String isoAlpha2;
  final String isoAlpha3;

  Country({
    required this.id,
    required this.name,
    required this.isoAlpha2,
    required this.isoAlpha3,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      isoAlpha2: json['iso_alpha2'] ?? '',
      isoAlpha3: json['iso_alpha3'] ?? '',
    );
  }

  factory Country.empty() {
    return Country(id: 0, name: 'Unknown', isoAlpha2: '', isoAlpha3: '');
  }
}
