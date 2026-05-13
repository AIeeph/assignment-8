import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/support_chat_message.dart';

class SupportChatService {
  SupportChatService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<SupportChatMessage>> watchMessages() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value(const <SupportChatMessage>[]);
    }

    return _messagesFor(user.uid)
        .orderBy('sentAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(SupportChatMessage.fromFirestore).toList().reversed.toList());
  }

  Future<void> sendMessage(String text) async {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      return;
    }

    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be signed in to contact support.');
    }

    final chatRef = _chatFor(user.uid);
    final now = FieldValue.serverTimestamp();
    final senderEmail = user.email ?? 'unknown';

    await _firestore.runTransaction((transaction) async {
      transaction.set(
        chatRef,
        {
          'userId': user.uid,
          'userEmail': senderEmail,
          'lastMessage': normalized,
          'lastMessageAt': now,
          'updatedAt': now,
          'status': 'open',
        },
        SetOptions(merge: true),
      );

      transaction.set(_messagesFor(user.uid).doc(), {
        'text': normalized,
        'senderId': user.uid,
        'senderEmail': senderEmail,
        'isFromUser': true,
        'sentAt': now,
      });
    });
  }

  DocumentReference<Map<String, dynamic>> _chatFor(String userId) {
    return _firestore.collection('supportChats').doc(userId);
  }

  CollectionReference<Map<String, dynamic>> _messagesFor(String userId) {
    return _chatFor(userId).collection('messages');
  }
}
