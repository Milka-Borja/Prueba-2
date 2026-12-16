import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.tripId,
    required super.senderId,
    required super.senderRole,
    required super.content,
    required super.createdAt,
  });

  factory ChatMessageModel.fromEntity(ChatMessage entity) {
    return ChatMessageModel(
      id: entity.id,
      tripId: entity.tripId,
      senderId: entity.senderId,
      senderRole: entity.senderRole,
      content: entity.content,
      createdAt: entity.createdAt,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final roleName = json['sender_role'] as String? ?? 'driver';
    final role = ChatSenderRole.values.firstWhere(
      (value) => value.name == roleName,
      orElse: () => ChatSenderRole.driver,
    );

    final rawDate = (json['created_at'] ?? json['timestamp']) as String?;
    return ChatMessageModel(
      id: json['id'].toString(),
      tripId: json['trip_id'] as String,
      senderId: json['sender_id'] as String? ?? role.name,
      senderRole: role,
      content: json['content'] as String,
      createdAt: rawDate != null ? DateTime.parse(rawDate) : DateTime.now(),
    );
  }

  /// Payload de inserción dejando que Supabase genere `id` y `created_at`.
  Map<String, dynamic> toInsertJson() {
    return {
      'trip_id': tripId,
      'sender_role': senderRole.name,
      'content': content,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_id': tripId,
      'sender_id': senderId,
      'sender_role': senderRole.name,
      'content': content,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}
