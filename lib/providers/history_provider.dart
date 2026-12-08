import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/shift.dart';
import '../models/transport.dart';
import '../services/app_database.dart';

// historia jázd a zmien
class HistoryNotifier extends Notifier<List<Shift>> {
  @override
  List<Shift> build() {
    return [];
  }

  Future<void> load() async {
    final db = await AppDatabase.database;
    final rows = await db.query(
      'shifts',
      where: 'endTime IS NOT NULL',
      orderBy: 'date DESC',
    );
    state = rows.map((row) => Shift.fromMap(row)).toList();
  }

  Future<void> removeShift(Shift shift) async {
    state = state.where((s) => s.date != shift.date).toList();
    final db = await AppDatabase.database;
    await db.delete('shifts', where: 'date = ?', whereArgs: [shift.date]);
    await db.delete('stops', where: 'date = ?', whereArgs: [shift.date]);
    await db.update(
      'transports',
      {'status': TransportStatus.waiting.name},
      where: 'date = ?',
      whereArgs: [shift.date],
    );
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, List<Shift>>(
  HistoryNotifier.new,
);
