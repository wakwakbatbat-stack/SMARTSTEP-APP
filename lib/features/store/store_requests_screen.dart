import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

/// شاشة طلبات المخزن (عرض عام — راجع الملاحظة في core/widgets/json_views.dart).
class StoreRequestsScreen extends StatelessWidget {
  const StoreRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonListView(
      title: 'طلبات المخزن',
      endpoint: '/mobile/store/requests',
      emptyMessage: 'لا توجد طلبات مخزن حاليًا',
    );
  }
}
