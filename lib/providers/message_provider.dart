import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/database_service.dart';

class MessageProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Message> _messages = [];

  List<Message> get messages => _messages;

  Future<void> loadMessages() async {
    try {
      _messages = await _dbService.getAllMessages();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading messages: $e');
      _messages = [];
      notifyListeners();
    }
  }

  Future<void> addMessage(Message message) async {
    await _dbService.insertMessage(message);
    _messages.insert(0, message);
    notifyListeners();
  }

  Future<void> toggleLike(Message message) async {
    final updatedMessage = message.copyWith(
      isLiked: !message.isLiked,
      likesCount: message.isLiked ? message.likesCount - 1 : message.likesCount + 1,
    );
    // Update in database would go here
    final index = _messages.indexWhere((m) => m.id == message.id);
    if (index != -1) {
      _messages[index] = updatedMessage;
      notifyListeners();
    }
  }
}

