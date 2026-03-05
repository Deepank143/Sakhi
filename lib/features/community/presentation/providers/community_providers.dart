import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/community_models.dart';
import '../../data/community_repository.dart';

/// Provider for the CommunityRepository
final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository();
});

/// Provider for the Virtual Identity (Anonymous Alias)
/// Generates a new identity per session for true anonymity.
final identityProvider = Provider<VirtualIdentityData>((ref) {
  return VirtualIdentityData(
    alias: VirtualIdentity.generateAlias(),
    avatarColor: VirtualIdentity.generateAvatarColor(),
  );
});

class VirtualIdentityData {
  final String alias;
  final String avatarColor;
  VirtualIdentityData({required this.alias, required this.avatarColor});
}

/// Provider for the currently selected topic category
final selectedTopicProvider = StateProvider<ForumTopic?>((ref) {
  return null; // Null means showing the list of topics
});

/// Stream provider for posts in a specific topic
final postsStreamProvider =
    StreamProvider.family<List<ForumPost>, String>((ref, topicId) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getPostsStream(topicId);
});

/// Stream provider for comments on a specific post
final commentsStreamProvider =
    StreamProvider.family<List<ForumComment>, String>((ref, postId) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getCommentsStream(postId);
});
