import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import '../data/community_models.dart';
import '../data/demo_data_constants.dart';

class CommunityRepository {
  final FirebaseFirestore _firestore;

  CommunityRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _postsRef => _firestore.collection('community_posts');
  CollectionReference _commentsRef(String postId) =>
      _postsRef.doc(postId).collection('comments');

  /// Get list of forum topics (currently static)
  List<ForumTopic> getTopics() {
    return ForumTopic.topics;
  }

  /// Get stream of posts for a specific topic
  /// Note: Sorting done client-side to avoid Firestore composite index requirement
  Stream<List<ForumPost>> getPostsStream(String topicId) {
    debugPrint('[CommunityRepo] Querying posts for topicId: "$topicId"');
    return _postsRef
        .where('topicId', isEqualTo: topicId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        // Fallback to demo data if Firestore is empty/offline
        return DemoDataConstants.postsByTopic[topicId] ?? [];
      }
      final posts =
          snapshot.docs.map((doc) => ForumPost.fromFirestore(doc)).toList();
      // Sort by timestamp descending (newest first) - client-side
      posts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return posts;
    });
  }

  /// Create a new post
  Future<void> createPost(ForumPost post) async {
    await _postsRef.add(post.toMap());
  }

  /// Add a comment to a post
  Future<void> addComment(ForumComment comment) async {
    // 1. Add comment to subcollection
    await _commentsRef(comment.postId).add(comment.toMap());

    // 2. Increment comment count on the post
    await _postsRef.doc(comment.postId).update({
      'commentCount': FieldValue.increment(1),
    });
  }

  /// Get stream of comments for a post
  Stream<List<ForumComment>> getCommentsStream(String postId) {
    return _commentsRef(postId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ForumComment.fromFirestore(doc))
            .toList());
  }

  /// Like a post (Basic implementation, doesn't track *who* liked it for MVP)
  Future<void> likePost(String postId) async {
    await _postsRef.doc(postId).update({
      'likes': FieldValue.increment(1),
    });
  }
}
