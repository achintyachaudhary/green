import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';
import '../providers/message_provider.dart';

class MessageCard extends StatelessWidget {
  final Message message;

  const MessageCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    message.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: message.isLiked ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    messageProvider.toggleLike(message);
                  },
                ),
                Text('${message.likesCount}'),
                const SizedBox(width: 16),
                const Icon(Icons.comment_outlined, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${message.commentsCount}'),
                const Spacer(),
                Text(
                  DateFormat('MMM d, y • h:mm a').format(message.createdAt),
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

