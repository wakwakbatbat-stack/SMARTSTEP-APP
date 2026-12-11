import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

class EvacuationsScreen extends StatelessWidget {
  const EvacuationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonListView(
      title: 'الإخلاءات',
      endpoint: '/mobile/evacuations',
      emptyMessage: 'لا توجد طلبات إخلاء حاليًا',
    );
  }
}
