import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:traslado_autos_app/core/constants/app_constants.dart';
import 'package:traslado_autos_app/data/datasources/supabase_datasource.dart';
import 'package:traslado_autos_app/data/models/braking_event_model.dart';
import 'package:traslado_autos_app/data/models/chat_message_model.dart';
import 'package:traslado_autos_app/data/repositories/braking_repository_impl.dart';
import 'package:traslado_autos_app/domain/entities/braking_event.dart';
import 'package:traslado_autos_app/domain/entities/chat_message.dart';
import 'package:traslado_autos_app/domain/entities/sensor_reading.dart';
import 'package:traslado_autos_app/domain/repositories/chat_repository.dart';
import 'package:traslado_autos_app/domain/usecases/evaluate_braking_usecase.dart';

class FakeSupabaseDatasource extends SupabaseDatasource {
  BrakingEventModel? submitted;
  String? submittedTripId;
  BrakingEventModel? lastEvent;

  @override
  Future<BrakingEventModel?> fetchLastBrakingEvent(String tripId) async {
    return lastEvent;
  }

  @override
  Future<BrakingEventModel> insertBrakingEvent(
    BrakingEventModel event, {
    required String tripId,
  }) async {
    submitted = event;
    submittedTripId = tripId;
    lastEvent = event;
    return event;
  }
}

class FakeChatRepository implements ChatRepository {
  final List<ChatMessage> sent = [];
  final _controller = StreamController<List<ChatMessage>>.broadcast();

  @override
  Future<ChatMessage> sendMessage(ChatMessage message) async {
    sent.add(message);
    _controller.add(List.unmodifiable(sent));
    return message;
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String tripId) => _controller.stream;
}

void main() {
  test(
    'el repositorio persiste el evento de frenazo con tripId de forma tipada',
    () async {
      final datasource = FakeSupabaseDatasource();
      final repository = BrakingRepositoryImpl(datasource);
      final original = BrakingEvent(
        id: '123',
        vehicleId: 'vehicle',
        decelerationMs2: 5.2,
        latitude: -0.21,
        longitude: -78.49,
        severity: BrakingSeverity.moderate,
        timestamp: DateTime.utc(2026, 1, 1),
        isSimulated: true,
        isDangerous: true,
      );

      final result = await repository.reportBrakingEvent(
        original,
        tripId: AppConstants.tripId,
      );

      expect(datasource.submittedTripId, AppConstants.tripId);
      expect(datasource.submitted!.latitude, -0.21);
      expect(datasource.submitted!.longitude, -78.49);
      expect(datasource.submitted!.isSimulated, isTrue);
      expect(result.isDangerous, isTrue);
    },
  );

  test(
    'EvaluateBrakingUseCase marca conducción peligrosa solo si ocurre en < 60 s',
    () async {
      final datasource = FakeSupabaseDatasource();
      final brakingRepo = BrakingRepositoryImpl(datasource);
      final chatRepo = FakeChatRepository();
      final useCase = EvaluateBrakingUseCase(brakingRepo, chatRepo);

      final t0 = DateTime.utc(2026, 1, 1, 12, 0, 0);
      final first = await useCase(
        reading: SensorReading(value: 5.5, isSimulated: true, timestamp: t0),
        vehicleId: AppConstants.driverCode,
        tripId: AppConstants.tripId,
        latitude: -0.21,
        longitude: -78.49,
      );
      expect(first, isNotNull);
      expect(first!.isDangerous, isFalse);
      expect(chatRepo.sent, isEmpty);

      final t1 = t0.add(const Duration(seconds: 30));
      final second = await useCase(
        reading: SensorReading(value: 6.0, isSimulated: true, timestamp: t1),
        vehicleId: AppConstants.driverCode,
        tripId: AppConstants.tripId,
        latitude: -0.21,
        longitude: -78.49,
      );
      expect(second, isNotNull);
      expect(second!.isDangerous, isTrue);
      expect(chatRepo.sent.length, 1);
      expect(chatRepo.sent.single.senderRole, ChatSenderRole.system);

      final t2 = t1.add(const Duration(seconds: 65));
      final third = await useCase(
        reading: SensorReading(value: 5.0, isSimulated: true, timestamp: t2),
        vehicleId: AppConstants.driverCode,
        tripId: AppConstants.tripId,
        latitude: -0.21,
        longitude: -78.49,
      );
      expect(third, isNotNull);
      expect(third!.isDangerous, isFalse);
      expect(chatRepo.sent.length, 1);
    },
  );

  test('los mensajes del sistema se interpretan con su rol', () {
    final message = ChatMessageModel.fromJson({
      'id': '123',
      'trip_id': 'trip',
      'sender_id': 'system',
      'sender_role': 'system',
      'content': 'Alerta',
      'created_at': '2026-01-01T00:00:00Z',
    });
    expect(message.senderRole, ChatSenderRole.system);
    expect(message.toJson()['sender_role'], 'system');
  });
}
