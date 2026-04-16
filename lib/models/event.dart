class EventModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final int capacity;
  final int organizerId;
  final String status;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.capacity,
    required this.organizerId,
    required this.status,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      capacity: json['capacity'] as int,
      organizerId: json['organizer_id'] as int,
      status: json['status'] as String,
    );
  }
}
