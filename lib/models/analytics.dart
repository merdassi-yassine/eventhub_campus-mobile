class EventMetric {
  final int eventId;
  final int count;

  EventMetric({required this.eventId, required this.count});

  factory EventMetric.fromJson(Map<String, dynamic> json) {
    return EventMetric(
      eventId: json['event_id'] as int,
      count: json['count'] as int,
    );
  }
}

class AnalyticsModel {
  final List<EventMetric> registrationsPerEvent;
  final List<EventMetric> attendancePerEvent;
  final List<EventMetric> popularEvents;

  AnalyticsModel({
    required this.registrationsPerEvent,
    required this.attendancePerEvent,
    required this.popularEvents,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) {
    List<EventMetric> parseList(String key) {
      return (json[key] as List<dynamic>)
          .map((item) => EventMetric.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return AnalyticsModel(
      registrationsPerEvent: parseList('registrations_per_event'),
      attendancePerEvent: parseList('attendance_per_event'),
      popularEvents: parseList('popular_events'),
    );
  }
}
