class Service {
  final String serviceName; 
  final int workingHours;
  final int bookingDuration;
  final int capacity;
  final String location;

  Service({
    required this.serviceName,
    required this.workingHours,
    required this.bookingDuration,
    required this.capacity,
    required this.location,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceName: json['service_name'] as String,
      workingHours: json['working_hours'] as int,
      bookingDuration: json['booking_duration'] as int,
      capacity: json['capacity'] as int,
      location: json['location'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_name': serviceName,
      'working_hours': workingHours,
      'booking_duration': bookingDuration,
      'capacity': capacity,
      'location': location,
    };
  }
}