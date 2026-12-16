/// Lectura del sensor de movimiento (real o simulada).
class SensorReading {
  const SensorReading({
    required this.value,
    required this.isSimulated,
    required this.timestamp,
  });

  /// Magnitud de aceleración/desaceleración en m/s^2.
  final double value;
  final bool isSimulated;
  final DateTime timestamp;
}
