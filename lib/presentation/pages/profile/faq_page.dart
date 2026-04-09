import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> faqList = [];
  bool isLoading = true;
  List<bool> expandedList = [];

  @override
  void initState() {
    super.initState();
    fetchFaq();
  }

  Future<void> fetchFaq() async {
    setState(() => isLoading = true);
    final response = await supabase.from('faq').select().order('faq_id');
    setState(() {
      faqList = List<Map<String, dynamic>>.from(response);
      expandedList = List.generate(faqList.length, (_) => false);
      isLoading = false;
    });
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : faqList.isEmpty
              ? const Center(child: Text('Пока нет вопросов'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: faqList.length,
                  itemBuilder: (_, index) {
                    final faq = faqList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      child: ExpansionTile(
                        key: Key(faq['faq_id'].toString()),
                        title: Text(
                          faq['question'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        initiallyExpanded: expandedList[index],
                        onExpansionChanged: (expanded) {
                          setState(() {
                            expandedList[index] = expanded;
                          });
                        },
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Text(
                              faq['answer'],
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
