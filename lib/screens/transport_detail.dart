import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transport.dart';
import '../providers/transports_provider.dart';
import 'transport_form.dart';

class TransportDetailScreen extends ConsumerWidget {
  const TransportDetailScreen({super.key, required this.transportId});

  final String transportId;

  Widget _buildInfo(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  Future<void> _editTransport(
    BuildContext context,
    WidgetRef ref,
    Transport transport,
  ) async {
    final editedTransport = await Navigator.of(context).push<Transport>(
      MaterialPageRoute(
        builder: (ctx) =>
            TransportFormScreen(date: transport.date, transport: transport),
      ),
    );

    if (editedTransport == null) {
      return;
    }

    ref.read(transportsProvider.notifier).updateTransport(editedTransport);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transports = ref
        .watch(transportsProvider)
        .where((t) => t.id == transportId)
        .toList();

    if (transports.isEmpty) {
      return const Scaffold();
    }

    final transport = transports.first;
    final nextStatus = transport.nextStatus;

    return Scaffold(
      appBar: AppBar(
        title: Text(transport.patientName),
        actions: [
          IconButton(
            onPressed: () => _editTransport(context, ref, transport),
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(transportsProvider.notifier).removeTransport(transport);
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildInfo(Icons.flag, 'Stav', statusLabels[transport.status]!),
            _buildInfo(
              Icons.swap_horiz,
              'Typ',
              directionLabels[transport.direction]!,
            ),
            if (transport.time.isNotEmpty)
              _buildInfo(Icons.schedule, 'Čas', transport.time),
            _buildInfo(Icons.home, 'Odkiaľ', transport.fromAddress),
            _buildInfo(Icons.local_hospital, 'Kam', transport.toAddress),
            _buildInfo(
              mobilityIcons[transport.mobility]!,
              'Pohyblivosť',
              mobilityLabels[transport.mobility]!,
            ),
            if (transport.phone.isNotEmpty)
              _buildInfo(Icons.phone, 'Telefón', transport.phone),
            if (transport.note.isNotEmpty)
              _buildInfo(Icons.notes, 'Poznámka', transport.note),
            const SizedBox(height: 16),
            if (nextStatus != null)
              ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(transportsProvider.notifier)
                      .changeStatus(transport, nextStatus);
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text('Zmeniť na: ${statusLabels[nextStatus]}'),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
