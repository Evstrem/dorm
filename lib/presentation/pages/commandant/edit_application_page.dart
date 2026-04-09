import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/data/models/application.dart';
import 'package:dorm/presentation/viewmodel/applications_view_model.dart';

class EditApplicationPage extends StatefulWidget {
  final Application application;

  const EditApplicationPage({
    super.key,
    required this.application,
  });

  @override
  State<EditApplicationPage> createState() => _EditApplicationPageState();
}

class _EditApplicationPageState extends State<EditApplicationPage> {
  String? _selectedStatus;
  late TextEditingController _commentController;
  bool _isSaving = false;

  final List<String> _statuses = const [
    'На рассмотрении',
    'Проверяется',
    'Принято',
    'Требует доработки',
  ];

  bool get _needsRevision => _selectedStatus == 'Требует доработки';

  @override
  void initState() {
    super.initState();
    _selectedStatus = _statuses.contains(widget.application.status)
        ? widget.application.status
        : 'На рассмотрении';

    _commentController = TextEditingController(
      text: widget.application.statusComment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
    );
  }

  Future<void> _save() async {
    if (_selectedStatus == null || _isSaving) return;

    if (_needsRevision && _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Укажите, что именно нужно доработать'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final viewModel = context.read<ApplicationsViewModel>();

      await viewModel.updateStatus(
        widget.application.applicationId,
        _selectedStatus!,
        statusComment: _needsRevision ? _commentController.text.trim() : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Статус заявления обновлён')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при сохранении: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style.copyWith(fontSize: 16),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentStatus = _statuses.contains(_selectedStatus)
        ? _selectedStatus
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактирование заявления'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Информация о заявлении',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),

                _buildInfoRow('Тип', widget.application.applicationType),
                _buildInfoRow('Детали', widget.application.details),
                _buildInfoRow('Текущий статус', widget.application.status),

                if ((widget.application.statusComment ?? '').trim().isNotEmpty)
                  _buildInfoRow(
                    'Текущий комментарий',
                    widget.application.statusComment!.trim(),
                  ),

                const SizedBox(height: 18),

                DropdownButtonFormField<String>(
                  value: currentStatus,
                  decoration: _inputDecoration(label: 'Новый статус'),
                  items: _statuses.map((status) {
                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          setState(() {
                            _selectedStatus = value;
                            if (_selectedStatus != 'Требует доработки') {
                              _commentController.clear();
                            }
                          });
                        },
                ),

                if (_needsRevision) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _commentController,
                    maxLines: 4,
                    enabled: !_isSaving,
                    decoration: _inputDecoration(
                      label: 'Комментарий к доработке',
                      hint:
                          'Например: неактуальные данные, ошибка в номере комнаты, отсутствуют документы',
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Сохранить'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}