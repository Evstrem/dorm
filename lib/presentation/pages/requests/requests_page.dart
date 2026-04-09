import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../viewmodel/user_viewmodel.dart';

class RequestsPage extends StatefulWidget {
  final UserViewModel userData;

  const RequestsPage({
    super.key,
    required this.userData,
  });

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  final TextEditingController _detailsController = TextEditingController();

  static const List<String> _applicationTypes = [
    'Заявление на отъезд',
    'Заявление на принятие посетителя',
    'Ремонт',
    'Другое',
  ];

  String _selectedType = _applicationTypes.first;
  bool _isSubmitting = false;
  String _submitMessage = '';
  bool _isSuccess = false;

  @override
  void dispose() {
    _detailsController.dispose();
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

  void _clearForm() {
    _detailsController.clear();
    _formKey.currentState?.reset();
    _selectedType = _applicationTypes.first;
  }

  Future<void> _submitApplication() async {
    FocusScope.of(context).unfocus();

    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final residentId = widget.userData.residentId;

    if (residentId == null) {
      setState(() {
        _isSuccess = false;
        _submitMessage = 'Ошибка: не удалось определить пользователя';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitMessage = '';
      _isSuccess = false;
    });

    try {
      await _supabase.from('application').insert({
        'resident_id': residentId,
        'application_type': _selectedType,
        'details': _detailsController.text.trim(),
        'application_date': DateTime.now().toIso8601String(),
        'status': 'На рассмотрении',
        'status_comment': null,
      });

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        _isSuccess = true;
        _submitMessage = 'Заявление успешно отправлено';
        _clearForm();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        _isSuccess = false;
        _submitMessage = 'Ошибка при отправке заявления: $e';
      });
    }
  }

  Widget _buildMessageBox() {
    if (_submitMessage.isEmpty) {
      return const SizedBox.shrink();
    }

    final backgroundColor =
        _isSuccess ? Colors.green.withOpacity(0.10) : Colors.red.withOpacity(0.10);

    final borderColor =
        _isSuccess ? Colors.green.withOpacity(0.25) : Colors.red.withOpacity(0.25);

    final textColor = _isSuccess ? Colors.green[800] : Colors.red[800];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        _submitMessage,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Новое заявление',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Выберите тип заявления и подробно опишите ситуацию.',
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildTypeField() {
    return DropdownButtonFormField<String>(
      value: _selectedType,
      isExpanded: true,
      decoration: _inputDecoration(label: 'Тип заявления'),
      items: _applicationTypes.map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(
            type,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: _isSubmitting
          ? null
          : (value) {
              if (value == null) return;
              setState(() {
                _selectedType = value;
              });
            },
    );
  }

  Widget _buildDetailsField() {
    return TextFormField(
      controller: _detailsController,
      maxLines: 6,
      enabled: !_isSubmitting,
      decoration: _inputDecoration(
        label: 'Подробности',
        hint: 'Опишите заявление подробно...',
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Пожалуйста, заполните это поле';
        }
        if (value.trim().length < 5) {
          return 'Описание слишком короткое';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitApplication,
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Отправить заявление'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Подать заявление'),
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildTypeField(),
                  const SizedBox(height: 18),
                  _buildDetailsField(),
                  const SizedBox(height: 18),
                  _buildMessageBox(),
                  if (_submitMessage.isNotEmpty) const SizedBox(height: 18),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}