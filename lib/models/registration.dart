class RegistrationModel {
  final int id;
  final int userId;
  final int eventId;
  final String status;
  final DateTime? registeredAt;

  RegistrationModel({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.status,
    this.registeredAt,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      eventId: json['event_id'] as int,
      status: json['status'] as String,
      registeredAt: json['registered_at'] != null
          ? DateTime.tryParse(json['registered_at'] as String)
          : null,
    );
  }
}
