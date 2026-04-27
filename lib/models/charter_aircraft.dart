class CharterAircraft {
  final int id;
  final int passengersMax;
  final String registrationNumber;
  final int yearOfProduction;
  final String slug;
  final AircraftType aircraftType;
  final Company company;
  final BaseAirport baseAirport;
  final AircraftExtension? aircraftExtension;
  final List<AircraftImage> images;
  double? estimatedPrice;
  String? currencyCode;

  CharterAircraft({
    required this.id,
    required this.passengersMax,
    required this.registrationNumber,
    required this.yearOfProduction,
    required this.slug,
    required this.aircraftType,
    required this.company,
    required this.baseAirport,
    this.aircraftExtension,
    required this.images,
    this.estimatedPrice,
    this.currencyCode,
  });

  factory CharterAircraft.fromJson(Map<String, dynamic> json) {
    return CharterAircraft(
      id: json['id'] ?? 0,
      passengersMax: json['passengers_max'] ?? json['max_passengers'] ?? 0,
      registrationNumber:
          json['registration_number'] ?? json['tail_number'] ?? '',
      yearOfProduction: json['year_of_production'] ?? 0,
      slug: json['slug'] ?? '',
      aircraftType: AircraftType.fromJson(
        json['aircraft_type'] ?? json['ac_type'] ?? {},
      ),
      company: Company.fromJson(json['company'] ?? {}),
      baseAirport: BaseAirport.fromJson(json['base_airport'] ?? {}),
      aircraftExtension: json['aircraft_extension'] != null
          ? AircraftExtension.fromJson(json['aircraft_extension'])
          : null,
      images:
          (json['images'] as List<dynamic>?)
              ?.map((img) => AircraftImage.fromJson(img))
              .toList() ??
          [],
      estimatedPrice: _parsePriceField(
        json['price'] ?? json['estimated_price'] ?? json['min_price'],
      ),
      currencyCode: json['currency'] ?? json['currency_code'] ?? 'USD',
    );
  }

  // Get exterior images

  // Get exterior images
  List<String> get exteriorImages {
    return images
        .where((img) => img.tag?.value == 'exterior')
        .map((img) => img.media.path)
        .toList();
  }

  // Get cabin images
  List<String> get cabinImages {
    return images
        .where((img) => img.tag?.value == 'cabin')
        .map((img) => img.media.path)
        .toList();
  }

  // Get all image URLs
  List<String> get allImages {
    return images.map((img) => img.media.path).toList();
  }

  // Get primary image (first exterior or first image)
  String get primaryImage {
    final exterior = exteriorImages;
    if (exterior.isNotEmpty) return exterior.first;
    if (allImages.isNotEmpty) return allImages.first;
    return 'assets/images/homePage/5.png'; // Fallback
  }
}

class AircraftType {
  final int id;
  final String name;
  final String icao;
  final AircraftClass? aircraftClass;

  AircraftType({
    required this.id,
    required this.name,
    required this.icao,
    this.aircraftClass,
  });

  factory AircraftType.fromJson(Map<String, dynamic> json) {
    return AircraftType(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      icao: json['icao'] ?? '',
      aircraftClass: json['aircraft_class'] != null
          ? AircraftClass.fromJson(json['aircraft_class'])
          : null,
    );
  }
}

class AircraftClass {
  final int id;
  final String name;

  AircraftClass({required this.id, required this.name});

  factory AircraftClass.fromJson(Map<String, dynamic> json) {
    return AircraftClass(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}

class Company {
  final int id;
  final String name;
  final String? phone;
  final String? website;
  final String? address;

  Company({
    required this.id,
    required this.name,
    this.phone,
    this.website,
    this.address,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'],
      website: json['website'],
      address: json['address'],
    );
  }
}

class BaseAirport {
  final int id;
  final String name;
  final String? iata;
  final String? icao;

  BaseAirport({required this.id, required this.name, this.iata, this.icao});

  factory BaseAirport.fromJson(Map<String, dynamic> json) {
    return BaseAirport(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      iata: json['iata'],
      icao: json['icao'],
    );
  }
}

class AircraftExtension {
  final bool? cabinCrew;
  final int? divanSeats;
  final bool? lavatory;
  final int? beds;
  final bool? hotMeal;
  final bool? wirelessInternet;
  final bool? entertainmentSystem;
  final String? description;
  final String? cabinHeight;
  final String? cabinLength;
  final String? cabinWidth;
  final String? luggageVolume;
  final bool? satellitePhone;
  final int? sleepingPlaces;

  AircraftExtension({
    this.cabinCrew,
    this.divanSeats,
    this.lavatory,
    this.beds,
    this.hotMeal,
    this.wirelessInternet,
    this.entertainmentSystem,
    this.description,
    this.cabinHeight,
    this.cabinLength,
    this.cabinWidth,
    this.luggageVolume,
    this.satellitePhone,
    this.sleepingPlaces,
  });

  factory AircraftExtension.fromJson(Map<String, dynamic> json) {
    return AircraftExtension(
      cabinCrew: json['cabin_crew'],
      divanSeats: json['divan_seats'],
      lavatory: json['lavatory'],
      beds: json['beds'],
      hotMeal: json['hot_meal'],
      wirelessInternet: json['wireless_internet'],
      entertainmentSystem: json['entertainment_system'],
      description: json['description'],
      cabinHeight: json['cabin_height'],
      cabinLength: json['cabin_length'],
      cabinWidth: json['cabin_width'],
      luggageVolume: json['luggage_volume'],
      satellitePhone: json['satellite_phone'],
      sleepingPlaces: json['sleeping_places'],
    );
  }
}

class AircraftImage {
  final int position;
  final Media media;
  final ImageTag? tag;

  AircraftImage({required this.position, required this.media, this.tag});

  factory AircraftImage.fromJson(Map<String, dynamic> json) {
    // Handle both API formats
    if (json.containsKey('url')) {
      // API format: {"url": "...", "position": 1, "image_type": "exterior"}
      return AircraftImage(
        position: json['position'] ?? 0,
        media: Media(id: 0, path: json['url'] ?? ''),
        tag: json['image_type'] != null
            ? ImageTag(value: json['image_type'], description: null)
            : null,
      );
    } else {
      // Model format: {"position": 1, "media": {...}, "tag": {...}}
      return AircraftImage(
        position: json['position'] ?? 0,
        media: Media.fromJson(json['media'] ?? {}),
        tag: json['tag'] != null ? ImageTag.fromJson(json['tag']) : null,
      );
    }
  }
}

class Media {
  final int id;
  final String path;

  Media({required this.id, required this.path});

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(id: json['id'] ?? 0, path: json['path'] ?? '');
  }
}

class ImageTag {
  final String value;
  final String? description;

  ImageTag({required this.value, this.description});

  factory ImageTag.fromJson(Map<String, dynamic> json) {
    return ImageTag(
      value: json['value'] ?? '',
      description: json['description'],
    );
  }
}

double? _parsePriceField(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9\.-]'), '');
    return double.tryParse(cleaned);
  }
  if (value is Map<String, dynamic>) {
    return _parsePriceField(
      value['price'] ??
          value['amount'] ??
          value['total_price'] ??
          value['value'],
    );
  }
  return null;
}
