class EyeExercise {
  final String id;
  final String name;
  final String icon;
  final int durationSeconds;
  final String description;

  EyeExercise({
    required this.id,
    required this.name,
    required this.icon,
    required this.durationSeconds,
    required this.description,
  });

  factory EyeExercise.blink() {
    return EyeExercise(
      id: 'blink',
      name: 'Blink Exercise',
      icon: '👁️',
      durationSeconds: 30,
      description: 'Blink slowly and naturally. Close your eyes gently for 2 seconds, then open. Repeat.',
    );
  }

  factory EyeExercise.rotation() {
    return EyeExercise(
      id: 'rotation',
      name: 'Eye Rotation',
      icon: '🔄',
      durationSeconds: 45,
      description: 'Roll your eyes in a circular motion. First clockwise, then counter-clockwise.',
    );
  }

  factory EyeExercise.palming() {
    return EyeExercise(
      id: 'palming',
      name: 'Palming',
      icon: '👐',
      durationSeconds: 60,
      description: 'Rub your palms together to generate heat. Gently cup them over your closed eyes.',
    );
  }

  factory EyeExercise.focusShift() {
    return EyeExercise(
      id: 'focus_shift',
      name: 'Focus Shift',
      icon: '📏',
      durationSeconds: 40,
      description: 'Look at a distant object for 10 seconds, then shift focus to a near object. Repeat.',
    );
  }

  static List<EyeExercise> getAll() {
    return [
      EyeExercise.blink(),
      EyeExercise.rotation(),
      EyeExercise.palming(),
      EyeExercise.focusShift(),
    ];
  }

  static EyeExercise? fromId(String id) {
    return getAll().firstWhere(
      (exercise) => exercise.id == id,
      orElse: () => EyeExercise.blink(),
    );
  }
}