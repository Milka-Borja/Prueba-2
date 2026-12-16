import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/braking_event_model.dart';
import '../models/chat_message_model.dart';
import '../models/vehicle_position_model.dart';

/// Maneja las operaciones de base de datos y suscripciones Realtime en Supabase.
class SupabaseDatasource {
  SupabaseDatasource({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  Future<void> upsertVehiclePosition(VehiclePositionModel position) async {
    await _supabase
        .from(AppConstants.vehiclePositionsTable)
        .insert(position.toJson());
  }

  Stream<List<VehiclePositionModel>> streamVehiclePositions(String tripId) {
    return _supabase
        .from(AppConstants.vehiclePositionsTable)
        .stream(primaryKey: ['id'])
        .eq('trip_id', tripId)
        .order('recorded_at', ascending: false)
        .map((rows) => rows.map(VehiclePositionModel.fromJson).toList());
  }

  Future<BrakingEventModel?> fetchLastBrakingEvent(String tripId) async {
    final rows = await _supabase
        .from(AppConstants.brakingEventsTable)
        .select()
        .eq('trip_id', tripId)
        .order('detected_at', ascending: false)
        .limit(1);

    if (rows.isEmpty) {
      return null;
    }
    return BrakingEventModel.fromJson(rows.first);
  }

  Future<BrakingEventModel> insertBrakingEvent(
    BrakingEventModel event, {
    required String tripId,
  }) async {
    final payload = event.toJson(tripId: tripId);
    final row = await _supabase
        .from(AppConstants.brakingEventsTable)
        .insert(payload)
        .select()
        .single();
    return BrakingEventModel.fromJson(row);
  }

  Stream<List<BrakingEventModel>> streamBrakingEvents(String tripId) {
    return _supabase
        .from(AppConstants.brakingEventsTable)
        .stream(primaryKey: ['id'])
        .eq('trip_id', tripId)
        .order('detected_at', ascending: false)
        .map((rows) => rows.map(BrakingEventModel.fromJson).toList());
  }

  Future<ChatMessageModel> insertChatMessage(ChatMessageModel message) async {
    final row = await _supabase
        .from(AppConstants.chatMessagesTable)
        .insert(message.toInsertJson())
        .select()
        .single();
    return ChatMessageModel.fromJson(row);
  }

  /// Carga el historial ordenado por `created_at` ascendente y escucha
  /// nuevos `INSERT` en tiempo real mediante Supabase Realtime.
  Stream<List<ChatMessageModel>> streamChatMessages(String tripId) {
    late final StreamController<List<ChatMessageModel>> controller;
    RealtimeChannel? channel;
    final messages = <ChatMessageModel>[];

    controller = StreamController<List<ChatMessageModel>>(
      onListen: () async {
        try {
          final rows = await _supabase
              .from(AppConstants.chatMessagesTable)
              .select()
              .eq('trip_id', tripId)
              .order('created_at', ascending: true);

          messages
            ..clear()
            ..addAll(rows.map(ChatMessageModel.fromJson));
          if (!controller.isClosed) {
            controller.add(List.unmodifiable(messages));
          }
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        }

        channel = _supabase
            .channel('chat_messages_$tripId')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: AppConstants.chatMessagesTable,
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'trip_id',
                value: tripId,
              ),
              callback: (payload) {
                final newMessage = ChatMessageModel.fromJson(payload.newRecord);
                final exists = messages.any((m) => m.id == newMessage.id);
                if (!exists) {
                  messages.add(newMessage);
                  if (!controller.isClosed) {
                    controller.add(List.unmodifiable(messages));
                  }
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        if (channel != null) {
          await _supabase.removeChannel(channel!);
        }
        await controller.close();
      },
    );

    return controller.stream;
  }
}
