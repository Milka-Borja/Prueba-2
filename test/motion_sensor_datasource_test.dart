import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:traslado_autos_app/data/datasources/motion_sensor_datasource.dart';
import 'package:traslado_autos_app/domain/entities/sensor_reading.dart';

void main() {
  test('normaliza el ruido y conserva la magnitud real', () async {
    final events = StreamController<UserAccelerometerEvent>();
    final datasource = MotionSensorDatasource(realEvents: () => events.stream);
    final readings = <SensorReading>[];
    final subscription = datasource.watchUserAcceleration().listen(
      readings.add,
    );
    final timestamp = DateTime.now();
    events.add(UserAccelerometerEvent(0.1, 0.1, 0.1, timestamp));
    events.add(UserAccelerometerEvent(3, 4, 0, timestamp));
    await Future<void>.delayed(Duration.zero);
    expect(readings.map((reading) => reading.value), [0, 5]);
    expect(readings.every((reading) => !reading.isSimulated), isTrue);
    expect(readings.last.timestamp, timestamp);
    await subscription.cancel();
    await events.close();
    datasource.dispose();
  });

  test('el modo simulado emite lecturas simuladas', () async {
    final datasource = MotionSensorDatasource(isSimulatedMode: true);
    final reading = SensorReading(
      value: 7,
      isSimulated: true,
      timestamp: DateTime.now(),
    );
    final result = datasource.watchUserAcceleration().first;
    datasource.emitSimulated(reading);
    expect(await result, same(reading));
    datasource.dispose();
  });
}
