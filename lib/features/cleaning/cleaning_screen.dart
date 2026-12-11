import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

class CleaningScreen extends StatelessWidget {
  const CleaningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonListView(
      title: 'لوحة النظافة',
      endpoint: '/cleaning/units',
      emptyMessage: 'لا توجد وحدات بانتظار النظافة حاليًا',
    );
  }
}
