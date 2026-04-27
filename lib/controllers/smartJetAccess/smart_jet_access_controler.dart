import 'package:get/get.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/services/smartJetAccess/smart_jet_access_service.dart';

class SmartJetAccessControler extends GetxController {
  final SmartJetAccessService _service = SmartJetAccessService();

  var availabilities = <Availability>[].obs;
  var isLoading = false.obs;

  // Local cache to avoid re-fetching images for the same aircraft type
  final Map<String, List<String>> _imageCache = {};

  @override
  void onInit() {
    super.onInit();
    fetchAvailabilities();
  }

  Future<void> fetchAvailabilities() async {
    isLoading.value = true;
    try {
      String? nextUrl;
      bool firstLoad = true;

      // Start loop for pagination
      do {
        print('Fetching availabilities... URL: ${nextUrl ?? "Initial"}');

        // Pass nextUrl to service
        final response = await _service.fetchAvailabilities(nextUrl: nextUrl);

        if (response != null) {
          final results = response.results;
          nextUrl = response.next; // Update nextUrl for next iteration

          if (results.isNotEmpty) {
            // --- Image Fetching For Batch ---
            // Get unique aircraft types in this batch that are NOT in cache
            final uniqueTypesToFetch = results
                .map((e) => e.aircraftType)
                .where((type) => !_imageCache.containsKey(type))
                .toSet();

            print(
              '  Found ${uniqueTypesToFetch.length} new unique aircraft types to fetch in batch.',
            );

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

            // --- Update State ---
            if (firstLoad) {
              availabilities.assignAll(results);
              firstLoad = false;
              // Stop showing global loading spinner after first page
              isLoading.value = false;
            } else {
              availabilities.addAll(results);
              availabilities.refresh(); // Ensure UI updates
            }

            print(
              '  ✓ Added ${results.length} availabilities. Total: ${availabilities.length}',
            );
          } else {
            // No results in this page ?
            print('  No results in this page.');
          }
        } else {
          print('  Result was null, stopping.');
          break; // Stop if error
        }
      } while (nextUrl != null);

      print(
        '✓ Finished loading all availabilities. Total: ${availabilities.length}',
      );
    } finally {
      isLoading.value = false;
    }
  }
}
