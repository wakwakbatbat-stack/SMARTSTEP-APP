/// ⚠️ ملاحظة مهمة: شكل الحقول هنا مبني على التسمية الشائعة في باقي النظام
/// (status / priority / unit / building / sub_specialty / technician) لكن لم يتم
/// تأكيده على استجابة فعلية من MaintenanceRequestController::mine()/show() في
/// هذه الجلسة. قبل الاعتماد النهائي، نفّذ طلب فعلي للـ API وقارن أسماء الحقول هنا
/// بالـ JSON الراجع فعليًا، وعدّل fromJson لو فيه فرق — ده المكان الوحيد المطلوب تعديله.
class MaintenanceRequest {
  final int id;
  final String? unitNumber;
  final String? buildingName;
  final String? status;
  final String? priority;
  final String? description;
  final String? subSpecialty;
  final String? technicianName;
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
    this.createdAt,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    final unit = json['unit'] as Map?;
    final building = json['building'] as Map? ?? (unit?['building'] as Map?);
    final technician = json['technician'] as Map?;

    return MaintenanceRequest(
      id: json['id'] as int,
      unitNumber: (unit?['unit_number'] ?? json['unit_number'])?.toString(),
      buildingName: (building?['name'] ?? json['building_name'])?.toString(),
      status: json['status']?.toString(),
      priority: json['priority']?.toString(),
      description: (json['description'] ?? json['notes'])?.toString(),
      subSpecialty: (json['sub_specialty'] is Map
              ? (json['sub_specialty'] as Map)['name']
              : json['sub_specialty'])
          ?.toString(),
      technicianName: (technician?['name'] ?? json['technician_name'])?.toString(),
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
