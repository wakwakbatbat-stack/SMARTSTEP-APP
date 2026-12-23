/// ⚠️ ملاحظة مهمة: ميزة "طلبات المخزن" لسه معندهاش أي بيانات فعلية في النظام
/// (اتأكد ده على السيرفر الحي والاحتياطي كمان — GET /mobile/store/requests رجع صفر طلبات
/// في الحالتين). شكل الحقول هنا مبني على التسمية الشائعة في باقي النظام (building/unit/status/
/// requested_by) ومطابق لنفس نمط models/maintenance_request.dart، لكنه لم يتأكد من استجابة
/// فعلية فيها بيانات. أول ما يتعمل أول طلب مخزن حقيقي، نفّذ الطلب فعليًا وقارن الحقول هنا
/// بالـ JSON الراجع، وعدّل fromJson لو فيه فرق — ده المكان الوحيد المطلوب تعديله.
class StoreRequest {
  final int id;
  final String? itemName;
  final num? quantity;
  final String? unitLabel;
  final String? status;
  final String? buildingName;
  final String? requestedByName;
  final String? notes;
  final DateTime? createdAt;

  StoreRequest({
    required this.id,
    this.itemName,
    this.quantity,
    this.unitLabel,
    this.status,
    this.buildingName,
    this.requestedByName,
    this.notes,
    this.createdAt,
  });

  factory StoreRequest.fromJson(Map<String, dynamic> json) {
    final building = json['building'] as Map?;
    final requestedBy = (json['requested_by'] as Map?) ?? (json['user'] as Map?) ?? (json['technician'] as Map?);
    final item = json['item'] as Map?;

    return StoreRequest(
      id: json['id'] as int,
      itemName: (item?['name'] ?? json['item_name'] ?? json['material_name'])?.toString(),
      quantity: json['quantity'] as num?,
      unitLabel: json['unit']?.toString(),
      status: json['status']?.toString(),
      buildingName: (building?['name'] ?? json['building_name'])?.toString(),
      requestedByName: requestedBy?['name']?.toString(),
      notes: (json['notes'] ?? json['description'])?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  String get statusLabel => switch (status) {
        'pending' => 'بانتظار الموافقة',
        'approved' => 'تمت الموافقة',
        'dispensed' => 'تم الصرف',
        'rejected' => 'مرفوض',
        _ => status ?? '—',
      };
}
