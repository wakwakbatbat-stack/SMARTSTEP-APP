/// ⚠️ ملاحظة: شكل عنصر الإشعار لسه محتاج تأكيد من استجابة فعلية فيها إشعارات
/// (GET /mobile/notifications رجع قائمة فاضية وقت البناء). الحقول هنا مبنية على
/// التسمية الشائعة لإشعارات لارافيل (title/body/read_at/created_at). أول ما يوصل
/// إشعار حقيقي لأي مستخدم، قارن الحقول هنا بالـ JSON الفعلي وعدّل fromJson لو فيه فرق.
class StaffNotification {
  final String id;
  final String? title;
  final String? body;
  final String? type;
  final DateTime? readAt;
  final DateTime? createdAt;

  StaffNotification({
    required this.id,
    this.title,
    this.body,
    this.type,
    this.readAt,
    this.createdAt,
  });

  bool get isRead => readAt != null;

  factory StaffNotification.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map?) ?? {};
    return StaffNotification(
      id: json['id']?.toString() ?? '',
      title: (data['title'] ?? json['title'])?.toString(),
      body: (data['body'] ?? data['message'] ?? json['body'])?.toString(),
      type: json['type']?.toString(),
      readAt: DateTime.tryParse(json['read_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }
}
