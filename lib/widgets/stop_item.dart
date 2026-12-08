import 'package:flutter/material.dart';

import '../models/stop.dart';

class StopItem extends StatelessWidget {
  const StopItem({super.key, required this.stop, required this.isFirst});

  final Stop stop;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(stop.time, style: const TextStyle(fontSize: 16)),
      title: Text(stop.address),
      subtitle: isFirst ? const Text('Štart') : null,
      trailing: Text(
        isFirst ? '' : '+ ${stop.km.toStringAsFixed(1)} km',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
