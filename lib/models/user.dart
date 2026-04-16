class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String authProvider;
  final bool isActive;
  final bool isVerified;
  final String requestedRole;
  final bool pendingApproval;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.authProvider,
    required this.isActive,
    required this.isVerified,
    required this.requestedRole,
    required this.pendingApproval,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isOrganizer => role == 'organizer' || role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'student',
      department: json['department'] as String? ?? 'General',
      authProvider: json['auth_provider'] as String? ?? 'local',
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      requestedRole: json['requested_role'] as String? ?? 'student',
      pendingApproval: json['pending_approval'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'role': role,
      'department': department,
      'auth_provider': authProvider,
      'is_active': isActive,
      'is_verified': isVerified,
      'requested_role': requestedRole,
      'pending_approval': pendingApproval,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
