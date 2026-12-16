import '../../domain/entities/sensor_reading.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../datasources/motion_sensor_datasource.dart';

class SensorRepositoryImpl implements SensorRepository {
  SensorRepositoryImpl(this._datasource);

  final MotionSensorDatasource _datasource;

  @override
  bool get isSimulatedMode => _datasource.isSimulatedMode;

  @override
  set isSimulatedMode(bool value) {
    _datasource.isSimulatedMode = value;
  }

  @override
  Stream<SensorReading> watchAcceleration() {
    return _datasource.watchUserAcceleration();
  }

  @override
  void emitSimulatedReading(SensorReading reading) {
    _datasource.emitSimulated(reading);
  }
}
