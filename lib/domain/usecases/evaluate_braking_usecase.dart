import '../../core/constants/app_constants.dart';
import '../entities/braking_event.dart';
import '../entities/chat_message.dart';
import '../entities/sensor_reading.dart';
import '../repositories/braking_repository.dart';
import '../repositories/chat_repository.dart';

/// Evalúa si una lectura [SensorReading] supera el umbral de frenazo brusco,
/// determina si existe conducción peligrosa (< 60 s desde el último frenazo)
/// y registra tanto el evento como la alerta de sistema en el chat.
class EvaluateBrakingUseCase {
  const EvaluateBrakingUseCase(
    this._brakingRepository,
    this._chatRepository,
  );

  final BrakingRepository _brakingRepository;
  final ChatRepository _chatRepository;

  Future<BrakingEvent?> call({
    required SensorReading reading,
    required String vehicleId,
    required String tripId,
    required double latitude,
    required double longitude,
  }) async {
    final magnitude = reading.value;
    if (magnitude < AppConstants.harshBrakingThresholdMs2) {
      return null;
    }

    final lastEvent = await _brakingRepository.getLastBrakingEvent(tripId);
    final isDangerous = lastEvent != null &&
        reading.timestamp.difference(lastEvent.timestamp).inSeconds.abs() < 60;

    final severity = magnitude >= AppConstants.harshBrakingThresholdMs2 * 1.5
        ? BrakingSeverity.severe
        : BrakingSeverity.moderate;

    final event = BrakingEvent(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      vehicleId: vehicleId,
      decelerationMs2: magnitude,
      latitude: latitude,
      longitude: longitude,
      severity: severity,
      timestamp: reading.timestamp,
      isSimulated: reading.isSimulated,
      isDangerous: isDangerous,
    );

    final savedEvent = await _brakingRepository.reportBrakingEvent(
      event,
      tripId: tripId,
    );

    if (isDangerous) {
      final systemMessage = ChatMessage(
        id: '${DateTime.now().microsecondsSinceEpoch}-sys',
        tripId: tripId,
        senderId: 'system',
        senderRole: ChatSenderRole.system,
        content: 'ALERTA: Conducción peligrosa detectada '
            '(${magnitude.toStringAsFixed(2)} m/s² en '
            '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}).',
        createdAt: reading.timestamp,
      );
      await _chatRepository.sendMessage(systemMessage);
    }

    return savedEvent;
  }
}
