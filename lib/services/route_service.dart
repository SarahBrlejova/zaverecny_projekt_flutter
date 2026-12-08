import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';

Future<double> getDistanceKm(Place from, Place to) async {
  final url = Uri.parse(
    'https://router.project-osrm.org/route/v1/driving/'
    '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
    '?overview=false',
  );
  final response = await http.get(url, headers: {'User-Agent': 'prevozy-app'});

  if (response.statusCode != 200) {
    throw Exception('Vzdialenosť sa nepodarilo vypočítať.');
  }

  final data = jsonDecode(response.body);
  final meters = data['routes'][0]['distance'];

  return meters / 1000;
}
