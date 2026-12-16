import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Envía un [ChatMessage] asociado a un traslado.
class SendChatMessageUseCase {
  const SendChatMessageUseCase(this._chatRepository);

  final ChatRepository _chatRepository;

  Future<ChatMessage?> call(ChatMessage message) async {
    if (message.content.trim().isEmpty) {
      return null;
    }
    return _chatRepository.sendMessage(message);
  }
}
