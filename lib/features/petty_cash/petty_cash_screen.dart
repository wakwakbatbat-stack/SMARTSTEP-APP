import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/petty_cash_summary.dart';
import 'petty_cash_repository.dart';

/// "عهدتي" النقدية — كل موظف بيشوف بيانات عهدته هو بس (GET /mobile/petty-cash/me).
class PettyCashScreen extends StatefulWidget {
  const PettyCashScreen({super.key});

  @override
  State<PettyCashScreen> createState() => _PettyCashScreenState();
}

class _PettyCashScreenState extends State<PettyCashScreen> {
  final _repository = PettyCashRepository();
  late Future<PettyCashSummary> _future;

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
      appBar: AppBar(title: const Text('العهدة النقدية')),
      body: FutureBuilder<PettyCashSummary>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل بيانات العهدة';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final s = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('الرصيد المتاح', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(
                        '${s.balance} ${s.currency}',
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _StatTile(label: 'المستلم', value: s.received, color: AppColors.success)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatTile(label: 'المصروف', value: s.spent, color: AppColors.danger)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatTile(label: 'المرتجع', value: s.returned, color: AppColors.warning)),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          icon: Icons.timer_outlined,
                          text: 'بإمكانك تعديل أي حركة خلال ${s.editWindowHours} ساعة من إضافتها',
                        ),
                        if (s.canManage) ...[
                          const SizedBox(height: 10),
                          const _InfoRow(icon: Icons.edit_outlined, text: 'عندك صلاحية إدارة العهدة'),
                        ],
                        if (s.canViewAll) ...[
                          const SizedBox(height: 10),
                          const _InfoRow(icon: Icons.visibility_outlined, text: 'عندك صلاحية مشاهدة كل العُهد'),
                        ],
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

class _StatTile extends StatelessWidget {
  final String label;
  final num value;
  final Color color;
  const _StatTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: softShadow(),
      ),
      child: Column(
        children: [
          Text('$value', style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.chipText),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    );
  }
}
