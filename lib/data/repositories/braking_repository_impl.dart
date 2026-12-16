import '../../domain/entities/braking_event.dart';
import '../../domain/repositories/braking_repository.dart';
import '../datasources/supabase_datasource.dart';
import '../models/braking_event_model.dart';

class BrakingRepositoryImpl implements BrakingRepository {
  BrakingRepositoryImpl(this._supabaseDatasource);

  final SupabaseDatasource _supabaseDatasource;

  @override
  Future<BrakingEvent?> getLastBrakingEvent(String tripId) {
    return _supabaseDatasource.fetchLastBrakingEvent(tripId);
  }

  @override
  Future<BrakingEvent> reportBrakingEvent(
    BrakingEvent event, {
    required String tripId,
  }) {
    return _supabaseDatasource.insertBrakingEvent(
      BrakingEventModel.fromEntity(event),
      tripId: tripId,
    );
  }

  @override
  Stream<List<BrakingEvent>> watchBrakingEvents(String tripId) {
    return _supabaseDatasource.streamBrakingEvents(tripId);
  }
}
