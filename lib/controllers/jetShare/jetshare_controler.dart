import 'package:get/get.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/services/smartJetAccess/smart_jet_access_service.dart';

class JetshareControler extends GetxController {
  final SmartJetAccessService _service = SmartJetAccessService();

  var selectedInd = 0.obs;
  var allFlights = <Availability>[].obs;
  var highSavingFlights = <Availability>[].obs;
  var departingSoonFlights = <Availability>[].obs;
  var isLoading = false.obs;

  // Local cache to avoid re-fetching images for the same aircraft type
  final Map<String, List<String>> _imageCache = {};

  @override
  void onInit() {
    super.onInit();
    fetchAllAvailabilities();
  }

  void changeTab(int index) {
    selectedInd.value = index;
  }

  Future<void> fetchAllAvailabilities() async {
    isLoading.value = true;
    try {
      final response = await _service.fetchAvailabilities();
      if (response != null) {
        final results = response.results;

        // Get unique aircraft types for image fetching that are NOT in cache
        final uniqueTypesToFetch = results
            .map((e) => e.aircraftType)
            .where((type) => !_imageCache.containsKey(type))
            .toSet();

        // Fetch images for each NEW unique type in parallel
        if (uniqueTypesToFetch.isNotEmpty) {
          final fetchTasks = uniqueTypesToFetch.map((type) async {
            final images = await _service.fetchAircraftTypeImages(type);
            if (images.isNotEmpty) {
              _imageCache[type] = images;
            }
          });

          await Future.wait(fetchTasks);
        }

        // Enrich availability objects with images from cache
        for (final avail in results) {
          if (_imageCache.containsKey(avail.aircraftType)) {
            avail.images = _imageCache[avail.aircraftType]!;
          }
        }

        // All flights
        allFlights.value = results;

        // High saving flights - sorted by price (ascending)
        final sortedByPrice = List<Availability>.from(results);
        sortedByPrice.sort((a, b) => a.price.compareTo(b.price));
        highSavingFlights.value = sortedByPrice;

        // Departing soon flights - sorted by departure date
        final sortedByDate = List<Availability>.from(results);
        sortedByDate.sort((a, b) {
          try {
            final dateA = DateTime.parse(a.fromDateUtc);
            final dateB = DateTime.parse(b.fromDateUtc);
            return dateA.compareTo(dateB);
          } catch (e) {
            return 0;
          }
        });
        departingSoonFlights.value = sortedByDate;

        print('✓ Loaded ${results.length} jet share flights');
      }
    } catch (e) {
      print('Error fetching jet share availabilities: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
