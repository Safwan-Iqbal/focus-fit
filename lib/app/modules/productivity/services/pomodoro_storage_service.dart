import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../models/pomodoro_session.dart';

class PomodoroStorageService {
  static const String _sessionsKey = 'pomodoro_sessions';
  final GetStorage _storage = GetStorage();

  void saveSessions(List<PomodoroSession> sessions) {
    final jsonList = sessions.map((s) => s.toJson()).toList();
    _storage.write(_sessionsKey, jsonEncode(jsonList));
  }

  List<PomodoroSession> loadSessions() {
    try {
      final jsonString = _storage.read<String>(_sessionsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => PomodoroSession.fromJson(json)).toList();
    } catch (e) {
      print('Error loading sessions: $e');
      return [];
    }
  }

  void addSession(PomodoroSession session) {
    final sessions = loadSessions();
    sessions.add(session);
    saveSessions(sessions);
  }

  void clearAllSessions() {
    _storage.remove(_sessionsKey);
  }
}