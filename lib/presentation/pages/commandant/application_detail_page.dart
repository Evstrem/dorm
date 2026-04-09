import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/presentation/viewmodel/applications_view_model.dart';
import '../../../data/models/application.dart';
import '../../../data/models/resident.dart';
import 'edit_application_page.dart';

class ApplicationDetailPage extends StatefulWidget {
  final Application application;

  const ApplicationDetailPage({
    super.key,
    required this.application,
  });

  @override
  State<ApplicationDetailPage> createState() => _ApplicationDetailPageState();
}

class _ApplicationDetailPageState extends State<ApplicationDetailPage> {
  Resident? _resident;
  bool _isLoading = false;
  bool _isUpdatingStatus = false;

  late Application _application;

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _loadResident();
  }

  Future<void> _loadResident() async {
    setState(() => _isLoading = true);

    try {
      final resident = await context
          .read<ApplicationsViewModel>()
          .getResidentById(_application.residentId);

      if (!mounted) return;

      setState(() {
        _resident = resident;
      });
    } catch (e) {
      debugPrint('Ошибка загрузки жителя: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<String?> _showRevisionCommentDialog({
    String initialText = '',
  }) async {
    final controller = TextEditingController(text: initialText);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Причина доработки'),
          content: TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Например: неактуальные данные, отсутствуют документы...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    return result;
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_isUpdatingStatus) return;

    String? comment;

    if (newStatus == 'Требует доработки') {
      comment = await _showRevisionCommentDialog(
        initialText: _application.status == 'Требует доработки'
            ? (_application.statusComment ?? '')
            : '',
      );

      if (comment == null) {
        return;
      }

      if (comment.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Укажите причину доработки')),
        );
        return;
      }
    }

    setState(() => _isUpdatingStatus = true);

    try {
      await context.read<ApplicationsViewModel>().updateStatus(
            _application.applicationId,
            newStatus,
            statusComment: newStatus == 'Требует доработки' ? comment : null,
          );

      if (!mounted) return;

      setState(() {
        _application = _application.copyWith(
          status: newStatus,
          statusComment:
              newStatus == 'Требует доработки' ? comment : null,
          clearStatusComment: newStatus != 'Требует доработки',
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Статус обновлён')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка обновления статуса: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  Future<void> _openEditPage() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditApplicationPage(application: _application),
      ),
    );

    if (updated == true && mounted) {
      await context.read<ApplicationsViewModel>().fetchApplications();

      final refreshed = context
          .read<ApplicationsViewModel>()
          .applications
          .where((app) => app.applicationId == _application.applicationId)
          .cast<Application?>()
          .firstWhere(
            (app) => app != null,
            orElse: () => null,
          );

      if (refreshed != null) {
        setState(() {
          _application = refreshed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали заявления'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Редактировать',
            onPressed: _openEditPage,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
            onPressed: _loadResident,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(),
                  const SizedBox(height: 20),
                  if (_resident != null) _buildResidentCard(),
                  const SizedBox(height: 20),
                  _buildStatusUpdateSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard() {
    final hasComment = (_application.statusComment ?? '').trim().isNotEmpty;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _application.applicationType,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Дата: ${_formatDate(_application.applicationDate)}'),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Статус: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Expanded(
                  child: Text(
                    _application.status,
                    style: TextStyle(
                      color: _getStatusColor(_application.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Детали:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(_application.details),
            if (hasComment) ...[
              const SizedBox(height: 16),
              Text(
                'Комментарий коменданта:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.25),
                  ),
                ),
                child: Text(_application.statusComment!.trim()),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResidentCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Информация о жителе',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('ФИО: ${_resident!.fullName}'),
            const SizedBox(height: 8),
            Text('Комната: ${_resident!.roomNumber}'),
            const SizedBox(height: 8),
            Text('Телефон: ${_resident!.phone}'),
            const SizedBox(height: 8),
            Text('Факультет: ${_resident!.faculty}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusUpdateSection() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Изменить статус',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (_isUpdatingStatus)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildStatusButton('На рассмотрении'),
                _buildStatusButton('Проверяется'),
                _buildStatusButton('Принято'),
                _buildStatusButton('Требует доработки'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(String status) {
    final bool isCurrent = _application.status == status;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: _getStatusColor(status),
        foregroundColor: Colors.white,
        disabledBackgroundColor: _getStatusColor(status).withOpacity(0.55),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: _isUpdatingStatus || isCurrent
          ? null
          : () => _updateStatus(status),
      child: Text(status),
    );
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
        return Theme.of(context).primaryColor;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day.$month.$year $hour:$minute';
  }
}