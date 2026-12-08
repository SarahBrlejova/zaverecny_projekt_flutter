import 'package:location/location.dart';

import '../models/place.dart';
import 'address_service.dart';

Future<Place?> getCurrentPlace() async {
  final location = Location();

  bool serviceEnabled = await location.serviceEnabled();
  if (!serviceEnabled) {
    serviceEnabled = await location.requestService();
    if (!serviceEnabled) {
      return null;
    }
  }

  PermissionStatus permission = await location.hasPermission();
  if (permission == PermissionStatus.denied) {
    permission = await location.requestPermission();
    if (permission != PermissionStatus.granted) {
      return null;
    }
  }

  final locationData = await location.getLocation();

  return getAddress(locationData.latitude, locationData.longitude);
}
