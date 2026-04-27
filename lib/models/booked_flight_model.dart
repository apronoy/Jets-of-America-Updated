class BookedFlight {
  final int id;
  final String bookingId;
  final String? paymentId;
  final String createdAt;
  final String status; // booking_status
  final String amount;
  final String currency;
  final FlightData flightData;

  BookedFlight({
    required this.id,
    required this.bookingId,
    this.paymentId,
    required this.createdAt,
    required this.status,
    required this.amount,
    required this.currency,
    required this.flightData,
  });

  factory BookedFlight.fromJson(Map<String, dynamic> json) {
    return BookedFlight(
      id: json['id'] ?? 0,
      bookingId: json['booking_id'] ?? '',
      paymentId: json['payment_id'],
      createdAt: json['created_at'] ?? '',
      status: json['booking_status'] ?? 'pending',
      amount: json['amount'] ?? '0.00',
      currency: json['currency'] ?? 'USD',
      flightData: FlightData.fromJson(json['flight_data'] ?? {}),
    );
  }
}

class FlightData {
  final int id;
  final double price;
  final String? comment;
  final String? company;
  final String aircraftType;
  final String fromDateUtc;
  final String toDateUtc;
  final Airport? arrAirport;
  final Airport? depAirport;

  FlightData({
    required this.id,
    required this.price,
    this.comment,
    this.company,
    required this.aircraftType,
    required this.fromDateUtc,
    required this.toDateUtc,
    this.arrAirport,
    this.depAirport,
  });

  factory FlightData.fromJson(Map<String, dynamic> json) {
    return FlightData(
      id: json['id'] ?? 0,
      price: json['price'] != null
          ? double.tryParse(json['price'].toString()) ?? 0.0
          : 0.0,
      comment: json['comment'],
      company: json['company'],
      aircraftType: json['aircraft_type'] ?? 'Unknown Aircraft',
      fromDateUtc: json['from_date_utc'] ?? '',
      toDateUtc: json['to_date_utc'] ?? '',
      arrAirport: json['arr_airport'] != null
          ? Airport.fromJson(json['arr_airport'])
          : null,
      depAirport: json['dep_airport'] != null
          ? Airport.fromJson(json['dep_airport'])
          : null,
    );
  }
}

class Airport {
  final int id;
  final String name;
  final String iata;
  final String icao;
  final String cityName;
  final String countryName;

  Airport({
    required this.id,
    required this.name,
    required this.iata,
    required this.icao,
    required this.cityName,
    required this.countryName,
  });

  factory Airport.fromJson(Map<String, dynamic> json) {
    return Airport(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      iata: json['iata'] ?? '',
      icao: json['icao'] ?? '',
      cityName: json['city']?['name'] ?? '',
      countryName: json['city']?['country']?['name'] ?? '',
    );
  }
}
