import '../entities/chat_message.dart';

/// Contrato para enviar y recibir mensajes de chat en tiempo real.
abstract class ChatRepository {
  Stream<List<ChatMessage>> watchMessages(String tripId);
  Future<ChatMessage> sendMessage(ChatMessage message);
}
