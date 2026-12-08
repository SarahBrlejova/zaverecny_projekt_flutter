import 'transport.dart';

class Stop {
  Stop({
    String? id,
    required this.date,
    required this.time,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.km,
  }) : id = id ?? uuid.v4();

  final String id;
  final String date;
  final String time;
  final String address;
  final double latitude;
  final double longitude;
  final double km;

  Map<String, Object> toMap() {
    return {
      'id': id,
      'date': date,
      'time': time,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'km': km,
    };
  }

  factory Stop.fromMap(Map<String, Object?> map) {
    return Stop(
      id: map['id'] as String,
      date: map['date'] as String,
      time: map['time'] as String,
      address: map['address'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      km: (map['km'] as num).toDouble(),
    );
  }
}
