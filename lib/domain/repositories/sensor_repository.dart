import '../entities/sensor_reading.dart';

/// Contract for accessing motion sensor readings (real or simulated).
abstract class SensorRepository {
  Stream<SensorReading> watchAcceleration();

  /// Emits a simulated reading when running in simulator mode.
  void emitSimulatedReading(SensorReading reading);

  bool get isSimulatedMode;
  set isSimulatedMode(bool value);
}
