import 'package:flutter/material.dart';

import '../models/place.dart';
import '../services/address_service.dart';

class AddressSearch extends StatefulWidget {
  const AddressSearch({
    super.key,
    required this.label,
    required this.onSelectAddress,
    this.initialText = '',
  });

  final String label;
  final void Function(Place address) onSelectAddress;
  final String initialText;

  @override
  State<AddressSearch> createState() => _AddressSearchState();
}

class _AddressSearchState extends State<AddressSearch> {
  late final TextEditingController _searchController;
  List<Place> _results = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();

    if (query.length < 3) {
      return;
    }

    setState(() => _isSearching = true);

    try {
      _results = await searchAddresses(query);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }

    if (!mounted) return;
    setState(() => _isSearching = false);
  }

  void _selectAddress(Place address) {
    setState(() {
      _searchController.text = address.label;
      _results = [];
    });
    widget.onSelectAddress(address);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(labelText: widget.label),
                onSubmitted: (_) => _search(),
              ),
            ),
            IconButton(onPressed: _search, icon: const Icon(Icons.search)),
          ],
        ),
        if (_isSearching) const LinearProgressIndicator(),
        for (final result in _results)
          ListTile(
            leading: const Icon(Icons.place),
            title: Text(result.label),
            onTap: () => _selectAddress(result),
          ),
      ],
    );
  }
}
