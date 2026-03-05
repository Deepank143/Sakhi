import 'package:flutter/material.dart';
import 'community_models.dart';

/// Static demo data for community posts to use when Firestore is empty/offline
class DemoDataConstants {
  static final Map<String, List<ForumPost>> postsByTopic = {
    'pcos_warriors': [
      _createPost(
        id: 'pcos_1',
        topicId: 'pcos_warriors',
        title: 'Has anyone tried seed cycling?',
        body:
            'I heard seed cycling helps with hormonal balance. I\'ve been trying to eat pumpkin seeds in the first phase. Any success stories?',
        hoursAgo: 2,
        likes: 24,
        comments: 5,
        authorAlias: 'PeacefulPanda',
        avatarColor: Colors.teal,
      ),
      _createPost(
        id: 'pcos_2',
        topicId: 'pcos_warriors',
        title: 'Cystic acne flare up :(',
        body:
            'My skin was doing so well and now I have a huge break out on my chin. Does spearmint tea actually help?',
        hoursAgo: 5,
        likes: 15,
        comments: 12,
        authorAlias: 'SunnyFlower',
        avatarColor: Colors.orange,
      ),
      _createPost(
        id: 'pcos_3',
        topicId: 'pcos_warriors',
        title: 'Metformin side effects',
        body:
            'Just started metformin yesterday and feeling a bit nauseous. Does it get better with time?',
        hoursAgo: 12,
        likes: 32,
        comments: 28,
        authorAlias: 'CalmRiver',
        avatarColor: Colors.blue,
      ),
    ],
    'pregnancy_journey': [
      _createPost(
        id: 'preg_1',
        topicId: 'pregnancy_journey',
        title: 'Hospital bag checklist?',
        body:
            '35 weeks today! Starting to pack my hospital bag. What are your absolute must-haves that content creators often forget?',
        hoursAgo: 1,
        likes: 45,
        comments: 18,
        authorAlias: 'MamaBear',
        avatarColor: Colors.pink,
      ),
      _createPost(
        id: 'preg_2',
        topicId: 'pregnancy_journey',
        title: 'Morning sickness in 2nd trimester',
        body:
            'I thought this was supposed to end by week 14! Currently week 17 and still throwing up. Anyone else?',
        hoursAgo: 6,
        likes: 22,
        comments: 34,
        authorAlias: 'HopefulHeart',
        avatarColor: Colors.purple,
      ),
      _createPost(
        id: 'preg_3',
        topicId: 'pregnancy_journey',
        title: 'Best prenatal yoga videos?',
        body:
            'Looking for free youtube recommendations for back pain relief. My lower back is killing me!',
        hoursAgo: 18,
        likes: 56,
        comments: 9,
        authorAlias: 'YogaMom',
        avatarColor: Colors.green,
      ),
    ],
    'period_talk': [
      _createPost(
        id: 'period_1',
        topicId: 'period_talk',
        title: 'Menstrual ciup leaking',
        body:
            'I really want to switch to cups but I keep getting leaks on heavy days. Am I inserting it wrong?',
        hoursAgo: 3,
        likes: 18,
        comments: 22,
        authorAlias: 'EcoFriendly',
        avatarColor: Colors.indigo,
      ),
      _createPost(
        id: 'period_2',
        topicId: 'period_talk',
        title: 'Severe cramps day 1',
        body:
            'Heating pad is my best friend today. Does anyone take magnesium for cramps? Usage advice?',
        hoursAgo: 8,
        likes: 67,
        comments: 41,
        authorAlias: 'RedRose',
        avatarColor: Colors.red,
      ),
      _createPost(
        id: 'period_3',
        topicId: 'period_talk',
        title: 'Period sync with bestie',
        body:
            'My roommate and I synced up completely this month! The house is endless chocolates right now haha.',
        hoursAgo: 24,
        likes: 104,
        comments: 15,
        authorAlias: 'ChocoLover',
        avatarColor: Colors.brown,
      ),
    ],
    'mental_wellness': [
      _createPost(
        id: 'mental_1',
        topicId: 'mental_wellness',
        title: 'Feeling overwhelmed lately',
        body:
            'Between work and health issues, I feel like I can\'t catch a break. How do you guys de-stress quickly?',
        hoursAgo: 4,
        likes: 38,
        comments: 25,
        authorAlias: 'CloudySky',
        avatarColor: Colors.grey,
      ),
      _createPost(
        id: 'mental_2',
        topicId: 'mental_wellness',
        title: 'Meditation app recommendations',
        body:
            'Finally trying to get into a daily habit. Headspace vs Calm? Or are there better free ones?',
        hoursAgo: 10,
        likes: 29,
        comments: 16,
        authorAlias: 'ZenMaster',
        avatarColor: Colors.cyan,
      ),
      _createPost(
        id: 'mental_3',
        topicId: 'mental_wellness',
        title: 'Small win today!',
        body:
            'Managed to go for a 15 min walk even though I felt down. Proud of myself for stepping outside.',
        hoursAgo: 16,
        likes: 152,
        comments: 44,
        authorAlias: 'BrightSpark',
        avatarColor: Colors.amber,
      ),
    ],
    'general_hangout': [
      _createPost(
        id: 'gen_1',
        topicId: 'general_hangout',
        title: 'Share your current read!',
        body:
            'I need a distraction. What book are you reading right now? I love thrillers and romance.',
        hoursAgo: 2,
        likes: 42,
        comments: 56,
        authorAlias: 'BookWorm',
        avatarColor: Colors.deepPurple,
      ),
      _createPost(
        id: 'gen_2',
        topicId: 'general_hangout',
        title: 'Healthy snack ideas',
        body:
            'Trying to quit processed sugar. What are your go-to snacks that satisfy the craving?',
        hoursAgo: 7,
        likes: 33,
        comments: 21,
        authorAlias: 'HealthyBee',
        avatarColor: Colors.lime,
      ),
      _createPost(
        id: 'gen_3',
        topicId: 'general_hangout',
        title: 'Diwali shopping begins!',
        body:
            'Already started my Diwali shopping. Found beautiful diyas at Sarojini! Where do you shop for festival supplies?',
        hoursAgo: 30,
        likes: 76,
        comments: 19,
        authorAlias: 'FestiveLight',
        avatarColor: Colors.orange,
      ),
    ],
  };

  static ForumPost _createPost({
    required String id,
    required String topicId,
    required String title,
    required String body,
    required int hoursAgo,
    required int likes,
    required int comments,
    required String authorAlias,
    required Color avatarColor,
  }) {
    return ForumPost(
      id: id,
      topicId: topicId,
      authorId: 'demo_user', // Demo user ID for all demo posts
      authorAlias: authorAlias,
      authorAvatarColor: avatarColor
          .toARGB32()
          .toRadixString(16)
          .padLeft(8, '0')
          .toUpperCase(), // Store as Hex String (no 0x)
      title: title,
      body: body,
      timestamp: DateTime.now().subtract(Duration(hours: hoursAgo)),
      likes: likes,
      commentCount: comments,
    );
  }
}
