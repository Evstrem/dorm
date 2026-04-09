import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FaqManagerPage extends StatefulWidget {
  const FaqManagerPage({super.key});

  @override
  State<FaqManagerPage> createState() => _FaqManagerPageState();
}

class _FaqManagerPageState extends State<FaqManagerPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> faqList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFaq();
  }

  // Загрузка списка FAQ
  Future<void> fetchFaq() async {
    setState(() => isLoading = true);
    final response = await supabase.from('faq').select().order('faq_id');
    setState(() {
      faqList = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
    }

  // Создание нового вопроса
  Future<void> addFaq(String question, String answer) async {
    await supabase.from('faq').insert({
      'question': question,
      'answer': answer,
    });
    fetchFaq();
  }

  // Обновление существующего вопроса
  Future<void> updateFaq(int faqId, String question, String answer) async {
    await supabase.from('faq').update({
      'question': question,
      'answer': answer,
    }).eq('faq_id', faqId);
    fetchFaq();
  }

  // Удаление вопроса
  Future<void> deleteFaq(int faqId) async {
    await supabase.from('faq').delete().eq('faq_id', faqId);
    fetchFaq();
  }

  // Диалог для добавления/редактирования
  void showFaqDialog({Map<String, dynamic>? faq}) {
    final questionController =
        TextEditingController(text: faq != null ? faq['question'] : '');
    final answerController =
        TextEditingController(text: faq != null ? faq['answer'] : '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(faq != null ? 'Редактировать вопрос' : 'Новый вопрос'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: questionController,
              decoration: const InputDecoration(labelText: 'Вопрос'),
            ),
            TextField(
              controller: answerController,
              decoration: const InputDecoration(labelText: 'Ответ'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final q = questionController.text.trim();
              final a = answerController.text.trim();
              if (q.isEmpty || a.isEmpty) return;

              if (faq != null) {
                updateFaq(faq['faq_id'], q, a);
              } else {
                addFaq(q, a);
              }
              Navigator.pop(context);
            },
            child: Text(faq != null ? 'Сохранить' : 'Добавить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ Менеджер'),
        actions: [
          
          Container(
            margin: const EdgeInsets.only(right: 16.0), 
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 49, 12, 213), 
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white, 
                  size: 20.0,
                ),
              ),
              onPressed: () => showFaqDialog(),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : faqList.isEmpty
              ? const Center(child: Text('Пока нет вопросов'))
              : ListView.builder(
                  itemCount: faqList.length,
                  itemBuilder: (_, index) {
                    final faq = faqList[index];
                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(faq['question']),
                        subtitle: Text(faq['answer']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => showFaqDialog(faq: faq),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteFaq(faq['faq_id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}