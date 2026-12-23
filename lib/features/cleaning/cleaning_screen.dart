import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/cleaning_unit.dart';
import 'cleaning_repository.dart';

class CleaningScreen extends StatefulWidget {
  const CleaningScreen({super.key});

  @override
  State<CleaningScreen> createState() => _CleaningScreenState();
}

class _CleaningScreenState extends State<CleaningScreen> {
  final _repository = CleaningRepository();
  late Future<List<CleaningUnit>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchUnits();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchUnits());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة النظافة')),
      body: FutureBuilder<List<CleaningUnit>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل بيانات النظافة';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final units = snapshot.data ?? [];
          if (units.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(children: const [
                SizedBox(height: 120),
                EmptyView(message: 'لا توجد وحدات بانتظار النظافة حاليًا', icon: Icons.cleaning_services_outlined),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: units.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _UnitCard(unit: units[index]),
            ),
          );
        },
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  final CleaningUnit unit;
  const _UnitCard({required this.unit});

  @override
  Widget build(BuildContext context) {
    final color = unit.isDelayed ? AppColors.danger : AppColors.warning;
    final statusLabel = unit.isDelayed ? 'متأخرة' : 'جاري العد';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('وحدة ${unit.unitNumber}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(statusLabel,
                      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (unit.buildingName != null) ...[
              const SizedBox(height: 4),
              Text(unit.buildingName!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('من ${unit.hoursSinceCleaning} ساعة', style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                const SizedBox(width: 16),
                Icon(Icons.photo_camera_outlined, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text('${unit.photosCount}/${unit.requiredPhotos} صور',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: unit.photosComplete ? AppColors.success : AppColors.textMuted,
                      fontWeight: unit.photosComplete ? FontWeight.w600 : FontWeight.normal,
                    )),
              ],
            ),
            if (unit.claimedBy != null) ...[
              const SizedBox(height: 6),
              Text('المسؤول: ${unit.claimedBy}', style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ],
          ],
        ),
      ),
    );
  }
}
