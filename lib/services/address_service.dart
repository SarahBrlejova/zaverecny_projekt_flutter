import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';

Future<List<Place>> searchAddresses(String query) async {
  final url = Uri.https('photon.komoot.io', '/api/', {
    'q': query,
    'limit': '5',
    'lat': '48.31',
    'lon': '18.09',
  });
  final response = await http.get(url, headers: {'User-Agent': 'prevozy-app'});

  if (response.statusCode != 200) {
    throw Exception('Vyhľadávanie adries nefunguje.');
  }

  final data = jsonDecode(utf8.decode(response.bodyBytes));
  final List<Place> results = [];

  for (final feature in data['features']) {
    final properties = feature['properties'];
    final coordinates = feature['geometry']['coordinates'];

    final String street = properties['name'] ?? properties['street'] ?? '';
    final String number = properties['housenumber'] ?? '';
    final String city = properties['city'] ?? '';

    String label = '$street $number'.trim();

    if (city.isNotEmpty && city != street) {
      label = '$label, $city';
    }

    results.add(
      Place(label: label, latitude: coordinates[1], longitude: coordinates[0]),
    );
  }

  return results;
}

Future<Place> getAddress(double latitude, double longitude) async {
  final url = Uri.https('photon.komoot.io', '/reverse', {
    'lat': '$latitude',
    'lon': '$longitude',
  });
  final response = await http.get(url, headers: {'User-Agent': 'prevozy-app'});

  if (response.statusCode != 200) {
    throw Exception('Adresu sa nepodarilo zistiť.');
  }

  final data = jsonDecode(utf8.decode(response.bodyBytes));
  final properties = data['features'][0]['properties'];

  final String street = properties['street'] ?? properties['name'] ?? '';
  final String number = properties['housenumber'] ?? '';
  final String city = properties['city'] ?? '';

  return Place(
    label: '$street $number, $city',
    latitude: latitude,
    longitude: longitude,
  );
}
