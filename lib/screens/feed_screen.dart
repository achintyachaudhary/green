import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/message_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/message_card.dart';
import 'create_post_screen.dart';
import 'create_message_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int _selectedTab = 0; // 0 for posts, 1 for messages

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      final messageProvider = Provider.of<MessageProvider>(context, listen: false);
      postProvider.loadPosts();
      messageProvider.loadMessages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: TabBar(
          indicatorColor: Colors.white,
          onTap: (index) {
            setState(() {
              _selectedTab = index;
            });
          },
          tabs: const [
            Tab(icon: Icon(Icons.photo_library), text: 'Posts'),
            Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Messages'),
          ],
        ),
      ),
      body: _selectedTab == 0 ? _buildPostsTab() : _buildMessagesTab(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => _selectedTab == 0
                  ? const CreatePostScreen()
                  : const CreateMessageScreen(),
            ),
          );
        },
        backgroundColor: Colors.green,
        child: Icon(_selectedTab == 0 ? Icons.add_a_photo : Icons.edit),
      ),
    );
  }

  Widget _buildPostsTab() {
    return Consumer<PostProvider>(
      builder: (context, postProvider, child) {
        final posts = postProvider.posts;

        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.photo_library, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No posts yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap the + button to create your first post!',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await postProvider.loadPosts();
          },
          child: ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return PostCard(post: posts[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildMessagesTab() {
    return Consumer<MessageProvider>(
      builder: (context, messageProvider, child) {
        final messages = messageProvider.messages;

        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No messages yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Share your thoughts with the community!',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await messageProvider.loadMessages();
          },
          child: ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              return MessageCard(message: messages[index]);
            },
          ),
        );
      },
    );
  }
}

