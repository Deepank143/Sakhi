import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:math';

enum ForumCategory {
  pcos,
  pregnancy,
  periods,
  mentalHealth,
  general,
}

/// Represents a topic channel in the community
class ForumTopic {
  final String id;
  final String title;
  final String description;
  final ForumCategory category;
  final IconData icon;
  final Color color;

  const ForumTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
  });

  static List<ForumTopic> get topics => [
        const ForumTopic(
          id: 'pcos_warriors',
          title: 'PCOS Warriors',
          description: 'Support & tips for managing PCOS symptoms',
          category: ForumCategory.pcos,
          icon: Icons.monitor_heart,
          color: Colors.teal,
        ),
        const ForumTopic(
          id: 'pregnancy_journey',
          title: 'Pregnancy Journey',
          description: 'Sharing the beautiful journey of motherhood',
          category: ForumCategory.pregnancy,
          icon: Icons.child_care,
          color: Colors.pink,
        ),
        const ForumTopic(
          id: 'period_talk',
          title: 'Period Talk',
          description: 'Open discussions about menstrual health',
          category: ForumCategory.periods,
          icon: Icons.water_drop,
          color: Colors.redAccent,
        ),
        const ForumTopic(
          id: 'mental_wellness',
          title: 'Mental Wellness',
          description: 'A safe space for your thoughts and feelings',
          category: ForumCategory.mentalHealth,
          icon: Icons.psychology,
          color: Colors.purple,
        ),
        const ForumTopic(
          id: 'general_hangout',
          title: 'General Hangout',
          description: 'Connect with other women on any topic',
          category: ForumCategory.general,
          icon: Icons.forum,
          color: Colors.orange,
        ),
      ];
}

/// Represents a post in a topic
class ForumPost {
  final String id;
  final String topicId;
  final String authorId; // Firebase Auth UID
  final String authorAlias;
  final String authorAvatarColor; // Hex string
  final String title;
  final String body;
  final DateTime timestamp;
  final int likes;
  final int commentCount;
  final bool isLikedByMe;

  ForumPost({
    required this.id,
    required this.topicId,
    required this.authorId,
    required this.authorAlias,
    required this.authorAvatarColor,
    required this.title,
    required this.body,
    required this.timestamp,
    this.likes = 0,
    this.commentCount = 0,
    this.isLikedByMe = false,
  });

  // Factory for Firestore
  factory ForumPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ForumPost(
      id: doc.id,
      topicId: data['topicId'] as String? ?? '',
      authorId: data['authorId'] as String? ?? '',
      authorAlias: data['authorAlias'] as String? ?? 'Anonymous',
      authorAvatarColor: data['authorAvatarColor']?.toString() ?? '0xFFE91E63',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      timestamp: _parseTimestamp(data['timestamp']),
      likes: (data['likes'] as num?)?.toInt() ?? 0,
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'topicId': topicId,
      'authorId': authorId,
      'authorAlias': authorAlias,
      'authorAvatarColor': authorAvatarColor,
      'title': title,
      'body': body,
      'timestamp':
          timestamp.toIso8601String(), // Use String to avoid object type issues
      'likes': likes,
      'commentCount': commentCount,
    };
  }

  // Helper to parse dynamic timestamp (String or Timestamp)
  static DateTime _parseTimestamp(dynamic val) {
    if (val is Timestamp) return val.toDate();
    if (val is String) return DateTime.parse(val);
    return DateTime.now();
  }
}

/// Represents a comment on a post
class ForumComment {
  final String id;
  final String postId;
  final String authorId; // Firebase Auth UID
  final String authorAlias;
  final String authorAvatarColor;
  final String body;
  final DateTime timestamp;

  ForumComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorAlias,
    required this.authorAvatarColor,
    required this.body,
    required this.timestamp,
  });

  factory ForumComment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ForumComment(
      id: doc.id,
      postId: data['postId'] as String? ?? '',
      authorId: data['authorId'] as String? ?? '',
      authorAlias: data['authorAlias'] as String? ?? 'Anonymous',
      authorAvatarColor: data['authorAvatarColor']?.toString() ?? '0xFFE91E63',
      body: data['body'] as String? ?? '',
      timestamp: ForumPost._parseTimestamp(data['timestamp']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorAlias': authorAlias,
      'authorAvatarColor': authorAvatarColor,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

/// Helper to generate random anonymous identities
class VirtualIdentity {
  static const List<String> adjectives = [
    'Brave',
    'Calm',
    'Kind',
    'Wise',
    'Happy',
    'Gentle',
    'Bright',
    'Strong',
    'Teal',
    'Pink',
    'Golden',
    'Silver',
    'Mystic',
    'Cosmic'
  ];

  static const List<String> nouns = [
    'Lotus',
    'Mango',
    'Peacock',
    'River',
    'Star',
    'Moon',
    'Sun',
    'Jasmine',
    'Rose',
    'Tiger',
    'Lion',
    'Eagle',
    'Dolphin',
    'Tulip'
  ];

  static String generateAlias() {
    final random = Random();
    final adj = adjectives[random.nextInt(adjectives.length)];
    final noun = nouns[random.nextInt(nouns.length)];
    return '$adj $noun ${random.nextInt(99)}'; // e.g. "Brave Lotus 42"
  }

  static String generateAvatarColor() {
    final random = Random();
    // Generate a nice pastel/vibrant color
    final color = Color.fromRGBO(
      random.nextInt(200) + 55, // 55-255 (avoid too dark)
      random.nextInt(200) + 55,
      random.nextInt(200) + 55,
      1.0,
    );
    return color.toARGB32().toRadixString(16);
  }
}
