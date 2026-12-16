import 'package:flutter/material.dart';

class SensorModeBanner extends StatelessWidget {
  const SensorModeBanner({super.key, required this.isSimulatedMode});

  final bool isSimulatedMode;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSimulatedMode
        ? const Color(0xFFFDE68A)
        : const Color(0xFFD1FAE5);
    final textColor = isSimulatedMode
        ? const Color(0xFF181332)
        : const Color(0xFF065F46);
    final label = isSimulatedMode
        ? 'SIMULADA (sensores virtuales)'
        : 'REAL (GPS + acelerómetro)';

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Lectura actual: $label',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
