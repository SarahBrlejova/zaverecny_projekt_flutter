import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'place.dart';

// generuje jedinečné id pre každého pacienta
const uuid = Uuid();

// formát dátumu, pod ktorým sa pacient ukladá do databázy
final dateFormatter = DateFormat('yyyy-MM-dd');

// typ prevozu
enum TransportDirection { toHospital, home, roundTrip }

// ako sa pacient prepravuje
enum Mobility { walking, wheelchair, lying }

// stavy pacienta počas prevozu
enum TransportStatus { waiting, onBoard, atHospital, onBoardBack, unloaded }

const directionLabels = {
  TransportDirection.toHospital: 'Do nemocnice',
  TransportDirection.home: 'Domov',
  TransportDirection.roundTrip: 'Spiatočne',
};

const directionIcons = {
  TransportDirection.toHospital: Icons.local_hospital,
  TransportDirection.home: Icons.home,
  TransportDirection.roundTrip: Icons.sync,
};

const mobilityLabels = {
  Mobility.walking: 'Chodiaci',
  Mobility.wheelchair: 'Vozík',
  Mobility.lying: 'Ležiaci',
};

const mobilityIcons = {
  Mobility.walking: Icons.directions_walk,
  Mobility.wheelchair: Icons.accessible,
  Mobility.lying: Icons.airline_seat_flat,
};

const statusLabels = {
  TransportStatus.waiting: 'Čaká',
  TransportStatus.onBoard: 'Naložený',
  TransportStatus.atHospital: 'V nemocnici',
  TransportStatus.onBoardBack: 'Naložený',
  TransportStatus.unloaded: 'Vyložený',
};

const statusColors = {
  TransportStatus.waiting: Colors.amber,
  TransportStatus.onBoard: Colors.blue,
  TransportStatus.atHospital: Colors.purple,
  TransportStatus.onBoardBack: Colors.blue,
  TransportStatus.unloaded: Colors.green,
};

// poradie stavov pri prevoze do nemocnice a domov
const oneWaySteps = [
  TransportStatus.waiting,
  TransportStatus.onBoard,
  TransportStatus.unloaded,
];

// poradie stavov pri spiatočnom prevoze
const roundTripSteps = [
  TransportStatus.waiting,
  TransportStatus.onBoard,
  TransportStatus.atHospital,
  TransportStatus.onBoardBack,
  TransportStatus.unloaded,
];

// model pacienta (jeden prevoz)
class Transport {
  Transport({
    String? id,
    required this.date,
    required this.patientName,
    required this.phone,
    required this.fromAddress,
    required this.fromLatitude,
    required this.fromLongitude,
    required this.toAddress,
    required this.toLatitude,
    required this.toLongitude,
    required this.time,
    required this.direction,
    required this.mobility,
    required this.note,
    this.status = TransportStatus.waiting,
  }) : id = id ?? uuid.v4();

  final String id;
  final String date;
  final String patientName;
  final String phone;
  final String fromAddress;
  final double fromLatitude;
  final double fromLongitude;
  final String toAddress;
  final double toLatitude;
  final double toLongitude;
  final String time;
  final TransportDirection direction;
  final Mobility mobility;
  final String note;
  final TransportStatus status;

  // objekt adresy pre ďalšie použitie
  Place get fromPlace => Place(
    label: fromAddress,
    latitude: fromLatitude,
    longitude: fromLongitude,
  );

  Place get toPlace =>
      Place(label: toAddress, latitude: toLatitude, longitude: toLongitude);

  // zistí lokalitu
  Place? placeForStatus(TransportStatus newStatus) {
    if (newStatus == TransportStatus.onBoard) {
      return fromPlace;
    }
    if (newStatus == TransportStatus.atHospital ||
        newStatus == TransportStatus.onBoardBack) {
      return toPlace;
    }
    if (newStatus == TransportStatus.unloaded) {
      if (direction == TransportDirection.roundTrip) {
        return fromPlace;
      }
      return toPlace;
    }
    return null;
  }

  // stavy podľa typu prevozu
  List<TransportStatus> get steps {
    if (direction == TransportDirection.roundTrip) {
      return roundTripSteps;
    }
    return oneWaySteps;
  }

  // ďalší stav
  TransportStatus? get nextStatus {
    final index = steps.indexOf(status);

    if (index == steps.length - 1) {
      return null;
    }

    return steps[index + 1];
  }

  // prechádzajúci stav
  TransportStatus? get previousStatus {
    final index = steps.indexOf(status);

    if (index == 0) {
      return null;
    }

    return steps[index - 1];
  }

  // kópia pacienta so zmeneným stavom
  Transport copyWith({TransportStatus? status}) {
    return Transport(
      id: id,
      date: date,
      patientName: patientName,
      phone: phone,
      fromAddress: fromAddress,
      fromLatitude: fromLatitude,
      fromLongitude: fromLongitude,
      toAddress: toAddress,
      toLatitude: toLatitude,
      toLongitude: toLongitude,
      time: time,
      direction: direction,
      mobility: mobility,
      note: note,
      status: status ?? this.status,
    );
  }

  // riadok v databáze
  Map<String, Object> toMap() {
    return {
      'id': id,
      'date': date,
      'patientName': patientName,
      'phone': phone,
      'fromAddress': fromAddress,
      'fromLatitude': fromLatitude,
      'fromLongitude': fromLongitude,
      'toAddress': toAddress,
      'toLatitude': toLatitude,
      'toLongitude': toLongitude,
      'time': time,
      'direction': direction.name,
      'mobility': mobility.name,
      'note': note,
      'status': status.name,
    };
  }

  // riadok z databázy
  factory Transport.fromMap(Map<String, Object?> map) {
    return Transport(
      id: map['id'] as String,
      date: map['date'] as String,
      patientName: map['patientName'] as String,
      phone: map['phone'] as String,
      fromAddress: map['fromAddress'] as String,
      fromLatitude: (map['fromLatitude'] as num).toDouble(),
      fromLongitude: (map['fromLongitude'] as num).toDouble(),
      toAddress: map['toAddress'] as String,
      toLatitude: (map['toLatitude'] as num).toDouble(),
      toLongitude: (map['toLongitude'] as num).toDouble(),
      time: map['time'] as String,
      direction: TransportDirection.values.byName(map['direction'] as String),
      mobility: Mobility.values.byName(map['mobility'] as String),
      note: map['note'] as String,
      status: TransportStatus.values.byName(map['status'] as String),
    );
  }
}
