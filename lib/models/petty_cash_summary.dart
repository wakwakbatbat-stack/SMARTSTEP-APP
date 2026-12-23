/// يطابق استجابة GET /api/mobile/petty-cash/me فعليًا (تم التأكد منها على السيرفر الحقيقي).
class PettyCashSummary {
  final num received;
  final num spent;
  final num returned;
  final num balance;
  final String currency;
  final bool canManage;
  final bool canViewAll;
  final int editWindowHours;

  PettyCashSummary({
    required this.received,
    required this.spent,
    required this.returned,
    required this.balance,
    required this.currency,
    required this.canManage,
    required this.canViewAll,
    required this.editWindowHours,
  });

  factory PettyCashSummary.fromJson(Map<String, dynamic> json) {
    final summary = (json['summary'] as Map?) ?? {};
    return PettyCashSummary(
      received: (summary['received'] as num?) ?? 0,
      spent: (summary['spent'] as num?) ?? 0,
      returned: (summary['returned'] as num?) ?? 0,
      balance: (summary['balance'] as num?) ?? 0,
      currency: summary['currency']?.toString() ?? 'درهم إماراتي',
      canManage: json['can_manage'] == true,
      canViewAll: json['can_view_all'] == true,
      editWindowHours: (json['edit_window_hours'] as num?)?.toInt() ?? 24,
    );
  }
}
