import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyRequestsPage extends StatefulWidget {
  final int residentId;

  const MyRequestsPage({
    super.key,
    required this.residentId,
  });

  @override
  State<MyRequestsPage> createState() => _MyRequestsPageState();
}

class _MyRequestsPageState extends State<MyRequestsPage> {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final response = await _supabase
          .from('application')
          .select(
            'application_id, application_type, application_date, details, status, status_comment',
          )
          .eq('resident_id', widget.residentId)
          .order('application_date', ascending: false);

      if (!mounted) return;

      setState(() {
        _requests = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Ошибка загрузки заявлений: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _openResubmitPage(Map<String, dynamic> request) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ResubmitRequestPage(request: request),
      ),
    );

    if (result == true && mounted) {
      await _loadRequests();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'На рассмотрении':
        return Colors.blue;
      case 'Проверяется':
        return Colors.orange;
      case 'Принято':
        return Colors.green;
      case 'Требует доработки':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(dynamic status) {
    if (status == null) return 'Не указан';
    return status.toString();
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Не указана';

    try {
      final parsed = DateTime.parse(date.toString()).toLocal();
      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year.toString();
      final hour = parsed.hour.toString().padLeft(2, '0');
      final minute = parsed.minute.toString().padLeft(2, '0');
      return '$day.$month.$year $hour:$minute';
    } catch (_) {
      return date.toString();
    }
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final status = _getStatusText(request['status']);
    final comment = (request['status_comment'] ?? '').toString().trim();
    final hasComment = comment.isNotEmpty;
    final needsRevision = status == 'Требует доработки';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request['application_type']?.toString() ?? 'Тип не указан',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 10),
            _buildStatusChip(status),
            const SizedBox(height: 12),
            Text(
              'Дата: ${_formatDate(request['application_date'])}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            const Text(
              'Детали:',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(request['details']?.toString() ?? 'Не указаны'),
            if (hasComment) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Комментарий коменданта:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(comment),
                  ],
                ),
              ),
            ],
            if (needsRevision) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openResubmitPage(request),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Подать заново'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(
            child: Text(
              'У вас пока нет заявлений',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 160),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: Text(
                _error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return RefreshIndicator(
      onRefresh: _loadRequests,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          return _buildRequestCard(_requests[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error.isNotEmpty) {
      body = _buildErrorState();
    } else if (_requests.isEmpty) {
      body = _buildEmptyState();
    } else {
      body = _buildRequestsList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заявления'),
        centerTitle: true,
      ),
      body: body,
    );
  }
}

class ResubmitRequestPage extends StatefulWidget {
  final Map<String, dynamic> request;

  const ResubmitRequestPage({
    super.key,
    required this.request,
  });

  @override
  State<ResubmitRequestPage> createState() => _ResubmitRequestPageState();
}

class _ResubmitRequestPageState extends State<ResubmitRequestPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late TextEditingController _detailsController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _detailsController = TextEditingController(
      text: widget.request['details']?.toString() ?? '',
    );
  }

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

  Future<void> _resubmit() async {
    FocusScope.of(context).unfocus();

    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await _supabase
          .from('application')
          .update({
            'details': _detailsController.text.trim(),
            'status': 'На рассмотрении',
            'status_comment': null,
          })
          .eq('application_id', widget.request['application_id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заявление повторно подано')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при повторной подаче: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildCommentBox(String comment) {
    if (comment.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Что нужно исправить:',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 6),
          Text(comment),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comment = (widget.request['status_comment'] ?? '').toString().trim();
    final applicationType =
        widget.request['application_type']?.toString() ?? 'Заявление';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Подать заново'),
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
                  Text(
                    applicationType,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCommentBox(comment),
                  if (comment.isNotEmpty) const SizedBox(height: 16),
                  TextFormField(
                    controller: _detailsController,
                    maxLines: 6,
                    enabled: !_isSaving,
                    decoration: _inputDecoration(
                      label: 'Исправленные данные',
                      hint: 'Исправьте заявление с учетом замечания',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Заполните описание';
                      }
                      if (value.trim().length < 5) {
                        return 'Описание слишком короткое';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _resubmit,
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
                          : const Text('Подать заново'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}