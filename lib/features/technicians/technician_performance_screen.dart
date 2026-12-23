import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/technician_performance.dart';
import 'technician_performance_repository.dart';

class TechnicianPerformanceScreen extends StatefulWidget {
  const TechnicianPerformanceScreen({super.key});

  @override
  State<TechnicianPerformanceScreen> createState() => _TechnicianPerformanceScreenState();
}

class _TechnicianPerformanceScreenState extends State<TechnicianPerformanceScreen> {
  final _repository = TechnicianPerformanceRepository();
  late Future<TechnicianPerformance> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchMe();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchMe());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أداء الفنيين')),
      body: FutureBuilder<TechnicianPerformance>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل بيانات الأداء';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final p = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(p.technicianName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('الفترة: ${p.periodFrom} — ${p.periodTo}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                if (p.rank != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.chipBg, borderRadius: BorderRadius.circular(20)),
                    child: Text('الترتيب ${p.rank} من ${p.rankOf ?? '—'}',
                        style: const TextStyle(color: AppColors.chipText, fontWeight: FontWeight.w600, fontSize: 12.5)),
                  ),
                ],
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  children: [
                    _StatCard(label: 'طلبات مكتملة', value: '${p.completed}', color: AppColors.success),
                    _StatCard(label: 'طلبات مرفوضة', value: '${p.rejected}', color: AppColors.danger),
                    _StatCard(
                        label: 'خلال نفس اليوم',
                        value: p.withinDayRate != null ? '${p.withinDayRate}%' : '—',
                        color: AppColors.primary),
                    _StatCard(
                        label: 'متوسط وقت الإنجاز',
                        value: p.turnaroundMinutes != null ? '${p.turnaroundMinutes} دقيقة' : '—',
                        color: AppColors.warning),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('طلبات مفتوحة حاليًا', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: _MiniStat(label: 'إجمالي', value: p.openTotal)),
                            Expanded(child: _MiniStat(label: 'متأخرة', value: p.openLate, danger: p.openLate > 0)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('مقارنة بمتوسط الفريق', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        const SizedBox(height: 10),
                        Text('إجمالي إنجاز الفريق: ${p.teamCompleted} طلب',
                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        if (p.teamRejectionRate != null)
                          Text('متوسط نسبة الرفض للفريق: ${p.teamRejectionRate}%',
                              style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: softShadow()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final bool danger;
  const _MiniStat({required this.label, required this.value, this.danger = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: danger ? AppColors.danger : AppColors.ink)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }
}
