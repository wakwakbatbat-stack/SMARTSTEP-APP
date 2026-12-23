/// ⚠️ ملاحظة مهمة: ميزة "الإخلاءات" لسه معندهاش أي بيانات فعلية في النظام
/// (اتأكد ده على السيرفر الحي والاحتياطي كمان — GET /mobile/evacuations رجع صفر طلبات في
/// الحالتين). شكل الحقول هنا مبني على التسمية الشائعة في باقي النظام (building/unit/status)
/// ونفس نمط models/maintenance_request.dart، لكنه لم يتأكد من استجابة فعلية فيها بيانات.
/// أول ما يتعمل أول طلب إخلاء حقيقي، نفّذ الطلب فعليًا وقارن الحقول هنا بالـ JSON الراجع،
/// وعدّل fromJson لو فيه فرق — ده المكان الوحيد المطلوب تعديله.
class Evacuation {
  final int id;
  final String? unitNumber;
  final String? buildingName;
  final String? status;
  final String? reason;
  final DateTime? scheduledDate;
  final String? createdByName;
  final DateTime? createdAt;

  Evacuation({
    required this.id,
    this.unitNumber,
    this.buildingName,
    this.status,
    this.reason,
    this.scheduledDate,
    this.createdByName,
    this.createdAt,
  });

  factory Evacuation.fromJson(Map<String, dynamic> json) {
    final unit = json['unit'] as Map?;
    final building = json['building'] as Map? ?? (unit?['building'] as Map?);
    final createdBy = (json['created_by'] as Map?) ?? (json['user'] as Map?);

    return Evacuation(
      id: json['id'] as int,
      unitNumber: (unit?['unit_number'] ?? json['unit_number'])?.toString(),
      buildingName: (building?['name'] ?? json['building_name'])?.toString(),
      status: json['status']?.toString(),
      reason: (json['reason'] ?? json['notes'])?.toString(),
      scheduledDate: DateTime.tryParse(json['scheduled_date']?.toString() ?? json['inspection_date']?.toString() ?? ''),
      createdByName: createdBy?['name']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  String get statusLabel => switch (status) {
        'requested' => 'طلب جديد',
        'scheduled' => 'مجدولة',
        'inspected' => 'تم الكشف',
        'completed' => 'مكتملة',
        'rejected' => 'مرفوضة',
        _ => status ?? '—',
      };
}
