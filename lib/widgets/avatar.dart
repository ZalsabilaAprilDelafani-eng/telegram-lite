import 'package:flutter/material.dart';

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.radius = 24});

  final String name;
  final double radius;

  static const _warna = [
    Color(0xFF1479C2),
    Color(0xFF0F8B8D),
    Color(0xFF7B5EA7),
    Color(0xFFC2543A),
    Color(0xFF3E8E41),
    Color(0xFFB07A12),
  ];

  @override
  Widget build(BuildContext context) {
    final index = name.isEmpty
        ? 0
        : name.codeUnits.fold<int>(0, (a, b) => a + b) % _warna.length;
    final inisial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: radius,
      backgroundColor: _warna[index],
      child: Text(
        inisial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}