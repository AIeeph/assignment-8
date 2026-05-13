import 'package:cloud_firestore/cloud_firestore.dart';

class SupportChatMessage {
  const SupportChatMessage({
    required this.id,
    required this.text,
    required this.senderEmail,
    required this.senderId,
    required this.sentAt,
    required this.isFromUser,
  });

  final String id;
  final String text;
  final String senderEmail;
  final String senderId;
  final DateTime? sentAt;
  final bool isFromUser;

  factory SupportChatMessage.fromFirestore(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? <String, dynamic>{};
    final timestamp = data['sentAt'];

    return SupportChatMessage(
      id: document.id,
      text: data['text']?.toString() ?? '',
      senderEmail: data['senderEmail']?.toString() ?? '',
      senderId: data['senderId']?.toString() ?? '',
      sentAt: timestamp is Timestamp ? timestamp.toDate() : null,
      isFromUser: data['isFromUser'] == true,
    );
  }
}
