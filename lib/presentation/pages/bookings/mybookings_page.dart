import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyBookingsPage extends StatefulWidget {
  final int residentId;

  const MyBookingsPage({super.key, required this.residentId});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final response = await _supabase
          .from('booking')
          .select()
          .eq('resident_id', widget.residentId)
          .order('start_time', ascending: false);

      // Фильтруем записи с null ID
      final validBookings = (response as List)
          .where((booking) => booking['booking_id'] != null)
          .toList();

      setState(() {
        _bookings = List<Map<String, dynamic>>.from(validBookings);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки бронирований: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteBooking(int bookingId) async {
    try {
      await _supabase
          .from('booking')
          .delete()
          .eq('booking_id', bookingId);

      await _loadBookings();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Бронирование успешно удалено')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка при удалении: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои бронирования'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
              ? Center(child: Text(_error))
              : _bookings.isEmpty
                  ? const Center(child: Text('Нет активных бронирований'))
                  : ListView.builder(
                      itemCount: _bookings.length,
                      itemBuilder: (context, index) {
                        final booking = _bookings[index];
                        return BookingCard(
                          booking: booking,
                          onDelete: () => _deleteBooking(booking['booking_id']),
                        );
                      },
                    ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onDelete;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final startTime = DateTime.parse(booking['start_time']);
    final duration = booking['duration'] ?? 0;
    final endTime = startTime.add(Duration(minutes: duration is int ? duration : 0));

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Услуга: ${booking['service_name'] ?? 'Не указана'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteConfirmationDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Дата: ${_formatDate(startTime)}'),
            const SizedBox(height: 8),
            Text('Время: ${_formatTime(startTime)} - ${_formatTime(endTime)}'),
            const SizedBox(height: 8),
            Text('Длительность: ${duration.toString()} минут'),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Подтверждение удаления'),
          content: const Text('Вы уверены, что хотите отменить это бронирование?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}