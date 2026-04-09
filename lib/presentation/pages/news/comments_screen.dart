import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/presentation/viewmodel/comments_view_model.dart';
import 'package:dorm/presentation/viewmodel/user_viewmodel.dart';
import './comment_item.dart';

class CommentsScreen extends StatefulWidget {
  final String newsId;
  final String newsTitle;
  final String newsContent;

  const CommentsScreen({
    super.key,
    required this.newsId,
    required this.newsTitle,
    required this.newsContent,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _sending = false;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;
      await Provider.of<CommentsViewModel>(context, listen: false)
          .loadComments(widget.newsId);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final commentsVM = Provider.of<CommentsViewModel>(context, listen: false);
    final userVM = Provider.of<UserViewModel>(context, listen: false);

    final int? residentId = userVM.residentId;
    final String text = controller.text.trim();

    if (text.isEmpty) return;

    if (residentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось определить пользователя'),
        ),
      );
      return;
    }

    setState(() {
      _sending = true;
    });

    final bool success = await commentsVM.addComment(
      widget.newsId,
      residentId,
      text,
    );

    if (!mounted) return;

    setState(() {
      _sending = false;
    });

    if (success) {
      controller.clear();
      _focusNode.unfocus();
      setState(() {});
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Комментарий успешно добавлен'
              : 'Не удалось добавить комментарий',
        ),
      ),
    );
  }

  Future<void> _deleteComment(String commentId) async {
    final commentsVM = Provider.of<CommentsViewModel>(context, listen: false);

    final bool success =
        await commentsVM.deleteComment(commentId, widget.newsId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Комментарий удалён' : 'Не удалось удалить комментарий',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final commentsVM = Provider.of<CommentsViewModel>(context);
    final userVM = Provider.of<UserViewModel>(context, listen: false);

    final int? currentResidentId = userVM.residentId;
    final String? currentPermissions = userVM.permissions;

    final bool isCommandant = currentPermissions == 'commandant';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Комментарии'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.newsTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.newsContent,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            Expanded(
              child: commentsVM.loading
                  ? const Center(child: CircularProgressIndicator())
                  : commentsVM.comments.isEmpty
                      ? const Center(
                          child: Text(
                            'Комментариев пока нет',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          itemCount: commentsVM.comments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final comment = commentsVM.comments[index];

                            final bool isMyComment =
                                comment.residentId == currentResidentId;

                            final bool canDelete =
                                isMyComment || isCommandant;

                            return CommentItem(
                              comment: comment,
                              onDelete: canDelete
                                  ? () async {
                                      await _deleteComment(comment.commentId);
                                    }
                                  : null,
                            );
                          },
                        ),
            ),

            const Divider(height: 1),

            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFE0E0E0),
                    child: Icon(
                      Icons.person,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F4),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: controller,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onChanged: (_) {
                          setState(() {});
                        },
                        onSubmitted: (_) {
                          if (!_sending && controller.text.trim().isNotEmpty) {
                            _sendComment();
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: 'Добавьте комментарий...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _sending
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : GestureDetector(
                            onTap: controller.text.trim().isEmpty
                                ? null
                                : _sendComment,
                            child: Text(
                              'Опубликовать',
                              style: TextStyle(
                                color: controller.text.trim().isEmpty
                                    ? Colors.blueGrey
                                    : Colors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}