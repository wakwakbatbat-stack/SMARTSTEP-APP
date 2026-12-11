/// يطابق بالظبط شكل الـ JSON اللي بيرجعه AuthService::userPayload() في الباك إند
/// (ده أهم ملف في المشروع — أي تعديل في شكل استجابة السيرفر لازم ينعكس هنا).
class StaffUser {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final String? preferredLanguage;
  final String? technicianStatus;
  final List<String> roles;
  final List<String> roleLabels;
  final List<String> permissions;
  final bool isSuperAdmin;
  final bool canSuperviseMaintenance;
  final bool isTechnician;

  StaffUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.photoUrl,
    this.preferredLanguage,
    this.technicianStatus,
    required this.roles,
    required this.roleLabels,
    required this.permissions,
    required this.isSuperAdmin,
    required this.canSuperviseMaintenance,
    required this.isTechnician,
  });

  factory StaffUser.fromJson(Map<String, dynamic> json) {
    final abilities = (json['abilities'] as Map?) ?? {};
    return StaffUser(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      photoUrl: json['photo_url']?.toString(),
      preferredLanguage: json['preferred_language']?.toString(),
      technicianStatus: json['technician_status']?.toString(),
      roles: (json['roles'] as List? ?? []).map((e) => e.toString()).toList(),
      roleLabels: (json['role_labels'] as List? ?? []).map((e) => e.toString()).toList(),
      permissions: (json['permissions'] as List? ?? []).map((e) => e.toString()).toList(),
      isSuperAdmin: json['is_super_admin'] == true,
      canSuperviseMaintenance: abilities['supervise_maintenance'] == true,
      isTechnician: abilities['technician'] == true,
    );
  }

  /// بيرجع true لو عند المستخدم الصلاحية دي، أو لو هو Super Admin (بيملك كل الصلاحيات فعليًا).
  bool can(String permission) => isSuperAdmin || permissions.contains(permission);

  bool hasAnyOf(List<String> perms) => perms.any(can);

  bool hasRole(String role) => roles.contains(role);
}
