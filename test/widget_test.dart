import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traslado_autos_app/core/errors/failures.dart';
import 'package:traslado_autos_app/domain/entities/braking_event.dart';
import 'package:traslado_autos_app/domain/entities/chat_message.dart';
import 'package:traslado_autos_app/domain/entities/route_eta.dart';
import 'package:traslado_autos_app/domain/entities/sensor_reading.dart';
import 'package:traslado_autos_app/domain/entities/vehicle_position.dart';
import 'package:traslado_autos_app/domain/repositories/braking_repository.dart';
import 'package:traslado_autos_app/domain/repositories/chat_repository.dart';
import 'package:traslado_autos_app/domain/repositories/routing_repository.dart';
import 'package:traslado_autos_app/domain/repositories/sensor_repository.dart';
import 'package:traslado_autos_app/domain/repositories/tracking_repository.dart';
import 'package:traslado_autos_app/domain/usecases/evaluate_braking_usecase.dart';
import 'package:traslado_autos_app/domain/usecases/get_eta_usecase.dart';
import 'package:traslado_autos_app/domain/usecases/send_chat_message_usecase.dart';
import 'package:traslado_autos_app/domain/usecases/send_position_usecase.dart';
import 'package:traslado_autos_app/presentation/controllers/driver_controller.dart';
import 'package:traslado_autos_app/presentation/controllers/supervisor_controller.dart';
import 'package:traslado_autos_app/presentation/pages/driver_page.dart';
import 'package:traslado_autos_app/presentation/pages/role_selection_page.dart';
import 'package:traslado_autos_app/presentation/pages/simulator_page.dart';
import 'package:traslado_autos_app/presentation/pages/supervisor_page.dart';

class FakeTracking implements TrackingRepository {
  final local = StreamController<VehiclePosition>.broadcast();
  final remote = StreamController<VehiclePosition>.broadcast();
  bool denyPermission = false;
  VehiclePosition nextPosition = VehiclePosition(
    vehicleId: 'vehicle',
    tripId: 'trip',
    latitude: -0.2105,
    longitude: -78.4910,
    speedKmh: 30,
    heading: 0,
    timestamp: DateTime.utc(2026, 1, 1),
  );

  @override
  Future<void> requestLocationPermission() async {
    if (denyPermission) {
      throw const LocationFailure('Permiso de ubicación denegado.');
    }
  }

  @override
  Future<VehiclePosition> getCurrentLocalPosition({
    required String vehicleId,
    required String tripId,
  }) async {
    return nextPosition;
  }

  @override
  Stream<VehiclePosition> watchLocalPosition({
    required String vehicleId,
    required String tripId,
  }) =>
      local.stream;

  @override
  Stream<VehiclePosition> watchRemotePositions(String tripId) => remote.stream;

  @override
  Future<void> sendPosition(VehiclePosition position) async {}
}

class FakeSensors implements SensorRepository {
  final readings = StreamController<SensorReading>.broadcast();

  @override
  bool isSimulatedMode = false;

  @override
  Stream<SensorReading> watchAcceleration() => readings.stream;

  @override
  void emitSimulatedReading(SensorReading reading) => readings.add(reading);
}

class FakeBraking implements BrakingRepository {
  final events = StreamController<List<BrakingEvent>>.broadcast();
  final recorded = <BrakingEvent>[];

  @override
  Future<BrakingEvent?> getLastBrakingEvent(String tripId) async {
    return recorded.isEmpty ? null : recorded.last;
  }

  @override
  Future<BrakingEvent> reportBrakingEvent(
    BrakingEvent event, {
    required String tripId,
  }) async {
    recorded.add(event);
    return event;
  }

  @override
  Stream<List<BrakingEvent>> watchBrakingEvents(String tripId) =>
      events.stream;
}

class FakeChat implements ChatRepository {
  final messages = StreamController<List<ChatMessage>>.broadcast();
  final sent = <ChatMessage>[];

  @override
  Future<ChatMessage> sendMessage(ChatMessage message) async {
    sent.add(message);
    return message;
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String tripId) => messages.stream;
}

class FakeRouting implements RoutingRepository {
  bool shouldFail = false;

  @override
  Future<RouteEta> getRouteEta({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    if (shouldFail) {
      throw const RoutingFailure('Error OSRM');
    }
    return const RouteEta(
      distanceMeters: 2500,
      durationSeconds: 300,
      polylinePoints: [],
    );
  }
}

void main() {
  late FakeTracking tracking;
  late FakeSensors sensors;
  late FakeBraking braking;
  late FakeChat chat;
  late FakeRouting routing;
  late DriverController driver;
  late SupervisorController supervisor;

  setUp(() {
    tracking = FakeTracking();
    sensors = FakeSensors();
    braking = FakeBraking();
    chat = FakeChat();
    routing = FakeRouting();
    driver = DriverController(
      vehicleId: 'vehicle',
      tripId: 'trip',
      sensorRepository: sensors,
      trackingRepository: tracking,
      chatRepository: chat,
      evaluateBrakingUseCase: EvaluateBrakingUseCase(braking, chat),
      sendPositionUseCase: SendPositionUseCase(tracking),
      sendChatMessageUseCase: SendChatMessageUseCase(chat),
    );
    supervisor = SupervisorController(
      vehicleId: 'vehicle',
      tripId: 'trip',
      destinationLat: -0.2105,
      destinationLng: -78.4910,
      trackingRepository: tracking,
      brakingRepository: braking,
      chatRepository: chat,
      getEtaUseCase: GetEtaUseCase(routing),
      sendChatMessageUseCase: SendChatMessageUseCase(chat),
    );
  });

  tearDown(() async {
    await driver.stopTracking();
    await supervisor.stopMonitoring();
    driver.dispose();
    supervisor.dispose();
    await tracking.local.close();
    await tracking.remote.close();
    await sensors.readings.close();
    await braking.events.close();
    await chat.messages.close();
  });

  testWidgets('los roles se abren y Salir cancela sus suscripciones', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => RoleSelectionPage(
            onSelectDriver: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DriverPage(controller: driver),
              ),
            ),
            onSelectSupervisor: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SupervisorPage(controller: supervisor),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Entrar como conductor'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverPage), findsOneWidget);
    expect(sensors.readings.hasListener, isTrue);

    await tester.tap(find.text('Salir').first);
    await tester.pumpAndSettle();
    expect(find.byType(RoleSelectionPage), findsOneWidget);
    expect(sensors.readings.hasListener, isFalse);

    await tester.tap(find.text('Entrar como supervisor'));
    await tester.pumpAndSettle();
    expect(find.byType(SupervisorPage), findsOneWidget);
    expect(tracking.remote.hasListener, isTrue);
    expect(braking.events.hasListener, isTrue);
    expect(chat.messages.hasListener, isTrue);

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.byType(RoleSelectionPage), findsOneWidget);
    expect(tracking.remote.hasListener, isFalse);
    expect(braking.events.hasListener, isFalse);
    expect(chat.messages.hasListener, isFalse);
  });

  testWidgets('simulador usa posición de respaldo si no hay GPS', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: DriverPage(controller: driver)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Simulador'));
    await tester.pumpAndSettle();
    expect(find.byType(SimulatorPage), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(driver.isSimulatedMode, isTrue);

    driver.simulateBraking(6.0);
    await tester.pumpAndSettle();
    expect(braking.recorded.length, 1);
    expect(braking.recorded.single.isSimulated, isTrue);
  });

  testWidgets('supervisor muestra alerta de conducción peligrosa y error ETA', (
    tester,
  ) async {
    routing.shouldFail = true;
    await tester.pumpWidget(
      MaterialApp(home: SupervisorPage(controller: supervisor)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No se pudo calcular el tiempo de llegada'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    braking.events.add([
      BrakingEvent(
        id: '2',
        vehicleId: 'vehicle',
        decelerationMs2: 6.2,
        latitude: -0.21,
        longitude: -78.49,
        severity: BrakingSeverity.moderate,
        timestamp: DateTime.now(),
        isDangerous: true,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.textContaining('Conducción peligrosa detectada'), findsOneWidget);
  });

  test('permiso denegado muestra explicación y no lanza excepción', () async {
    tracking.denyPermission = true;
    await driver.startTracking(simulatedMode: false);
    expect(driver.isTracking, isFalse);
    expect(driver.permissionDeniedMessage, isNotNull);
  });
}
