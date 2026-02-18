import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/news_model.dart';

class NewsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _newsCollection => _firestore.collection('news');
  CollectionReference get _commentsCollection =>
      _firestore.collection('comments');

  // Get all news (stream for real-time updates)
  Stream<List<NewsModel>> getNewsStream() {
    return _newsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => NewsModel.fromFirestore(doc)).toList());
  }

  // Get single news
  Future<NewsModel?> getNewsById(String newsId) async {
    try {
      final doc = await _newsCollection.doc(newsId).get();
      if (doc.exists) {
        return NewsModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get news: $e');
    }
  }

  // Create news (admin only)
  Future<String> createNews({
    required String title,
    required String content,
    String? imageUrl,
    required String authorId,
    required String authorName,
  }) async {
    try {
      final news = NewsModel(
        id: '',
        title: title,
        content: content,
        imageUrl: imageUrl,
        authorId: authorId,
        authorName: authorName,
        createdAt: DateTime.now(),
      );

      final docRef = await _newsCollection.add(news.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create news: $e');
    }
  }

  // Toggle like
  Future<void> toggleLike(String newsId, String userId) async {
    try {
      final docRef = _newsCollection.doc(newsId);
      final doc = await docRef.get();

      if (!doc.exists) throw Exception('News not found');

      final news = NewsModel.fromFirestore(doc);
      List<String> likes = List.from(news.likes);

      if (likes.contains(userId)) {
        // Unlike
        likes.remove(userId);
      } else {
        // Like
        likes.add(userId);
      }

      await docRef.update({'likes': likes});
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }

  // Get comments for a news
  Stream<List<CommentModel>> getCommentsStream(String newsId) {
    return _commentsCollection
        .where('newsId', isEqualTo: newsId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommentModel.fromFirestore(doc))
            .toList());
  }

  // Add comment
  Future<void> addComment({
    required String newsId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String comment,
  }) async {
    try {
      final commentModel = CommentModel(
        id: '',
        newsId: newsId,
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        comment: comment,
        createdAt: DateTime.now(),
      );

      // Add comment
      await _commentsCollection.add(commentModel.toFirestore());

      // Update comment count
      final newsDoc = _newsCollection.doc(newsId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(newsDoc);
        if (!snapshot.exists) throw Exception('News not found');

        final data = snapshot.data() as Map<String, dynamic>?;
        final currentCount = data?['commentCount'] ?? 0;
        transaction.update(newsDoc, {'commentCount': currentCount + 1});
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  // Delete comment
  Future<void> deleteComment(String commentId, String newsId) async {
    try {
      // Delete comment
      await _commentsCollection.doc(commentId).delete();

      // Update comment count
      final newsDoc = _newsCollection.doc(newsId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(newsDoc);
        if (!snapshot.exists) throw Exception('News not found');

        final data = snapshot.data() as Map<String, dynamic>?;
        final currentCount = data?['commentCount'] ?? 0;
        transaction.update(newsDoc, {'commentCount': currentCount - 1});
      });
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }
}
