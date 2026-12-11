import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonListView(
      title: 'الإشعارات',
      endpoint: '/mobile/notifications',
      emptyMessage: 'لا توجد إشعارات حتى الآن',
    );
  }
}
