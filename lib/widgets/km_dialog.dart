import 'package:flutter/material.dart';

class KmDialog extends StatefulWidget {
  const KmDialog({super.key, required this.title});

  final String title;

  @override
  State<KmDialog> createState() => _KmDialogState();
}

class _KmDialogState extends State<KmDialog> {
  final _kmController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _kmController.dispose();
    super.dispose();
  }

  void _save() {
    final km = int.tryParse(_kmController.text);

    if (km == null) {
      setState(() {
        _errorText = 'Zadaj stav tachometra.';
      });
      return;
    }

    Navigator.of(context).pop(km);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _kmController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Stav tachometra (km)',
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Zrušiť'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Uložiť')),
      ],
    );
  }
}
