import 'package:get/get.dart';
import 'package:jets_of_america/controllers/homeScreen/homeControler.dart';

class JetdetailsControler extends GetxController {
  var images = [
    'assets/images/homePage/5.png',
    'assets/images/homePage/homehero.png',
    'assets/images/planeDetails/6.png',
    'assets/images/planeDetails/1.png',
  ].obs;
  final selectedImage = ''.obs;
  @override
  void onInit() {
    super.onInit();
    if (images.isNotEmpty) {
      selectedImage.value = images.first;
    }
  }

  void setselectedImage(String imagePath) {
    selectedImage.value = imagePath;
  }

  void reset() {
    images.assignAll([
      'assets/images/homePage/5.png',
      'assets/images/homePage/homehero.png',
      'assets/images/planeDetails/6.png',
      'assets/images/planeDetails/1.png',
    ]);
    if (images.isNotEmpty) {
      selectedImage.value = images.first;
    }
  }

  Future<void> fetchDetails(String name) async {
    reset();
    try {
      final homeController = Get.find<HomeControler>();
      final details = await homeController.fetchAircraftDetails(name);
      if (details != null && details.allImages.isNotEmpty) {
        images.assignAll(details.allImages);
        selectedImage.value = details.allImages.first;
      }
    } catch (e) {
      print('Error in fetchDetails: $e');
    }
  }
}
