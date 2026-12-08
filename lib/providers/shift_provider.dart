import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/shift.dart';
import '../services/app_database.dart';

// zmena pre vybraný deň, null ak ešte nezačala
class ShiftNotifier extends Notifier<Shift?> {
  @override
  Shift? build() {
    return null;
  }

  // načíta zmenu daného dňa z databázy
  Future<void> load(String date) async {
    final db = await AppDatabase.database;
    final rows = await db.query('shifts', where: 'date = ?', whereArgs: [date]);

    if (rows.isEmpty) {
      state = null;
    } else {
      state = Shift.fromMap(rows.first);
    }
  }

  // začiatok zmeny s počiatočným stavom tachometra
  Future<void> startShift(String date, int startKm) async {
    final shift = Shift(
      date: date,
      startTime: DateTime.now(),
      startKm: startKm,
    );
    final db = await AppDatabase.database;
    await db.insert('shifts', shift.toMap());
    state = shift;
  }

  // koniec zmeny, konečný tachometer = začiatok + najazdené km
  Future<void> endShift(double routeKm) async {
    final shift = Shift(
      date: state!.date,
      startTime: state!.startTime,
      startKm: state!.startKm,
      endTime: DateTime.now(),
      endKm: state!.startKm + routeKm.round(),
      routeKm: routeKm,
    );
    final db = await AppDatabase.database;
    await db.update(
      'shifts',
      shift.toMap(),
      where: 'date = ?',
      whereArgs: [shift.date],
    );
    state = shift;
  }
}

final shiftProvider = NotifierProvider<ShiftNotifier, Shift?>(
  ShiftNotifier.new,
);
