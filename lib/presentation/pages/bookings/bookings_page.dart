import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:dorm/services/notification_service.dart';

class BookingsPage extends StatefulWidget {
  final int residentId;

  const BookingsPage({super.key, required this.residentId});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> _services = [];
  String? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _selectedDuration = 1;
  bool _isLoading = false;
  String _errorMessage = '';
  String _successMessage = '';
  String _timeSlotMessage = '';
  int _workingHours = 8;
  int _capacity = 1;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final response = await _supabase
          .from('service')
          .select('service_name, working_hours, capacity');

      if (!mounted) return;

      setState(() {
        _services = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Ошибка загрузки услуг: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<bool> _checkBookingLimit() async {
    try {
      final now = DateTime.now();
      final startOfWeek = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      final response = await _supabase
          .from('booking')
          .select()
          .eq('resident_id', widget.residentId)
          .eq('service_name', _selectedService!)
          .gte('start_time', startOfWeek.toIso8601String())
          .lte('start_time', endOfWeek.toIso8601String());

      return response.length + _selectedDuration <= 4;
    } catch (e) {
      return false;
    }
  }

  Future<void> _checkTimeSlots() async {
    if (_selectedService == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      return;
    }

    setState(() {
      _timeSlotMessage = '';
    });

    final service =
        _services.firstWhere((s) => s['service_name'] == _selectedService);
    _capacity = service['capacity'] as int;
    _workingHours = service['working_hours'] as int;

    final startHour = _selectedTime!.hour;
    if (startHour < 8 || startHour >= 8 + _workingHours) {
      setState(() {
        _timeSlotMessage =
            'Время должно быть между 8:00 и ${8 + _workingHours}:00';
      });
      return;
    }

    if (startHour + _selectedDuration > 8 + _workingHours) {
      setState(() {
        _timeSlotMessage =
            'Выбранная длительность выходит за пределы рабочего времени';
      });
      return;
    }

    List<String> unavailableSlots = [];
    for (int i = 0; i < _selectedDuration; i++) {
      final startTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour + i,
        0,
      );
      final endTime = startTime.add(const Duration(hours: 1));

      final existingBookings = await _supabase
          .from('booking')
          .select()
          .eq('service_name', _selectedService!)
          .gte('start_time', startTime.toIso8601String())
          .lt('start_time', endTime.toIso8601String());

      if (existingBookings.length >= _capacity) {
        unavailableSlots.add('${startTime.hour}:00');
      }
    }

    if (unavailableSlots.isNotEmpty) {
      setState(() {
        _timeSlotMessage =
            'Следующие временные слоты недоступны: ${unavailableSlots.join(', ')}';
      });
    } else {
      setState(() {
        _timeSlotMessage = 'Все выбранные временные слоты доступны';
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedService == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      setState(() {
        _errorMessage = 'Пожалуйста, заполните все поля';
      });
      return;
    }

    final canBook = await _checkBookingLimit();
    if (!canBook) {
      setState(() {
        _errorMessage = 'Превышен лимит бронирований (максимум 4 в неделю)';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _successMessage = '';
    });

    try {
      final service =
          _services.firstWhere((s) => s['service_name'] == _selectedService);
      _capacity = service['capacity'] as int;
      _workingHours = service['working_hours'] as int;

      final startHour = _selectedTime!.hour;
      if (startHour < 8 || startHour >= 8 + _workingHours) {
        setState(() {
          _errorMessage =
              'Время должно быть между 8:00 и ${8 + _workingHours}:00';
          _isLoading = false;
        });
        return;
      }

      if (startHour + _selectedDuration > 8 + _workingHours) {
        setState(() {
          _errorMessage =
              'Выбранная длительность выходит за пределы рабочего времени';
          _isLoading = false;
        });
        return;
      }

      List<String> bookedSlots = [];
      List<String> failedSlots = [];

      for (int i = 0; i < _selectedDuration; i++) {
        final startTime = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour + i,
        );

        final endTime = startTime.add(const Duration(hours: 1));

        final existingBookings = await _supabase
            .from('booking')
            .select()
            .eq('service_name', _selectedService!)
            .gte('start_time', startTime.toIso8601String())
            .lt('start_time', endTime.toIso8601String());

        if (existingBookings.length >= _capacity) {
          failedSlots.add('${startTime.hour}:00');
          continue;
        }

        final inserted = await _supabase
            .from('booking')
            .insert({
              'resident_id': widget.residentId,
              'service_name': _selectedService,
              'start_time': startTime.toIso8601String(),
              'duration': 60,
            })
            .select()
            .single();

        final int bookingId = inserted['booking_id'] as int;

        final DateTime bookingStart = DateTime.parse(
          inserted['start_time'] as String,
        );

        await NotificationService.scheduleBookingReminderFromSettings(
          bookingId: bookingId,
          bookingTime: bookingStart,
          serviceName: _selectedService!,
        );

        bookedSlots.add('${startTime.hour}:00');
      }

      if (!mounted) return;

      setState(() {
        if (bookedSlots.isNotEmpty) {
          _successMessage =
              'Успешно забронированы слоты: ${bookedSlots.join(', ')}';
        }

        if (failedSlots.isNotEmpty) {
          _errorMessage =
              'Не удалось забронировать слоты: ${failedSlots.join(', ')}';
        }

        if (bookedSlots.isEmpty && failedSlots.isNotEmpty) {
          _errorMessage = 'Не удалось забронировать ни один слот';
        }

        if (failedSlots.isEmpty) {
          _selectedService = null;
          _selectedDate = null;
          _selectedTime = null;
          _selectedDuration = 1;
          _timeSlotMessage = '';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Ошибка при создании бронирования: ${e.toString()}';
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final initialTime = _selectedTime ?? const TimeOfDay(hour: 8, minute: 0);

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = TimeOfDay(hour: pickedTime.hour, minute: 0);
      });
      _checkTimeSlots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новое бронирование'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Услуга',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedService,
                items: _services
                    .map(
                      (service) => DropdownMenuItem<String>(
                        value: service['service_name'] as String,
                        child: Text(service['service_name'] as String),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedService = value;
                    if (value != null) {
                      final service = _services.firstWhere(
                        (s) => s['service_name'] == value,
                      );
                      _workingHours = service['working_hours'] as int;
                      _capacity = service['capacity'] as int;
                    }
                    _timeSlotMessage = '';
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Пожалуйста, выберите услугу';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Дата',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _selectedDate = pickedDate;
                      _timeSlotMessage = '';
                    });
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('dd.MM.yyyy').format(_selectedDate!)
                        : 'Выберите дату',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Время начала (8:00 - ${8 + _workingHours}:00)',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _selectTime(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  child: Text(
                    _selectedTime != null
                        ? '${_selectedTime!.hour}:00'
                        : 'Выберите время',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Длительность (часы)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [1, 2, 3].map((duration) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedDuration == duration
                          ? Colors.blue
                          : Colors.grey[300],
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedDuration = duration;
                      });
                      _checkTimeSlots();
                    },
                    child: Text(
                      '$duration час${duration > 1 ? 'а' : ''}',
                      style: TextStyle(
                        color: _selectedDuration == duration
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              if (_timeSlotMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _timeSlotMessage,
                    style: TextStyle(
                      color: _timeSlotMessage.contains('недоступны')
                          ? Colors.orange
                          : _timeSlotMessage.contains('доступны')
                              ? Colors.green
                              : Colors.black,
                    ),
                  ),
                ),
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (_successMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _successMessage,
                    style: const TextStyle(color: Colors.green),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitBooking,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Забронировать'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}