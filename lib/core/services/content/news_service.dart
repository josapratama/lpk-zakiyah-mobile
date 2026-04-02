import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/news_model.dart';

class NewsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _newsCollection => _firestore.collection('news');
  CollectionReference get _commentsCollection =>
      _firestore.collection('comments');

  // Get all news (stream for real-time updates)
  // Pinned news appear at top, then sorted by date
  Stream<List<NewsModel>> getNewsStream() {
    return _newsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final newsList =
          snapshot.docs.map((doc) => NewsModel.fromFirestore(doc)).toList();

      // Sort: pinned first, then by date
      newsList.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });

      return newsList;
    });
  }

  // Get single news (real-time stream)
  Stream<NewsModel?> getNewsByIdStream(String newsId) {
    return _newsCollection.doc(newsId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return NewsModel.fromFirestore(doc);
    });
  }

  // Get single news (one-time)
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
    bool isPinned = false,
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
        isPinned: isPinned,
        commentCount: 0, // explicit init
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
        final newCount = (currentCount as int) > 0 ? currentCount - 1 : 0;
        transaction.update(newsDoc, {'commentCount': newCount});
      });
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }

  // Toggle pin status (admin only)
  Future<void> togglePin(String newsId) async {
    try {
      final docRef = _newsCollection.doc(newsId);
      final doc = await docRef.get();

      if (!doc.exists) throw Exception('News not found');

      final news = NewsModel.fromFirestore(doc);
      await docRef.update({'isPinned': !news.isPinned});
    } catch (e) {
      throw Exception('Failed to toggle pin: $e');
    }
  }

  // Update news (admin only)
  Future<void> updateNews({
    required String newsId,
    String? title,
    String? content,
    String? imageUrl,
    bool? isPinned,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (title != null) updates['title'] = title;
      if (content != null) updates['content'] = content;
      if (imageUrl != null) updates['imageUrl'] = imageUrl;
      if (isPinned != null) updates['isPinned'] = isPinned;

      await _newsCollection.doc(newsId).update(updates);
    } catch (e) {
      throw Exception('Failed to update news: $e');
    }
  }

  // Delete news (admin only)
  Future<void> deleteNews(String newsId) async {
    try {
      // Delete all comments for this news
      final commentsSnapshot =
          await _commentsCollection.where('newsId', isEqualTo: newsId).get();

      for (var doc in commentsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete the news
      await _newsCollection.doc(newsId).delete();
    } catch (e) {
      throw Exception('Failed to delete news: $e');
    }
  }
}
