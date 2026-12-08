import 'package:flutter/material.dart';

import '../models/transport.dart';

class TransportItem extends StatelessWidget {
  const TransportItem({
    super.key,
    required this.transport,
    required this.onSelectTransport,
  });

  final Transport transport;
  final void Function(Transport transport) onSelectTransport;

  Widget _buildAddress(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(address, style: const TextStyle(fontSize: 16))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = transport.patientName;

    if (transport.time.isNotEmpty) {
      title = '${transport.time}  $title';
    }

    return Card(
      child: InkWell(
        onTap: () => onSelectTransport(transport),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    statusLabels[transport.status]!,
                    style: TextStyle(
                      color: statusColors[transport.status],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildAddress(
                          Icons.trip_origin,
                          Colors.green,
                          transport.fromAddress,
                        ),
                        const SizedBox(height: 4),
                        _buildAddress(
                          Icons.place,
                          Colors.red,
                          transport.toAddress,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    directionIcons[transport.direction],
                    size: 36,
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
