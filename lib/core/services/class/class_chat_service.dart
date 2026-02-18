import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/class_chat_model.dart';

class ClassChatService {
  final CollectionReference _chatCollection =
      FirebaseFirestore.instance.collection('class_chats');

  // Send message
  Future<void> sendMessage(ClassChatModel message) async {
    try {
      await _chatCollection.add(message.toJson());
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get messages by class
  Stream<List<ClassChatModel>> getClassMessages(String classId) {
    return _chatCollection
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) {
      final messages = snapshot.docs
          .map((doc) => ClassChatModel.fromJson(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Sort by sentAt ascending (oldest first)
      messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
      return messages;
    });
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _chatCollection.doc(messageId).delete();
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  // Mark message as read
  Future<void> markAsRead(String messageId) async {
    try {
      await _chatCollection.doc(messageId).update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }
}
