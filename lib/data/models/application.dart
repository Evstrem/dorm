class Application {
  final int applicationId;
  final int residentId;
  final String applicationType;
  final DateTime applicationDate;
  final String details;
  final String status;
  final String residentFullName;
  final String? statusComment;

  Application({
    required this.applicationId,
    required this.residentId,
    required this.applicationType,
    required this.applicationDate,
    required this.details,
    required this.status,
    required this.residentFullName,
    this.statusComment,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      applicationId: json['application_id'] as int,
      residentId: json['resident_id'] as int,
      applicationType: json['application_type']?.toString() ?? '',
      applicationDate: DateTime.parse(json['application_date'].toString()),
      details: json['details']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      residentFullName: json['resident']?['full_name']?.toString() ?? '',
      statusComment: json['status_comment']?.toString(),
    );
  }

  Application copyWith({
    int? applicationId,
    int? residentId,
    String? applicationType,
    DateTime? applicationDate,
    String? details,
    String? status,
    String? residentFullName,
    String? statusComment,
    bool clearStatusComment = false,
  }) {
    return Application(
      applicationId: applicationId ?? this.applicationId,
      residentId: residentId ?? this.residentId,
      applicationType: applicationType ?? this.applicationType,
      applicationDate: applicationDate ?? this.applicationDate,
      details: details ?? this.details,
      status: status ?? this.status,
      residentFullName: residentFullName ?? this.residentFullName,
      statusComment: clearStatusComment
          ? null
          : (statusComment ?? this.statusComment),
    );
  }
}