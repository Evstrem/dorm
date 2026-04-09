import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dorm/presentation/viewmodel/services_viewmodel.dart';
import 'package:dorm/data/models/service.dart';

class ServicesManagementPage extends StatefulWidget {
  const ServicesManagementPage({super.key});

  @override
  State<ServicesManagementPage> createState() => _ServicesManagementPageState();
}

class _ServicesManagementPageState extends State<ServicesManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ServicesViewModel>(context, listen: false).fetchServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ServicesViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление услугами'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Добавить услугу',
            onPressed: () => _showAddServiceDialog(context),
          ),
        ],
      ),
      body: _buildBody(viewModel),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddServiceDialog(context),
        tooltip: 'Добавить услугу',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(ServicesViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Нет доступных услуг'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _showAddServiceDialog(context),
              child: const Text('Добавить первую услугу'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: viewModel.services.length,
      itemBuilder: (context, index) {
        final service = viewModel.services[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            title: Text(
              service.serviceName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Часы работы: ${service.workingHours}'),
                Text('Длительность брони: ${service.bookingDuration} мин'),
                Text('Вместимость: ${service.capacity} чел'),
                Text('Локация: ${service.location}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditServiceDialog(context, service),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDeleteService(context, service.serviceName),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddServiceDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final hoursController = TextEditingController(text: '8');
    final durationController = TextEditingController(text: '1');
    final capacityController = TextEditingController(text: '1');
    final locationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить новую услугу'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Название услуги*',
                    hintText: 'Например: Прачечная'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: hoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Часы работы*',
                    hintText: 'Например: 8 для 8:00-20:00'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Обязательное поле';
                    final hours = int.tryParse(value!);
                    if (hours == null || hours < 1 || hours > 24) {
                      return 'Введите число от 1 до 24';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Длительность (мин)*',
                    hintText: 'Например: 1'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Обязательное поле';
                    final duration = int.tryParse(value!);
                    if (duration == null || duration < 1) {
                      return 'Введите положительное число';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: capacityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Вместимость (чел)*',
                    hintText: 'Например: 5'),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Обязательное поле';
                    final capacity = int.tryParse(value!);
                    if (capacity == null || capacity < 1) {
                      return 'Введите положительное число';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Локация*',
                    hintText: 'Например: Корпус А, 1 этаж'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final newService = Service(
                  serviceName: nameController.text.trim(),
                  workingHours: int.parse(hoursController.text),
                  bookingDuration: int.parse(durationController.text),
                  capacity: int.parse(capacityController.text),
                  location: locationController.text.trim(),
                );

                try {
               
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );

                  await Provider.of<ServicesViewModel>(context, listen: false)
                      .addService(newService);

                  if (mounted) {
                    Navigator.pop(context); 
                    Navigator.pop(context); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Услуга успешно добавлена!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.pop(context); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Ошибка: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showEditServiceDialog(BuildContext context, Service service) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: service.serviceName);
    final hoursController = TextEditingController(text: service.workingHours.toString());
    final durationController = TextEditingController(text: service.bookingDuration.toString());
    final capacityController = TextEditingController(text: service.capacity.toString());
    final locationController = TextEditingController(text: service.location);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать услугу'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Название услуги*'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
                TextFormField(
                  controller: hoursController,
                  decoration: const InputDecoration(labelText: 'Часы работы*'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
                TextFormField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Длительность (мин)*'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
                TextFormField(
                  controller: capacityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Вместимость (чел)*'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
                TextFormField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Локация*'),
                  validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final updatedService = Service(
                  serviceName: nameController.text,
                  workingHours: int.parse( hoursController.text),
                  bookingDuration: int.parse(durationController.text),
                  capacity: int.parse(capacityController.text),
                  location: locationController.text,
                );

                try {
                  await Provider.of<ServicesViewModel>(context, listen: false)
                      .updateService(updatedService);
                  if (mounted) Navigator.pop(context);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteService(BuildContext context, String serviceName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтвердите удаление'),
        content: Text('Удалить услугу "$serviceName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await Provider.of<ServicesViewModel>(context, listen: false)
            .deleteService(serviceName);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ошибка удаления: $e')),
          );
        }
      }
    }
  }
}