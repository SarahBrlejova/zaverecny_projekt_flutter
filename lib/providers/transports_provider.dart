import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transport.dart';
import '../services/app_database.dart';

class TransportsNotifier extends Notifier<List<Transport>> {
  String _date = '';

  @override
  List<Transport> build() {
    return [];
  }

  Future<void> load(String date) async {
    _date = date;
    final db = await AppDatabase.database;
    final rows = await db.query(
      'transports',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'time',
    );
    state = rows.map((row) => Transport.fromMap(row)).toList();
  }

  Future<void> addTransport(Transport transport) async {
    final db = await AppDatabase.database;
    await db.insert('transports', transport.toMap());
    await load(_date);
  }

  Future<void> updateTransport(Transport transport) async {
    final db = await AppDatabase.database;
    await db.update(
      'transports',
      transport.toMap(),
      where: 'id = ?',
      whereArgs: [transport.id],
    );
    await load(_date);
  }

  Future<void> changeStatus(Transport transport, TransportStatus status) async {
    await updateTransport(transport.copyWith(status: status));
  }

  Future<void> removeTransport(Transport transport) async {
    state = state.where((t) => t.id != transport.id).toList();
    final db = await AppDatabase.database;
    await db.delete('transports', where: 'id = ?', whereArgs: [transport.id]);
  }
}

final transportsProvider =
    NotifierProvider<TransportsNotifier, List<Transport>>(
      TransportsNotifier.new,
    );
