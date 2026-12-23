import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/store_request.dart';
import 'store_requests_repository.dart';

/// شاشة طلبات المخزن. ⚠️ راجع الملاحظة في lib/models/store_request.dart — الحقول
/// لسه محتاجة تأكيد من أول طلب حقيقي.
class StoreRequestsScreen extends StatefulWidget {
  const StoreRequestsScreen({super.key});

  @override
  State<StoreRequestsScreen> createState() => _StoreRequestsScreenState();
}

class _StoreRequestsScreenState extends State<StoreRequestsScreen> {
  final _repository = StoreRequestsRepository();
  late Future<List<StoreRequest>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchRequests();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchRequests());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلبات المخزن')),
      body: FutureBuilder<List<StoreRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل طلبات المخزن';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(children: const [
                SizedBox(height: 120),
                EmptyView(message: 'لا توجد طلبات مخزن حاليًا', icon: Icons.inventory_2_outlined),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: requests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _RequestCard(request: requests[index]),
            ),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final StoreRequest request;
  const _RequestCard({required this.request});

  Color get _statusColor => switch (request.status) {
        'dispensed' || 'approved' => AppColors.success,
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
                    request.itemName ?? 'طلب #${request.id}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(request.statusLabel,
                      style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (request.quantity != null) ...[
              const SizedBox(height: 4),
              Text('الكمية: ${request.quantity}${request.unitLabel != null ? ' ${request.unitLabel}' : ''}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
            if (request.buildingName != null) ...[
              const SizedBox(height: 4),
              Text(request.buildingName!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
            if (request.requestedByName != null) ...[
              const SizedBox(height: 4),
              Text('بواسطة: ${request.requestedByName}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            ],
          ],
        ),
      ),
    );
  }
}
