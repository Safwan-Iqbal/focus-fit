class PomodoroSession {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds; 
  final int completedSeconds; 
  final bool isCompleted;
  final DateTime date;

  PomodoroSession({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    required this.completedSeconds,
    required this.isCompleted,
    required this.date,
  });

  factory PomodoroSession.completed({
    required DateTime startTime,
    required DateTime endTime,
    required int durationSeconds,
  }) {
    return PomodoroSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: startTime,
      endTime: endTime,
      durationSeconds: durationSeconds,
      completedSeconds: durationSeconds,
      isCompleted: true,
      date: startTime,
    );
  }

  factory PomodoroSession.fromJson(Map<String, dynamic> json) {
    return PomodoroSession(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      durationSeconds: json['durationSeconds'],
      completedSeconds: json['completedSeconds'],
      isCompleted: json['isCompleted'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationSeconds': durationSeconds,
      'completedSeconds': completedSeconds,
      'isCompleted': isCompleted,
      'date': date.toIso8601String(),
    };
  }
}