import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/place.dart';
import '../models/stop.dart';
import '../services/app_database.dart';
import '../services/route_service.dart';

class StopsNotifier extends Notifier<List<Stop>> {
  @override
  List<Stop> build() {
    return [];
  }

  Future<void> load(String date) async {
    final db = await AppDatabase.database;
    final rows = await db.query(
      'stops',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'rowid',
    );
    state = rows.map((row) => Stop.fromMap(row)).toList();
  }

  Future<void> addPlace(String date, Place place) async {
    double km = 0;

    if (state.isNotEmpty) {
      final lastStop = state.last;
      final lastPlace = Place(
        label: lastStop.address,
        latitude: lastStop.latitude,
        longitude: lastStop.longitude,
      );
      km = await getDistanceKm(lastPlace, place);
    }

    final stop = Stop(
      date: date,
      time: DateFormat('HH:mm').format(DateTime.now()),
      address: place.label,
      latitude: place.latitude,
      longitude: place.longitude,
      km: km,
    );

    final db = await AppDatabase.database;
    await db.insert('stops', stop.toMap());
    state = [...state, stop];
  }

  Future<void> removeLastAt(Place place) async {
    if (state.isEmpty || state.last.address != place.label) {
      return;
    }

    final lastStop = state.last;
    state = state.where((s) => s.id != lastStop.id).toList();
    final db = await AppDatabase.database;
    await db.delete('stops', where: 'id = ?', whereArgs: [lastStop.id]);
  }
}

final stopsProvider = NotifierProvider<StopsNotifier, List<Stop>>(
  StopsNotifier.new,
);
