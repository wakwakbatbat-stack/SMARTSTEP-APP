import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

/// "عهدتي" النقدية — كل موظف بيشوف بيانات عهدته هو بس (GET /mobile/petty-cash/me).
class PettyCashScreen extends StatelessWidget {
  const PettyCashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonDetailView(
      title: 'العهدة النقدية',
      endpoint: '/mobile/petty-cash/me',
    );
  }
}
