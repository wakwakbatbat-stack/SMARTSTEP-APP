import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/evacuation.dart';
import 'evacuations_repository.dart';

/// شاشة الإخلاءات. ⚠️ راجع الملاحظة في lib/models/evacuation.dart — الحقول لسه
/// محتاجة تأكيد من أول طلب حقيقي.
class EvacuationsScreen extends StatefulWidget {
  const EvacuationsScreen({super.key});

  @override
  State<EvacuationsScreen> createState() => _EvacuationsScreenState();
}

class _EvacuationsScreenState extends State<EvacuationsScreen> {
  final _repository = EvacuationsRepository();
  late Future<List<Evacuation>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchEvacuations();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchEvacuations());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإخلاءات')),
      body: FutureBuilder<List<Evacuation>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل طلبات الإخلاء';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final evacuations = snapshot.data ?? [];
          if (evacuations.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(children: const [
                SizedBox(height: 120),
                EmptyView(message: 'لا توجد طلبات إخلاء حاليًا', icon: Icons.meeting_room_outlined),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: evacuations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _EvacuationCard(evacuation: evacuations[index]),
            ),
          );
        },
      ),
    );
  }
}

class _EvacuationCard extends StatelessWidget {
  final Evacuation evacuation;
  const _EvacuationCard({required this.evacuation});

  Color get _statusColor => switch (evacuation.status) {
        'completed' => AppColors.success,
        'rejected' => AppColors.danger,
        _ => AppColors.warning,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    evacuation.unitNumber != null ? 'وحدة ${evacuation.unitNumber}' : 'طلب #${evacuation.id}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(evacuation.statusLabel,
                      style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (evacuation.buildingName != null) ...[
              const SizedBox(height: 4),
              Text(evacuation.buildingName!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
            if (evacuation.reason != null && evacuation.reason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(evacuation.reason!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            ],
            if (evacuation.createdByName != null) ...[
              const SizedBox(height: 4),
              Text('بواسطة: ${evacuation.createdByName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            ],
          ],
        ),
      ),
    );
  }
}
