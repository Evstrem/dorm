import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/presentation/viewmodel/applications_view_model.dart';
import 'edit_application_page.dart';

class ApplicationsManagementPage extends StatefulWidget {
  const ApplicationsManagementPage({super.key});

  @override
  State<ApplicationsManagementPage> createState() =>
      _ApplicationsManagementPageState();
}

class _ApplicationsManagementPageState
    extends State<ApplicationsManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isInitialLoadDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialLoadDone) {
      _isInitialLoadDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ApplicationsViewModel>().fetchApplications();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditPage(BuildContext context, dynamic app) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditApplicationPage(application: app),
      ),
    );

    if (result == true && mounted) {
      await context.read<ApplicationsViewModel>().fetchApplications();
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day.$month.$year';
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

  Widget _buildSearchField(ApplicationsViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextField(
        controller: _searchController,
        onChanged: viewModel.searchApplications,
        decoration: InputDecoration(
          labelText: 'Поиск по ФИО',
          hintText: 'Введите ФИО проживающего',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    viewModel.searchApplications('');
                    setState(() {});
                  },
                  icon: const Icon(Icons.clear),
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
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

  Widget _buildApplicationCard(BuildContext context, dynamic app) {
    final hasComment = (app.statusComment ?? '').toString().trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    app.applicationType,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusChip(app.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'ФИО: ${app.residentFullName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text('Дата: ${_formatDate(app.applicationDate)}'),
            const SizedBox(height: 6),
            Text('Детали: ${app.details}'),
            if (hasComment) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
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
                      'Комментарий к доработке:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(app.statusComment.toString()),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _openEditPage(context, app),
                icon: const Icon(Icons.edit),
                label: const Text('Редактировать'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ApplicationsViewModel>();

    final filteredNotAccepted = viewModel.filteredApplications
        .where((app) => app.status != 'Принято')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление заявлениями'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSearchField(viewModel),
          Expanded(
            child: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredNotAccepted.isEmpty
                    ? RefreshIndicator(
                        onRefresh: viewModel.fetchApplications,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 180),
                            Center(
                              child: Text(
                                'Нет заявлений для отображения',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: viewModel.fetchApplications,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: filteredNotAccepted.length,
                          itemBuilder: (context, index) {
                            final app = filteredNotAccepted[index];
                            return _buildApplicationCard(context, app);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}