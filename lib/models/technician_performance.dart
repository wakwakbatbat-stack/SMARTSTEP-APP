/// يطابق استجابة GET /api/mobile/technicians/me/performance (وبنفس الشكل لأي فني تاني
/// عن طريق /api/mobile/technicians/{id}/performance) — تم التأكد منها على السيرفر الحقيقي.
class PerformancePoint {
  final String label;
  final int completed;
  final int rejected;
  PerformancePoint({required this.label, required this.completed, required this.rejected});

  factory PerformancePoint.fromJson(Map<String, dynamic> json) => PerformancePoint(
        label: json['label']?.toString() ?? '',
        completed: (json['completed'] as num?)?.toInt() ?? 0,
        rejected: (json['rejected'] as num?)?.toInt() ?? 0,
      );
}

class TechnicianPerformance {
  final int technicianId;
  final String technicianName;
  final String? technicianStatus;
  final String periodFrom;
  final String periodTo;

  final int completed;
  final int rejected;
  final num? rejectionRate;
  final int withinDay;
  final num? withinDayRate;
  final num? turnaroundMinutes;
  final int emergency;
  final int delayed;
  final int? rank;
  final int? rankOf;

  final int teamCompleted;
  final num? teamRejectionRate;

  final int openTotal;
  final int openLate;

  final List<PerformancePoint> timeline;

  TechnicianPerformance({
    required this.technicianId,
    required this.technicianName,
    this.technicianStatus,
    required this.periodFrom,
    required this.periodTo,
    required this.completed,
    required this.rejected,
    this.rejectionRate,
    required this.withinDay,
    this.withinDayRate,
    this.turnaroundMinutes,
    required this.emergency,
    required this.delayed,
    this.rank,
    this.rankOf,
    required this.teamCompleted,
    this.teamRejectionRate,
    required this.openTotal,
    required this.openLate,
    required this.timeline,
  });

  factory TechnicianPerformance.fromJson(Map<String, dynamic> json) {
    final tech = (json['technician'] as Map?) ?? {};
    final period = (json['period'] as Map?) ?? {};
    final summary = (json['summary'] as Map?) ?? {};
    final team = (json['team'] as Map?) ?? {};
    final open = (json['open'] as Map?) ?? {};
    final timeline = (json['timeline'] as Map?) ?? {};
    final points = (timeline['points'] as List?) ?? [];

    return TechnicianPerformance(
      technicianId: (tech['id'] as num?)?.toInt() ?? 0,
      technicianName: tech['name']?.toString() ?? '—',
      technicianStatus: tech['status']?.toString(),
      periodFrom: period['from']?.toString() ?? '',
      periodTo: period['to']?.toString() ?? '',
      completed: (summary['completed'] as num?)?.toInt() ?? 0,
      rejected: (summary['rejected'] as num?)?.toInt() ?? 0,
      rejectionRate: summary['rejection_rate'] as num?,
      withinDay: (summary['within_day'] as num?)?.toInt() ?? 0,
      withinDayRate: summary['within_day_rate'] as num?,
      turnaroundMinutes: summary['turnaround_minutes'] as num?,
      emergency: (summary['emergency'] as num?)?.toInt() ?? 0,
      delayed: (summary['delayed'] as num?)?.toInt() ?? 0,
      rank: (summary['rank'] as num?)?.toInt(),
      rankOf: (summary['rank_of'] as num?)?.toInt(),
      teamCompleted: (team['completed'] as num?)?.toInt() ?? 0,
      teamRejectionRate: team['rejection_rate'] as num?,
      openTotal: (open['total'] as num?)?.toInt() ?? 0,
      openLate: (open['late'] as num?)?.toInt() ?? 0,
      timeline: points.map((e) => PerformancePoint.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
