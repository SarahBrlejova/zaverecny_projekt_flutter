String formatDuration(Duration duration) {
  return '${duration.inHours} h ${duration.inMinutes % 60} min';
}

class Shift {
  const Shift({
    required this.date,
    required this.startTime,
    required this.startKm,
    this.endTime,
    this.endKm,
    this.routeKm,
  });

  final String date;
  final DateTime startTime;
  final int startKm;
  final DateTime? endTime;
  final int? endKm;
  final double? routeKm;

  // zistí, či je služba ukončená
  bool get isEnded => endTime != null;

  // zistí, koľko kilometrov sa odjazdilo
  int get drivenKm => (endKm ?? startKm) - startKm;

  // zistí, koľko hodín sa odpracovalo
  Duration get workedTime => (endTime ?? DateTime.now()).difference(startTime);

  Map<String, Object?> toMap() {
    return {
      'date': date,
      'startTime': startTime.toIso8601String(),
      'startKm': startKm,
      'endTime': endTime?.toIso8601String(),
      'endKm': endKm,
      'routeKm': routeKm,
    };
  }

  factory Shift.fromMap(Map<String, Object?> map) {
    final endTime = map['endTime'] as String?;

    return Shift(
      date: map['date'] as String,
      startTime: DateTime.parse(map['startTime'] as String),
      startKm: map['startKm'] as int,
      endTime: endTime == null ? null : DateTime.parse(endTime),
      endKm: map['endKm'] as int?,
      routeKm: (map['routeKm'] as num?)?.toDouble(),
    );
  }
}
