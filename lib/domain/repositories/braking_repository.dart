import '../entities/braking_event.dart';

/// Contrato para consultar, reportar y escuchar eventos de frenado brusco.
abstract class BrakingRepository {
  Future<BrakingEvent?> getLastBrakingEvent(String tripId);

  Future<BrakingEvent> reportBrakingEvent(
    BrakingEvent event, {
    required String tripId,
  });

  Stream<List<BrakingEvent>> watchBrakingEvents(String tripId);
}
