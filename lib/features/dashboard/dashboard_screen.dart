import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_provider.dart';
import '../../models/staff_user.dart';

class _Module {
  final String title;
  final IconData icon;
  final Color color;
  final String route;
  final bool Function(StaffUser user) visibleFor;

  const _Module({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
    required this.visibleFor,
  });
}

final _modules = <_Module>[
  _Module(
    title: 'طلبات الصيانة',
    icon: Icons.build_outlined,
    color: AppColors.primary,
    route: '/maintenance',
    visibleFor: (u) => u.isSuperAdmin ||
        u.isTechnician ||
        u.canSuperviseMaintenance ||
        u.hasAnyOf(const ['view maintenance requests', 'create maintenance requests', 'edit maintenance requests']),
  ),
  _Module(
    title: 'المخزن',
    icon: Icons.inventory_2_outlined,
    color: const Color(0xFF7C3AED),
    route: '/store-requests',
    visibleFor: (u) => u.hasAnyOf(const [
          'view store',
          'manage stores',
          'manage store items',
          'manage store requests',
          'request store materials',
          'receive store stock',
          'return store stock',
        ]),
  ),
  _Module(
    title: 'العهدة النقدية',
    icon: Icons.payments_outlined,
    color: AppColors.success,
    route: '/petty-cash',
    // كل موظف عنده نسخة "عهدتي" حتى لو ملوش صلاحيات إدارية — دايمًا ظاهرة للموظف.
    visibleFor: (u) => true,
  ),
  _Module(
    title: 'الإخلاءات',
    icon: Icons.door_back_door_outlined,
    color: AppColors.warning,
    route: '/evacuations',
    visibleFor: (u) => u.hasAnyOf(const [
          'view evacuations',
          'create evacuations',
          'assign evacuation',
          'update evacuation date',
          'submit inspection',
        ]),
  ),
  _Module(
    title: 'لوحة النظافة',
    icon: Icons.cleaning_services_outlined,
    color: const Color(0xFF0EA5E9),
    route: '/cleaning',
    visibleFor: (u) => u.can('view cleaning dashboard'),
  ),
  _Module(
    title: 'أداء الفنيين',
    icon: Icons.insights_outlined,
    color: const Color(0xFFEA580C),
    route: '/technician-performance',
    // isTechnician وcanSuperviseMaintenance جايين من Gate في السيرفر (abilities)
    // مش من قائمة الصلاحيات نفسها، فمابيتفحصوش تلقائي من خلال can()/hasAnyOf() —
    // لازم نضيف isSuperAdmin هنا صراحة عشان السوبر أدمن يشوف القسم ده برضه.
    visibleFor: (u) => u.isSuperAdmin || u.isTechnician || u.canSuperviseMaintenance,
  ),
];

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final visibleModules = _modules.where((m) => m.visibleFor(user)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الرئيسية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أهلاً، ${user.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                user.roleLabels.isNotEmpty ? user.roleLabels.join(' · ') : 'موظف',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              if (visibleModules.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'لا توجد أقسام متاحة لحسابك حاليًا.\nتواصل مع مدير النظام لو ده غير متوقع.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: visibleModules.length,
                    itemBuilder: (context, index) {
                      final module = visibleModules[index];
                      return _ModuleCard(module: module);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final _Module module;
  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: softShadow(),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push(module.route),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.chipBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(module.icon, color: AppColors.chipText, size: 24),
                ),
                const SizedBox(height: 12),
                Text(module.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
