import 'package:get/get.dart';

class TabBarController extends GetxController {
  final RxInt _selectedIndex = 0.obs;
  int get selectedIndex => _selectedIndex.value;
  final RxList<Map<String, String>> tabsData = <Map<String, String>>[
    {
      'title': "Overview",
      'content':
          'The Gulfstream G650 represents the pinnacle of business aviation. With its spacious cabin, advanced technology, and exceptional performance',
    },
    {
      'title': 'Features',
      'content':
          'High-speed internet, ultra-long range, customisable interiors . With its spacious cabin, advanced technology, and exceptional performance ',
    },
    {
      'title': 'Specs',
      'content':
          'The Gulfstream G650 represents the pinnacle of business aviation. With its spacious cabin, advanced technology, and exceptional performance',
    },
  ].obs;

  void updateOverview(String newContent) {
    tabsData[0] = {'title': 'Overview', 'content': newContent};
    tabsData.refresh();
  }

  void changeTab(int index) {
    _selectedIndex.value = index;
  }

  String get currentTabContent => tabsData[selectedIndex]['content']!;
}
