import 'package:get_storage/get_storage.dart';

class HomeDataService {
  static const String _focusSessionsKey = 'focus_sessions';
  static const String _breaksTakenKey = 'breaks_taken';
  static const String _totalFocusSecondsKey = 'total_focus_seconds';
  static const String _dailyFocusGoalKey = 'daily_focus_goal';
  static const String _activitiesKey = 'recent_activities';
  
  final GetStorage _storage = GetStorage();

  HomeDataService() {
    print('📦 [HomeDataService] Initialized');
  }

  int getFocusSessions() {
    final value = _storage.read(_focusSessionsKey) ?? 0;
    print('📊 [HomeDataService] Focus sessions: $value');
    return value;
  }

  void incrementFocusSessions() {
    final current = getFocusSessions();
    _storage.write(_focusSessionsKey, current + 1);
    print('📊 [HomeDataService] Focus sessions incremented to ${current + 1}');
  }

  int getBreaksTaken() {
    final value = _storage.read(_breaksTakenKey) ?? 0;
    print('📊 [HomeDataService] Breaks taken: $value');
    return value;
  }

  void incrementBreaksTaken() {
    final current = getBreaksTaken();
    _storage.write(_breaksTakenKey, current + 1);
    print('📊 [HomeDataService] Breaks incremented to ${current + 1}');
  }

  int getTotalFocusSeconds() {
    final value = _storage.read(_totalFocusSecondsKey) ?? 0;
    print('📊 [HomeDataService] Total focus: ${value ~/ 60}m');
    return value;
  }

  void addFocusSeconds(int seconds) {
    final current = getTotalFocusSeconds();
    _storage.write(_totalFocusSecondsKey, current + seconds);
    print('📊 [HomeDataService] Added ${seconds}s, total: ${(current + seconds) ~/ 60}m');
  }

  int getDailyFocusGoal() {
    return _storage.read(_dailyFocusGoalKey) ?? 4 * 60 * 60; // Default 4 hours
  }

  void setDailyFocusGoal(int seconds) {
    _storage.write(_dailyFocusGoalKey, seconds);
    print('📊 [HomeDataService] Daily goal set to ${seconds ~/ 3600}h');
  }

  List<Map<String, String>> getActivities() {
    final data = _storage.read<List>(_activitiesKey) ?? [];
    final activities = data.map((item) => Map<String, String>.from(item)).toList();
    print('📊 [HomeDataService] Activities: ${activities.length}');
    return activities;
  }

  void addActivity(String time, String activity) {
    final activities = getActivities();
    activities.insert(0, {'time': time, 'activity': activity});
    if (activities.length > 50) {
      activities.removeLast();
    }
    _storage.write(_activitiesKey, activities);
    print('📝 [HomeDataService] Added activity: $activity');
  }

  void resetDailyData() {
    print('🔄 [HomeDataService] Resetting daily data');
    _storage.remove(_focusSessionsKey);
    _storage.remove(_breaksTakenKey);
    _storage.remove(_totalFocusSecondsKey);
    _storage.remove(_activitiesKey);
  }

  // Clear all data
  void clearAllData() {
    print('🗑️ [HomeDataService] Clearing all data');
    _storage.remove(_focusSessionsKey);
    _storage.remove(_breaksTakenKey);
    _storage.remove(_totalFocusSecondsKey);
    _storage.remove(_dailyFocusGoalKey);
    _storage.remove(_activitiesKey);
  }
}