import 'package:cloud_firestore/cloud_firestore.dart';

// week 4: one message in a hike's crew chat, the hikes/{hikeId}/messages/{messageId} document
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime? createdAt; // null for a moment while it's still sending

  // builds a message from its document
  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    return ChatMessage(
      id: id,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // true if the signed in person wrote it
  bool isMine(String? userId) => authorId == userId;
}
