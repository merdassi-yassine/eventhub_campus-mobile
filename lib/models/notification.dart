class NotificationModel {
  final int id;
  final int userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      isRead: json['is_read'] as bool,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  String get cleanedMessage {
    final raw = message.trim();
    final payloadIndex = raw.indexOf('Charge utile:');
    final base = payloadIndex >= 0 ? raw.substring(0, payloadIndex).trim() : raw;

    if (base.isNotEmpty) {
      return base;
    }

    switch (type) {
      case 'registration_created':
        return 'Votre participation a ete enregistree avec succes.';
      case 'registration_cancelled':
        return 'Votre participation a ete annulee.';
      case 'attendance_validated':
        return 'Votre presence a ete confirmee par l organisateur.';
      case 'event_created':
        return 'Un nouvel evenement a ete publie sur la plateforme.';
      default:
        return 'Une nouvelle information est disponible sur votre espace.';
    }
  }

  String get displayTitle {
    if (title.trim().isNotEmpty) {
      return title.trim();
    }

    switch (type) {
      case 'registration_created':
        return 'Inscription confirmee';
      case 'registration_cancelled':
        return 'Inscription annulee';
      case 'attendance_validated':
        return 'Presence validee';
      case 'event_created':
        return 'Nouvel evenement';
      default:
        return 'Notification';
    }
  }

  String get typeLabel {
    switch (type) {
      case 'registration_created':
        return 'Confirmation';
      case 'registration_cancelled':
        return 'Annulation';
      case 'attendance_validated':
        return 'Presence';
      case 'event_created':
        return 'Information';
      default:
        return 'Notification';
    }
  }
}
