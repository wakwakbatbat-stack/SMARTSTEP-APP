import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/maintenance_request.dart';
import '../auth/auth_provider.dart';
import 'maintenance_repository.dart';

/// شاشة طلبات الصيانة: المحتوى بيتغيّر حسب دور المستخدم —
/// مشرف الصيانة يشوف تبويب "الكل" + "أوردراتي"، والفني يشوف "أوردراتي" بس.
class MaintenanceListScreen extends StatefulWidget {
  const MaintenanceListScreen({super.key});

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen>
    with SingleTickerProviderStateMixin {
  final _repository = MaintenanceRepository();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user!;
    final tabs = <String>[];
    if (user.isSuperAdmin || user.canSuperviseMaintenance) tabs.add('all');
    if (user.isTechnician) tabs.add('technician');
    tabs.add('mine');
    _tabs = tabs;
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  late final List<String> _tabs;

  String _tabTitle(String key) => switch (key) {
        'all' => 'كل الطلبات',
        'technician' => 'أوردراتي (فني)',
        'mine' => 'طلباتي',
        _ => key,
      };

  Future<List<MaintenanceRequest>> _loadForTab(String key) => switch (key) {
        'all' => _repository.fetchSupervisorIndex(),
        'technician' => _repository.fetchTechnicianRequests(),
        _ => _repository.fetchMine(),
      };

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبات الصيانة'),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: _tabTitle(t))).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((t) => _MaintenanceTab(loader: () => _loadForTab(t))).toList(),
      ),
    );
  }
}

class _MaintenanceTab extends StatefulWidget {
  final Future<List<MaintenanceRequest>> Function() loader;
  const _MaintenanceTab({required this.loader});

  @override
  State<_MaintenanceTab> createState() => _MaintenanceTabState();
}

class _MaintenanceTabState extends State<_MaintenanceTab> with AutomaticKeepAliveClientMixin {
  late Future<List<MaintenanceRequest>> _future;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  Future<void> _refresh() async {
    setState(() => _future = widget.loader());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<MaintenanceRequest>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
        if (snapshot.hasError) {
          final message = snapshot.error is ApiException
              ? (snapshot.error as ApiException).message
              : 'حدث خطأ أثناء تحميل الطلبات';
          return ErrorView(message: message, onRetry: _refresh);
        }
        final requests = snapshot.data ?? [];
        if (requests.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              children: const [
                SizedBox(height: 120),
                EmptyView(message: 'لا توجد طلبات صيانة حاليًا', icon: Icons.build_outlined),
              ],
            ),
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
    );
  }
}

class _RequestCard extends StatelessWidget {
  final MaintenanceRequest request;
  const _RequestCard({required this.request});

  Color get _statusColor => switch (request.status) {
        'completed' => AppColors.success,
        'in_progress' => AppColors.primary,
        'rejected' => AppColors.danger,
        _ => AppColors.warning,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/maintenance/${request.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      request.unitNumber != null ? 'وحدة ${request.unitNumber}' : 'طلب #${request.id}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      request.statusLabel,
                      style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (request.buildingName != null) ...[
                const SizedBox(height: 4),
                Text(request.buildingName!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
              if (request.description != null && request.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  request.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
