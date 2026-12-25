/// تم تأكيد شكل الحقول من استجابة حقيقية لـ GET /mobile/maintenance-requests/supervisor
/// (الوحدة في unit.number، المبنى في building.name، التخصص في specialty.name،
/// الفني في technician.name، priority مش موجود فعليًا في الاستجابة الحالية).
class MaintenanceRequest {
  final int id;
  final String? unitNumber;
  final String? buildingName;
  final String? status;
  final String? priority;
  final String? description;
  final String? subSpecialty;
  final String? technicianName;
  final String? creatorName;
  final DateTime? createdAt;

  MaintenanceRequest({
    required this.id,
    this.unitNumber,
    this.buildingName,
    this.status,
    this.priority,
    this.description,
    this.subSpecialty,
    this.technicianName,
    this.creatorName,
    this.createdAt,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    final unit = json['unit'] as Map?;
    final building = json['building'] as Map? ?? (unit?['building'] as Map?);
    final technician = json['technician'] as Map?;
    final specialty = json['specialty'] as Map?;
    final creator = json['creator'] as Map?;

    return MaintenanceRequest(
      id: json['id'] as int,
      unitNumber: (unit?['number'] ?? unit?['unit_number'] ?? json['unit_number'])?.toString(),
      buildingName: (building?['name'] ?? unit?['building_name'] ?? json['building_name'])?.toString(),
      status: json['status']?.toString(),
      priority: json['priority']?.toString(),
      description: (json['description'] ?? json['notes'])?.toString(),
      subSpecialty: (specialty?['name'] ?? specialty?['main_specialty'] ?? json['sub_specialty'])?.toString(),
      technicianName: (technician?['name'] ?? json['technician_name'])?.toString(),
      creatorName: (creator?['name'] ?? json['creator_name'])?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'بانتظار التعيين';
      case 'assigned':
        return 'معيّن لفني';
      case 'in_progress':
        return 'جاري التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'rejected':
        return 'مرفوض';
      default:
        return status ?? '—';
    }
  }
}
