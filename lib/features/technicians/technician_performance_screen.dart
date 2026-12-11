import 'package:flutter/material.dart';
import '../../core/widgets/json_views.dart';

/// أداء الفني: الفني نفسه بيشوف أداءه (id=me)، والمشرف يقدر يبني شاشة اختيار فني
/// ويمرر رقمه بدل "me" (التفاصيل جاهزة في GenericRepository.fetchObject).
class TechnicianPerformanceScreen extends StatelessWidget {
  const TechnicianPerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JsonDetailView(
      title: 'أداء الفني',
      endpoint: '/mobile/technicians/me/performance',
    );
  }
}
