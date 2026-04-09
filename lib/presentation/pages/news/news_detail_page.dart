import 'package:flutter/material.dart';
import 'package:dorm/data/models/news.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/user_viewmodel.dart';

class NewsDetailPage extends StatelessWidget {
  final News news;
  const NewsDetailPage({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    final user = context.read<UserViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(news.title)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(news.imageUrl!, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          Text(news.title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: user.getAuthorLabel(news.authorId),
            builder: (context, snap) {
              return Text(
                snap.data ?? "",
                style: const TextStyle(color: Colors.grey),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(news.content, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
