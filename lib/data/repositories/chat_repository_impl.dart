import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/supabase_datasource.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._supabaseDatasource);

  final SupabaseDatasource _supabaseDatasource;

  @override
  Stream<List<ChatMessage>> watchMessages(String tripId) {
    return _supabaseDatasource.streamChatMessages(tripId);
  }

  @override
  Future<ChatMessage> sendMessage(ChatMessage message) {
    return _supabaseDatasource.insertChatMessage(
      ChatMessageModel.fromEntity(message),
    );
  }
}
