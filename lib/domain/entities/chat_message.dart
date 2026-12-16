/// Rol del emisor en el chat del traslado.
enum ChatSenderRole { driver, supervisor, system }

/// Mensaje de chat intercambiado entre conductor, supervisor o sistema.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.tripId,
    required this.senderId,
    required this.senderRole,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String tripId;
  final String senderId;
  final ChatSenderRole senderRole;
  final String content;
  final DateTime createdAt;
}
