class AircraftAvailability {
  final int id;
  final String? registrationNumber;
  final String aircraftType;
  final String? company;
  final String fromDateUtc;
  final String toDateUtc;
  final String comment;
  final double price;
  final String currencyCode;
  final Airport depAirport;
  final Airport arrAirport;

  AircraftAvailability({
    required this.id,
    this.registrationNumber,
    required this.aircraftType,
    this.company,
    required this.fromDateUtc,
    required this.toDateUtc,
    required this.comment,
    required this.price,
    required this.currencyCode,
    required this.depAirport,
    required this.arrAirport,
  });

  factory AircraftAvailability.fromJson(Map<String, dynamic> json) {
    return AircraftAvailability(
      id: json['id'] ?? 0,
      registrationNumber: json['registration_number'],
      aircraftType: json['aircraft_type'] ?? '',
      company: json['company'],
      fromDateUtc: json['from_date_utc'] ?? '',
      toDateUtc: json['to_date_utc'] ?? '',
      comment: json['comment'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      currencyCode: json['currency_code'] ?? 'USD',
      depAirport: Airport.fromJson(json['dep_airport'] ?? {}),
      arrAirport: Airport.fromJson(json['arr_airport'] ?? {}),
    );
  }

  // Extract passenger count from comment (e.g., "12 PAX" -> 12)
  int get passengerCapacity {
    final match = RegExp(
      r'(\d+)\s*PAX',
      caseSensitive: false,
    ).firstMatch(comment);
    return match != null ? int.tryParse(match.group(1) ?? '0') ?? 0 : 0;
  }
}

class Airport {
  final int id;
  final String name;
  final String? iata;
  final String? icao;
  final City city;

  Airport({
    required this.id,
    required this.name,
    this.iata,
    this.icao,
    required this.city,
  });

  factory Airport.fromJson(Map<String, dynamic> json) {
    return Airport(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      iata: json['iata'],
      icao: json['icao'],
      city: City.fromJson(json['city'] ?? {}),
    );
  }

  String get displayName {
    final codes = [
      iata,
      icao,
    ].where((c) => c != null && c.isNotEmpty).join('/');
    return codes.isNotEmpty ? '$name ($codes)' : name;
  }
}

class City {
  final int id;
  final String name;
  final Country country;

  City({required this.id, required this.name, required this.country});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      country: Country.fromJson(json['country'] ?? {}),
    );
  }
}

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
      name: json['name'] ?? '',
      isoAlpha2: json['iso_alpha2'] ?? '',
      isoAlpha3: json['iso_alpha3'] ?? '',
    );
  }
}
