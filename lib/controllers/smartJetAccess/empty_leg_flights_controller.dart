import 'package:get/get.dart';
import 'package:jets_of_america/services/model/smartJetAcces/smartJetAccessModel.dart';
import 'package:jets_of_america/services/smartJetAccess/smart_jet_access_service.dart';

class EmptyLegFlightsController extends GetxController {
  final SmartJetAccessService _service = SmartJetAccessService();

  var emptyLegs = <Availability>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEmptyLegs();
  }

  Future<void> fetchEmptyLegs() async {
    isLoading.value = true;
    try {
      final results = await _service.fetchAllEmptyLegs();

      // Get unique aircraft types
      final uniqueTypes = results.map((e) => e.aircraftType).toSet();

      // Fetch images for each unique type
      final Map<String, List<String>> typeToImages = {};

      for (final type in uniqueTypes) {
        final images = await _service.fetchAircraftTypeImages(type);
        if (images.isNotEmpty) {
          typeToImages[type] = images;
        }
      }

      // Enrich availability objects with images
      for (final avail in results) {
        if (typeToImages.containsKey(avail.aircraftType)) {
          avail.images = typeToImages[avail.aircraftType]!;
        }
      }

      emptyLegs.assignAll(results);
      print('✓ Loaded ${results.length} empty legs');
      print('✓ Images loaded for ${typeToImages.length} aircraft types');
    } finally {
      isLoading.value = false;
    }
  }
}
