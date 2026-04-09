// models/resident.dart
class Resident {
  final int residentId;
  final String fullName;
  final String roomNumber;
  final String phone;
  final String faculty;

  Resident({
    required this.residentId,
    required this.fullName,
    required this.roomNumber,
    required this.phone,
    required this.faculty,
  });

  factory Resident.fromJson(Map<String, dynamic> json) {
    return Resident(
      residentId: json['resident_id'] as int,
      fullName: json['full_name'] as String,
      roomNumber: json['room_number'] as String,
      phone: json['phone'] as String,
      faculty: json['faculty'] as String,
    );
  }

  // Добавляем метод toJson()
  Map<String, dynamic> toJson() {
    return {
      'resident_id': residentId,
      'full_name': fullName,
      'room_number': roomNumber,
      'phone': phone,
      'faculty': faculty,
    };
  }
}