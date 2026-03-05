import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/community_models.dart';
import '../providers/community_providers.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  final ForumTopic topic;

  const CreatePostScreen({super.key, required this.topic});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final identity = ref.read(identityProvider);
      final repository = ref.read(communityRepositoryProvider);
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final newPost = ForumPost(
        id: '', // Firestore will generate an ID
        topicId: widget.topic.id,
        authorId: currentUser.uid,
        authorAlias: identity.alias,
        authorAvatarColor: identity.avatarColor,
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        timestamp: DateTime.now(),
      );

      await repository.createPost(newPost);

      if (mounted) {
        context.pop(); // Go back to feed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post published successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error publishing post: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(identityProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('New Post in ${widget.topic.title}'),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submitPost,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('POST',
                    style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Creating as identity card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        Color(int.parse(identity.avatarColor, radix: 16)),
                    child: Text(
                      identity.alias[0],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Posting anonymously as '),
                  Text(
                    identity.alias,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Give your post a title...',
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              maxLines: 1,
              textCapitalization: TextCapitalization.sentences,
            ),
            const Divider(),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(
                hintText: 'Share your thoughts, questions, or experiences...',
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 16),
              maxLines: null, // Grows with content
              minLines: 5,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
      ),
    );
  }
}
