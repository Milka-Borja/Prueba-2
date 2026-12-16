import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/sensor_reading.dart';

/// Lee la aceleración lineal desde los sensores físicos o desde un flujo simulado.
class MotionSensorDatasource {
  MotionSensorDatasource({this.isSimulatedMode = false});

  final StreamController<SensorReading> _simulatedController =
      StreamController<SensorReading>.broadcast();

  bool isSimulatedMode;

  Stream<SensorReading> watchUserAcceleration() {
    if (isSimulatedMode) {
      return _simulatedController.stream;
    }

    return userAccelerometerEventStream().map((event) {
      final magnitude = math.sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      return SensorReading(
        value: magnitude,
        isSimulated: false,
        timestamp: event.timestamp,
      );
    });
  }

  void emitSimulated(SensorReading reading) {
    _simulatedController.add(reading);
  }

  void dispose() {
    _simulatedController.close();
  }
}
