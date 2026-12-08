import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/shift.dart';

class ShiftCard extends StatelessWidget {
  const ShiftCard({
    super.key,
    required this.shift,
    required this.routeKm,
    required this.onStartShift,
    required this.onEndShift,
  });

  final Shift? shift;
  final double routeKm;
  final void Function() onStartShift;
  final void Function() onEndShift;

  Widget _buildValue(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (shift == null) {
      return Card(
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ElevatedButton.icon(
              onPressed: onStartShift,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Začať zmenu'),
            ),
          ),
        ),
      );
    }

    final timeFormat = DateFormat('HH:mm');
    String timeText = 'od ${timeFormat.format(shift!.startTime)}';

    if (shift!.isEnded) {
      timeText =
          '${timeFormat.format(shift!.startTime)} – '
          '${timeFormat.format(shift!.endTime!)}';
    }

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _buildValue('Čas', timeText),
                _buildValue('Odpracované', formatDuration(shift!.workedTime)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildValue(
                  'Tachometer',
                  shift!.isEnded ? '${shift!.endKm}' : '${shift!.startKm}',
                ),
                _buildValue('Najazdené', '${routeKm.toStringAsFixed(1)} km'),
              ],
            ),
            if (!shift!.isEnded) const SizedBox(height: 12),
            if (!shift!.isEnded)
              ElevatedButton.icon(
                onPressed: onEndShift,
                icon: const Icon(Icons.flag),
                label: const Text('Ukončiť zmenu'),
              ),
          ],
        ),
      ),
    );
  }
}
