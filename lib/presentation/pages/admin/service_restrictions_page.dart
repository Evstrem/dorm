import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServiceRestrictionsPage extends StatefulWidget {
  const ServiceRestrictionsPage({super.key});

  @override
  State<ServiceRestrictionsPage> createState() =>
      _ServiceRestrictionsPageState();
}

class _ServiceRestrictionsPageState extends State<ServiceRestrictionsPage> {
  static const int _adminRestrictionResidentId = 6;

  final SupabaseClient _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _restrictions = [];

  String? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  int _blockedCount = 1;
  bool _isLoadingServices = true;
  bool _isCreatingRestriction = false;
  bool _isLoadingRestrictions = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadServices(),
      _loadRestrictions(),
    ]);
  }

  Future<void> _loadServices() async {
    setState(() => _isLoadingServices = true);

    try {
      final response = await _supabase
          .from('service')
          .select('service_name, capacity')
          .order('service_name');

      final services = List<Map<String, dynamic>>.from(response);

      if (!mounted) return;

      setState(() {
        _services = services;
        if (_services.isNotEmpty) {
          _selectedService ??= _services.first['service_name']?.toString();
          final maxCapacity = _getSelectedServiceCapacity();
          if (_blockedCount > maxCapacity) {
            _blockedCount = maxCapacity;
          }
        }
        _isLoadingServices = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoadingServices = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки услуг: $e')),
      );
    }
  }

  Future<void> _loadRestrictions() async {
    setState(() => _isLoadingRestrictions = true);

    try {
      final response = await _supabase
          .from('booking')
          .select('booking_id, resident_id, service_name, start_time, duration')
          .eq('resident_id', _adminRestrictionResidentId)
          .order('start_time', ascending: true);

      if (!mounted) return;

      setState(() {
        _restrictions = List<Map<String, dynamic>>.from(response);
        _isLoadingRestrictions = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoadingRestrictions = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки ограничений: $e')),
      );
    }
  }

  int _getSelectedServiceCapacity() {
    if (_selectedService == null) return 1;

    final service = _services.cast<Map<String, dynamic>?>().firstWhere(
          (item) => item?['service_name']?.toString() == _selectedService,
          orElse: () => null,
        );

    if (service == null) return 1;

    final dynamic capacityValue = service['capacity'];
    if (capacityValue is int) return capacityValue;
    return int.tryParse(capacityValue.toString()) ?? 1;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initialDate = _selectedDate ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 8, minute: 0),
    );

    if (picked == null) return;

    setState(() {
      _startTime = TimeOfDay(hour: picked.hour, minute: 0);
      if (_endTime != null) {
        final startHour = _startTime!.hour;
        final endHour = _endTime!.hour;
        if (endHour <= startHour) {
          _endTime = TimeOfDay(hour: startHour + 1, minute: 0);
        }
      }
    });
  }

  Future<void> _pickEndTime() async {
    final initialHour = _startTime != null
        ? (_startTime!.hour + 1).clamp(0, 23)
        : 9;

    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay(hour: initialHour, minute: 0),
    );

    if (picked == null) return;

    setState(() {
      _endTime = TimeOfDay(hour: picked.hour, minute: 0);
    });
  }

  DateTime? _combineDateAndTime(DateTime? date, TimeOfDay? time) {
    if (date == null || time == null) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      0,
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Не выбрано';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day.$month.$year';
  }

  String _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return 'Не выбрано';
    final hour = time.hour.toString().padLeft(2, '0');
    return '$hour:00';
  }

  String _formatDateTime(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    return '$day.$month.$year $hour:00';
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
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

  Future<bool> _hasConflictingAdminRestrictions({
    required String serviceName,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final response = await _supabase
        .from('booking')
        .select('booking_id, start_time, duration')
        .eq('resident_id', _adminRestrictionResidentId)
        .eq('service_name', serviceName)
        .gte(
          'start_time',
          DateTime(
            startTime.year,
            startTime.month,
            startTime.day,
            0,
            0,
          ).toIso8601String(),
        )
        .lt(
          'start_time',
          DateTime(
            startTime.year,
            startTime.month,
            startTime.day + 1,
            0,
            0,
          ).toIso8601String(),
        );

    final restrictions = List<Map<String, dynamic>>.from(response);

    for (final restriction in restrictions) {
      final restrictionStart =
          DateTime.parse(restriction['start_time'].toString()).toLocal();
      final dynamic durationValue = restriction['duration'];
      final int duration = durationValue is int
          ? durationValue
          : int.tryParse(durationValue.toString()) ?? 1;
      final restrictionEnd = restrictionStart.add(Duration(hours: duration));

      final intersects =
          startTime.isBefore(restrictionEnd) && endTime.isAfter(restrictionStart);

      if (intersects) {
        return true;
      }
    }

    return false;
  }

  Future<void> _createRestriction() async {
    if (_selectedService == null ||
        _selectedDate == null ||
        _startTime == null ||
        _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    final startDateTime = _combineDateAndTime(_selectedDate, _startTime);
    final endDateTime = _combineDateAndTime(_selectedDate, _endTime);

    if (startDateTime == null || endDateTime == null) return;

    if (!startDateTime.isBefore(endDateTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Время начала должно быть раньше времени окончания'),
        ),
      );
      return;
    }

    if (startDateTime.minute != 0 || endDateTime.minute != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ограничения создаются только с точностью до часа'),
        ),
      );
      return;
    }

    final maxCapacity = _getSelectedServiceCapacity();
    if (_blockedCount < 1 || _blockedCount > maxCapacity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Количество ограниченных мест должно быть от 1 до $maxCapacity',
          ),
        ),
      );
      return;
    }

    setState(() => _isCreatingRestriction = true);

    try {
      final hasConflict = await _hasConflictingAdminRestrictions(
        serviceName: _selectedService!,
        startTime: startDateTime,
        endTime: endDateTime,
      );

      if (hasConflict) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'На выбранный период уже есть ограничение. Сначала снимите старое.',
            ),
          ),
        );
        setState(() => _isCreatingRestriction = false);
        return;
      }

      final List<Map<String, dynamic>> rows = [];
      DateTime current = startDateTime;

      while (current.isBefore(endDateTime)) {
        for (int i = 0; i < _blockedCount; i++) {
          rows.add({
            'resident_id': _adminRestrictionResidentId,
            'service_name': _selectedService!,
            'start_time': current.toIso8601String(),
            'duration': 1,
          });
        }
        current = current.add(const Duration(hours: 1));
      }

      if (rows.isNotEmpty) {
        await _supabase.from('booking').insert(rows);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ограничение успешно создано')),
      );

      setState(() {
        _selectedDate = null;
        _startTime = null;
        _endTime = null;
        _blockedCount = 1;
      });

      await _loadRestrictions();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка создания ограничения: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreatingRestriction = false);
      }
    }
  }

  Future<void> _removeRestrictionGroup({
    required String serviceName,
    required DateTime startTime,
    required int blockedCount,
  }) async {
    try {
      final response = await _supabase
          .from('booking')
          .select('booking_id')
          .eq('resident_id', _adminRestrictionResidentId)
          .eq('service_name', serviceName)
          .eq('start_time', startTime.toIso8601String());

      final rows = List<Map<String, dynamic>>.from(response);

      if (rows.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ограничение уже удалено')),
        );
        await _loadRestrictions();
        return;
      }

      final ids = rows
          .map((e) => e['booking_id'])
          .where((id) => id != null)
          .toList();

      if (ids.isEmpty) return;

      final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Удалить ограничение?'),
                content: Text(
                  'Услуга: $serviceName\n'
                  'Время: ${_formatDateTime(startTime)}\n'
                  'Ограничено мест: $blockedCount',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Отмена'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Удалить'),
                  ),
                ],
              );
            },
          ) ??
          false;

      if (!confirmed) return;

      await _supabase.from('booking').delete().inFilter('booking_id', ids);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ограничение удалено')),
      );

      await _loadRestrictions();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка удаления ограничения: $e')),
      );
    }
  }

  List<_RestrictionGroup> _buildRestrictionGroups() {
    final Map<String, _RestrictionGroup> grouped = {};

    for (final item in _restrictions) {
      final serviceName = item['service_name']?.toString() ?? '';
      final startTime =
          DateTime.parse(item['start_time'].toString()).toLocal();

      final key = '${serviceName}_${startTime.toIso8601String()}';

      if (grouped.containsKey(key)) {
        grouped[key] = grouped[key]!.copyWith(
          blockedCount: grouped[key]!.blockedCount + 1,
        );
      } else {
        grouped[key] = _RestrictionGroup(
          serviceName: serviceName,
          startTime: startTime,
          blockedCount: 1,
        );
      }
    }

    final groups = grouped.values.toList()
      ..sort((a, b) {
        final serviceCompare = a.serviceName.compareTo(b.serviceName);
        if (serviceCompare != 0) return serviceCompare;
        return a.startTime.compareTo(b.startTime);
      });

    return groups;
  }

  Widget _buildFormCard() {
    final capacity = _getSelectedServiceCapacity();

    return Card(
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
              'Новое ограничение',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: _selectedService,
              isExpanded: true,
              decoration: _inputDecoration('Услуга'),
              items: _services.map((service) {
                final serviceName = service['service_name']?.toString() ?? '';
                final serviceCapacity = service['capacity']?.toString() ?? '1';

                return DropdownMenuItem<String>(
                  value: serviceName,
                  child: Text(
                    '$serviceName (вместимость: $serviceCapacity)',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _isCreatingRestriction
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedService = value;
                        final maxCapacity = _getSelectedServiceCapacity();
                        if (_blockedCount > maxCapacity) {
                          _blockedCount = maxCapacity;
                        }
                      });
                    },
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade400),
              ),
              title: const Text('Дата'),
              subtitle: Text(_formatDate(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _isCreatingRestriction ? null : _pickDate,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                    title: const Text('Начало'),
                    subtitle: Text(_formatTimeOfDay(_startTime)),
                    trailing: const Icon(Icons.access_time),
                    onTap: _isCreatingRestriction ? null : _pickStartTime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade400),
                    ),
                    title: const Text('Конец'),
                    subtitle: Text(_formatTimeOfDay(_endTime)),
                    trailing: const Icon(Icons.access_time),
                    onTap: _isCreatingRestriction ? null : _pickEndTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Сколько мест ограничить: $_blockedCount из $capacity',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            Slider(
              value: _blockedCount.toDouble(),
              min: 1,
              max: capacity.toDouble(),
              divisions: capacity > 1 ? capacity - 1 : 1,
              label: _blockedCount.toString(),
              onChanged: _isCreatingRestriction
                  ? null
                  : (value) {
                      setState(() {
                        _blockedCount = value.round().clamp(1, capacity);
                      });
                    },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    _isCreatingRestriction ? null : _createRestriction,
                icon: const Icon(Icons.block),
                label: _isCreatingRestriction
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Применить ограничение'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestrictionsCard() {
    final groups = _buildRestrictionGroups();

    return Card(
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
              'Текущие ограничения',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (_isLoadingRestrictions)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (groups.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Ограничений пока нет'),
              )
            else
              ListView.separated(
                itemCount: groups.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const Divider(height: 20),
                itemBuilder: (context, index) {
                  final group = groups[index];

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.18),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.serviceName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('Время: ${_formatDateTime(group.startTime)}'),
                        const SizedBox(height: 4),
                        Text('Ограничено мест: ${group.blockedCount}'),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: () => _removeRestrictionGroup(
                              serviceName: group.serviceName,
                              startTime: group.startTime,
                              blockedCount: group.blockedCount,
                            ),
                            icon: const Icon(Icons.delete),
                            label: const Text('Удалить'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _isLoadingServices;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ограничения услуг'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _loadInitialData();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _services.isEmpty
              ? RefreshIndicator(
                  onRefresh: _loadInitialData,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 180),
                      Center(
                        child: Text(
                          'Список услуг пуст',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadInitialData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      _buildFormCard(),
                      const SizedBox(height: 16),
                      _buildRestrictionsCard(),
                    ],
                  ),
                ),
    );
  }
}

class _RestrictionGroup {
  final String serviceName;
  final DateTime startTime;
  final int blockedCount;

  const _RestrictionGroup({
    required this.serviceName,
    required this.startTime,
    required this.blockedCount,
  });

  _RestrictionGroup copyWith({
    String? serviceName,
    DateTime? startTime,
    int? blockedCount,
  }) {
    return _RestrictionGroup(
      serviceName: serviceName ?? this.serviceName,
      startTime: startTime ?? this.startTime,
      blockedCount: blockedCount ?? this.blockedCount,
    );
  }
}