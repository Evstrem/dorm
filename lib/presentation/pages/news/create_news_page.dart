import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dorm/data/models/news.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/news_viewmodel.dart';
import '../../viewmodel/user_viewmodel.dart';

class CreateNewsPage extends StatefulWidget {
  final News? editing;

  const CreateNewsPage({super.key, this.editing});

  @override
  State<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends State<CreateNewsPage> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  File? _image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      _titleCtrl.text = widget.editing!.title;
      _contentCtrl.text = widget.editing!.content;
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() => _image = File(file.path));
    }
  }

  Future<void> save() async {
    final user = context.read<UserViewModel>();
    final vm = context.read<NewsViewModel>();

    if (_titleCtrl.text.trim().isEmpty ||
        _contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Заполните заголовок и текст")));
      return;
    }

    setState(() => _saving = true);

    String? imageUrl = widget.editing?.imageUrl;

    if (_image != null) {
      imageUrl = await vm.uploadImage(_image!);
    }

if (widget.editing == null) {
  await vm.createNews(
    authorId: user.userId!, 
    targetFloor: user.isAdmin ? 0 : (user.floor ?? 1),
    title: _titleCtrl.text.trim(),
    content: _contentCtrl.text.trim(),
    imageUrl: imageUrl,
  );
} else {
  await vm.updateNews(
    newsId: widget.editing!.newsId, 
    title: _titleCtrl.text.trim(),
    content: _contentCtrl.text.trim(),
    imageUrl: imageUrl,
  );
}


    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? "Создать новость" : "Редактировать"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: "Заголовок",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _contentCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Текст",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            if (_image != null)
              Image.file(_image!, height: 220, fit: BoxFit.cover)
            else if (editing?.imageUrl != null)
              Image.network(editing!.imageUrl!, height: 220, fit: BoxFit.cover),

            TextButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Добавить изображение"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saving ? null : save,
              child: _saving
                  ? const CircularProgressIndicator()
                  : Text(editing == null ? "Опубликовать" : "Сохранить"),
            ),
          ],
        ),
      ),
    );
  }
}
