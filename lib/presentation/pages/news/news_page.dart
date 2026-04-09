import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/data/models/news.dart';
import 'package:intl/intl.dart';

import '../../viewmodel/news_viewmodel.dart';
import '../../viewmodel/user_viewmodel.dart';
import 'create_news_page.dart';
import 'news_detail_page.dart';
import 'comments_screen.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserViewModel>();
      final floor = user.floor ?? 1;
      context.read<NewsViewModel>().loadNews(floor);
    });
  }

  Future<void> _reloadNews() async {
    final user = context.read<UserViewModel>();
    final floor = user.floor ?? 1;
    await context.read<NewsViewModel>().loadNews(floor);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NewsViewModel>();
    final user = context.watch<UserViewModel>();
    final canCreate = user.isAdmin || user.isFloorHead;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Новости'),
        actions: [
          if (canCreate)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateNewsPage(),
                  ),
                );
                await _reloadNews();
              },
            ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.newsList.isEmpty
              ? const Center(
                  child: Text('Пока нет новостей'),
                )
              : RefreshIndicator(
                  onRefresh: _reloadNews,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: vm.newsList.length,
                    itemBuilder: (context, index) {
                      return _NewsCard(
                        news: vm.newsList[index],
                        onRefreshNeeded: _reloadNews,
                      );
                    },
                  ),
                ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final News news;
  final Future<void> Function() onRefreshNeeded;

  static const double imageSize = 250;

  const _NewsCard({
    required this.news,
    required this.onRefreshNeeded,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.read<UserViewModel>();

    final canEdit =
        user.userId != null && (user.userId == news.authorId || user.isAdmin);

    final formattedDate =
        DateFormat('dd MMM yyyy', 'ru_RU').format(news.createdAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewsDetailPage(news: news),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      news.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateNewsPage(editing: news),
                          ),
                        );
                        await onRefreshNeeded();
                      },
                    ),
                ],
              ),
            ),

            // Автор и дата
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  FutureBuilder<String>(
                    future: user.getAuthorLabel(news.authorId),
                    builder: (context, snapshot) {
                      return Text(
                        snapshot.data ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Картинка
            if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    news.imageUrl!,
                    width: imageSize,
                    height: imageSize,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: imageSize,
                        height: imageSize,
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.broken_image,
                          size: 50,
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Текст новости
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                news.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const Divider(height: 1),

            // Кнопка комментариев
           Padding(
  padding: const EdgeInsets.symmetric(horizontal: 8),
  child: InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CommentsScreen(
            newsId: news.newsId.toString(),
            newsTitle: news.title,
            newsContent: news.content,
          ),
        ),
      );
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.comment_outlined),
          const SizedBox(width: 6),
          const Text(
            'Комментарии',
            style: TextStyle(fontSize: 14),
          ),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
    ),
  ),
),
          ],
        ),
      ),
    );
  }
}