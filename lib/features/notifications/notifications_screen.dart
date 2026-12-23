import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/staff_notification.dart';
import 'notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _repository = NotificationsRepository();
  late Future<List<StaffNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchAll();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchAll());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: FutureBuilder<List<StaffNotification>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'حدث خطأ أثناء تحميل الإشعارات';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(children: const [
                SizedBox(height: 120),
                EmptyView(message: 'لا توجد إشعارات حاليًا', icon: Icons.notifications_none_outlined),
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _NotificationTile(item: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final StaffNotification item;
  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: item.isRead ? AppColors.chipBg : AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.notifications_outlined,
              size: 18, color: item.isRead ? AppColors.chipText : AppColors.primary),
        ),
        title: Text(item.title ?? 'إشعار',
            style: TextStyle(fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold, fontSize: 14)),
        subtitle: item.body != null
            ? Text(item.body!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5))
            : null,
        trailing: !item.isRead
            ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))
            : null,
      ),
    );
  }
}
