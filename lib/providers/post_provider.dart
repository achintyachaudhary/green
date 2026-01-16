import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/database_service.dart';

class PostProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Post> _posts = [];

  List<Post> get posts => _posts;

  Future<void> loadPosts() async {
    try {
      _posts = await _dbService.getAllPosts();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading posts: $e');
      _posts = [];
      notifyListeners();
    }
  }

  Future<void> addPost(Post post) async {
    await _dbService.insertPost(post);
    _posts.insert(0, post);
    notifyListeners();
  }

  Future<void> toggleLike(Post post) async {
    final updatedPost = post.copyWith(
      isLiked: !post.isLiked,
      likesCount: post.isLiked ? post.likesCount - 1 : post.likesCount + 1,
    );
    await _dbService.updatePost(updatedPost);
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index != -1) {
      _posts[index] = updatedPost;
      notifyListeners();
    }
  }
}

