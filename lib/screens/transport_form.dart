import 'package:flutter/material.dart';

import '../models/place.dart';
import '../models/transport.dart';
import '../widgets/address_search.dart';

class TransportFormScreen extends StatefulWidget {
  const TransportFormScreen({super.key, required this.date, this.transport});

  final String date;
  final Transport? transport;

  @override
  State<TransportFormScreen> createState() => _TransportFormScreenState();
}

class _TransportFormScreenState extends State<TransportFormScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  Place? _from;
  Place? _to;
  TimeOfDay? _time;
  TransportDirection _direction = TransportDirection.toHospital;
  Mobility _mobility = Mobility.walking;

  @override
  void initState() {
    super.initState();

    final transport = widget.transport;

    if (transport != null) {
      _nameController.text = transport.patientName;
      _phoneController.text = transport.phone;
      _noteController.text = transport.note;
      _from = transport.fromPlace;
      _to = transport.toPlace;
      if (transport.time.isNotEmpty) {
        final parts = transport.time.split(':');
        _time = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
      _direction = transport.direction;
      _mobility = transport.mobility;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );

    if (pickedTime == null) {
      return;
    }

    setState(() {
      _time = pickedTime;
    });
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _saveTransport() {
    if (_nameController.text.trim().isEmpty || _from == null || _to == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vyplň meno, odkiaľ a kam.')),
      );
      return;
    }

    final transport = Transport(
      id: widget.transport?.id,
      date: widget.date,
      patientName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      fromAddress: _from!.label,
      fromLatitude: _from!.latitude,
      fromLongitude: _from!.longitude,
      toAddress: _to!.label,
      toLatitude: _to!.latitude,
      toLongitude: _to!.longitude,
      time: _time == null ? '' : _formatTime(_time!),
      direction: _direction,
      mobility: _mobility,
      note: _noteController.text.trim(),
      status: widget.transport?.status ?? TransportStatus.waiting,
    );

    Navigator.of(context).pop(transport);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transport == null ? 'Nový pacient' : 'Upraviť pacienta',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Meno pacienta'),
            ),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefón'),
            ),
            AddressSearch(
              label: 'Odkiaľ',
              initialText: _from?.label ?? '',
              onSelectAddress: (address) {
                _from = address;
              },
            ),
            AddressSearch(
              label: 'Kam',
              initialText: _to?.label ?? '',
              onSelectAddress: (address) {
                _to = address;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _time == null
                        ? 'Čas (nepovinný)'
                        : 'Čas: ${_formatTime(_time!)}',
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule),
                  label: const Text('Vybrať čas'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<TransportDirection>(
                    value: _direction,
                    isExpanded: true,
                    items: TransportDirection.values
                        .map(
                          (direction) => DropdownMenuItem(
                            value: direction,
                            child: Text(directionLabels[direction]!),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _direction = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<Mobility>(
                    value: _mobility,
                    isExpanded: true,
                    items: Mobility.values
                        .map(
                          (mobility) => DropdownMenuItem(
                            value: mobility,
                            child: Text(mobilityLabels[mobility]!),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _mobility = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Poznámka'),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveTransport,
              icon: const Icon(Icons.save),
              label: const Text('Uložiť'),
            ),
          ],
        ),
      ),
    );
  }
}
