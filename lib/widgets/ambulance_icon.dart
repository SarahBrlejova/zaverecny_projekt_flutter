import 'package:flutter/material.dart';

class AmbulanceIcon extends StatelessWidget {
  const AmbulanceIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Icon(Icons.airport_shuttle, size: size, color: Colors.red),
        Positioned(
          left: size * 0.32,
          top: size * 0.25,
          child: Icon(Icons.add, size: size * 0.26, color: Colors.red),
        ),
      ],
    );
  }
}
