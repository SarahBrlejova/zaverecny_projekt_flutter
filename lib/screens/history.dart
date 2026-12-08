import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/shift.dart';
import '../models/transport.dart';
import '../providers/history_provider.dart';
import '../widgets/ambulance_icon.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = ref.read(historyProvider.notifier).load();
  }

  @override
  Widget build(BuildContext context) {
    final shifts = ref.watch(historyProvider);
    final thisMonth = dateFormatter.format(DateTime.now()).substring(0, 7);
    final timeFormat = DateFormat('HH:mm');

    int monthKm = 0;
    Duration monthTime = Duration.zero;
    for (final shift in shifts) {
      if (shift.date.startsWith(thisMonth)) {
        monthKm += shift.drivenKm;
        monthTime += shift.workedTime;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('História')),
      body: FutureBuilder(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: const Icon(Icons.calendar_month, size: 36),
                  title: const Text('Tento mesiac'),
                  subtitle: Text(
                    '$monthKm km  •  ${formatDuration(monthTime)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: shifts.length,
                  itemBuilder: (ctx, index) {
                    final shift = shifts[index];

                    return Dismissible(
                      key: ValueKey(shift.date),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        ref.read(historyProvider.notifier).removeShift(shift);
                      },
                      child: ListTile(
                        leading: const AmbulanceIcon(size: 24),
                        title: Text(
                          DateFormat('d. M. yyyy')
                              .format(DateTime.parse(shift.date)),
                        ),
                        subtitle: Text(
                          '${timeFormat.format(shift.startTime)} – '
                          '${timeFormat.format(shift.endTime!)}  '
                          '(${formatDuration(shift.workedTime)})\n'
                          'Tachometer: '
                          '${shift.startKm} → ${shift.endKm}',
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          '${shift.drivenKm} km',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
