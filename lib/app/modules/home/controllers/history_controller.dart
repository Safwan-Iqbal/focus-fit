import 'package:get/get.dart';
import '../../home/services/home_data_service.dart';

class HistoryController extends GetxController {
  final HomeDataService _dataService = HomeDataService();
  
  final RxList<Map<String, String>> activities = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadActivities();
  }

  void _loadActivities() {
    activities.assignAll(_dataService.getActivities());
  }
}