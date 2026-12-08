import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/place.dart';
import '../models/transport.dart';
import '../providers/shift_provider.dart';
import '../providers/stops_provider.dart';
import '../providers/transports_provider.dart';
import '../services/location_service.dart';
import '../widgets/ambulance_icon.dart';
import '../widgets/km_dialog.dart';
import '../widgets/shift_card.dart';
import '../widgets/stop_item.dart';
import '../widgets/transport_item.dart';
import 'history.dart';
import 'transport_detail.dart';
import 'transport_form.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  int _selectedTab = 0;
  late Future<void> _loadFuture;

  String get _dateKey => dateFormatter.format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _loadDay();
  }

  void _loadDay() {
    _loadFuture = Future.wait([
      ref.read(transportsProvider.notifier).load(_dateKey),
      ref.read(stopsProvider.notifier).load(_dateKey),
      ref.read(shiftProvider.notifier).load(_dateKey),
    ]);
  }

  void _changeDay(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
      _loadDay();
    });
  }

  Future<void> _openHistory() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (ctx) => const HistoryScreen()));

    setState(() {
      _loadDay();
    });
  }

  void _openTransport(Transport transport) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => TransportDetailScreen(transportId: transport.id),
      ),
    );
  }

  Future<void> _addTransport() async {
    final newTransport = await Navigator.of(context).push<Transport>(
      MaterialPageRoute(builder: (ctx) => TransportFormScreen(date: _dateKey)),
    );

    if (newTransport == null) {
      return;
    }

    ref.read(transportsProvider.notifier).addTransport(newTransport);
  }

  double _routeKm() {
    double totalKm = 0;
    for (final stop in ref.read(stopsProvider)) {
      totalKm += stop.km;
    }
    return totalKm;
  }

  Future<void> _startShift() async {
    final startKm = await showDialog<int>(
      context: context,
      builder: (ctx) => const KmDialog(title: 'Začiatok zmeny'),
    );

    if (startKm == null) {
      return;
    }

    _showLoading('Začínam zmenu…');

    await ref.read(shiftProvider.notifier).startShift(_dateKey, startKm);
    await _addCurrentPlace();

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _showLoading(String text) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  Future<void> _addPlace(Place place) async {
    try {
      await ref.read(stopsProvider.notifier).addPlace(_dateKey, place);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kilometre sa nepodarilo vypočítať.')),
      );
    }
  }

  Future<void> _addCurrentPlace() async {
    try {
      final place = await getCurrentPlace();

      if (place != null) {
        await _addPlace(place);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Polohu sa nepodarilo zistiť.')),
      );
    }
  }

  Future<void> _endShift() async {
    _showLoading('Ukončujem zmenu…');

    await _addCurrentPlace();
    await ref.read(shiftProvider.notifier).endShift(_routeKm());

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: TextButton(
        onPressed: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.red : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildTransport(Transport transport) {
    return Dismissible(
      key: ValueKey(transport.id),
      background: Container(
        color: Colors.green,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.arrow_forward, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.grey,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          final previousStatus = transport.previousStatus;
          if (previousStatus == null) {
            return false;
          }

          ref
              .read(transportsProvider.notifier)
              .changeStatus(transport, previousStatus);

          final place = transport.placeForStatus(transport.status);
          if (place != null) {
            ref.read(stopsProvider.notifier).removeLastAt(place);
          }
          return false;
        }

        final nextStatus = transport.nextStatus;
        if (nextStatus == null) {
          return false;
        }

        ref
            .read(transportsProvider.notifier)
            .changeStatus(transport, nextStatus);

        final shift = ref.read(shiftProvider);
        final place = transport.placeForStatus(nextStatus);

        if (shift != null && !shift.isEnded && place != null) {
          _addPlace(place);
        }

        return false;
      },
      child: TransportItem(
        transport: transport,
        onSelectTransport: _openTransport,
      ),
    );
  }

  Widget _buildDay() {
    final shift = ref.watch(shiftProvider);
    final transports = ref.watch(transportsProvider);
    final stops = ref.watch(stopsProvider);

    return ListView(
      children: [
        ShiftCard(
          shift: shift,
          routeKm: _routeKm(),
          onStartShift: _startShift,
          onEndShift: _endShift,
        ),
        Row(children: [_buildTab('Pacienti', 0), _buildTab('Jazdy', 1)]),
        if (_selectedTab == 0 && transports.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: AmbulanceIcon(size: 60)),
          ),
        if (_selectedTab == 0)
          for (final transport in transports) _buildTransport(transport),
        if (_selectedTab == 1 && stops.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Zatiaľ žiadne jazdy.')),
          ),
        if (_selectedTab == 1)
          for (var i = 0; i < stops.length; i++)
            StopItem(stop: stops[i], isFirst: i == 0),
        const SizedBox(height: 80),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prevozy'),
        actions: [
          IconButton(onPressed: _openHistory, icon: const Icon(Icons.history)),
        ],
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => _changeDay(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                DateFormat('d. M. yyyy').format(_selectedDate),
                style: const TextStyle(fontSize: 18),
              ),
              IconButton(
                onPressed: () => _changeDay(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: FutureBuilder(
              future: _loadFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _buildDay();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton(
              onPressed: _addTransport,
              child: const Icon(Icons.person_add),
            )
          : null,
    );
  }
}
