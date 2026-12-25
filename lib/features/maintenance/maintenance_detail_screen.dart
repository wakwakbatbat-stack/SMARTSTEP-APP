import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state_views.dart';
import '../../models/maintenance_request.dart';
import 'maintenance_repository.dart';

class MaintenanceDetailScreen extends StatefulWidget {
  final int id;
  const MaintenanceDetailScreen({super.key, required this.id});

  @override
  State<MaintenanceDetailScreen> createState() => _MaintenanceDetailScreenState();
}

class _MaintenanceDetailScreenState extends State<MaintenanceDetailScreen> {
  final _repository = MaintenanceRepository();
  late Future<MaintenanceRequest> _future;
  bool _updating = false;

  static const _availableStatuses = {
    'in_progress': 'جاري التنفيذ',
    'completed': 'مكتمل',
    'rejected': 'مرفوض',
  };

  @override
  void initState() {
    super.initState();
    _future = _repository.fetchDetail(widget.id);
  }

  Future<void> _changeStatus(String status) async {
    setState(() => _updating = true);
    try {
      await _repository.updateStatus(widget.id, status);
      if (!mounted) return;
      setState(() {
        _future = _repository.fetchDetail(widget.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث حالة الطلب'), backgroundColor: AppColors.success),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('طلب صيانة #${widget.id}')),
      body: FutureBuilder<MaintenanceRequest>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message =
                snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'تعذّر تحميل الطلب';
            return ErrorView(message: message, onRetry: () => setState(() => _future = _repository.fetchDetail(widget.id)));
          }

          final request = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoTile(label: 'الوحدة', value: request.unitNumber ?? '—'),
              _InfoTile(label: 'المبنى', value: request.buildingName ?? '—'),
              _InfoTile(label: 'التخصص', value: request.subSpecialty ?? '—'),
              _InfoTile(label: 'الفني المعيّن', value: request.technicianName ?? 'لم يُعيّن بعد'),
              _InfoTile(label: 'مقدّم الطلب', value: request.creatorName ?? '—'),
              _InfoTile(label: 'الحالة الحالية', value: request.statusLabel),
              if (request.description != null && request.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('الوصف', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(request.description!),
              ],
              const SizedBox(height: 24),
              const Text('تحديث الحالة', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableStatuses.entries.map((e) {
                  return OutlinedButton(
                    onPressed: _updating ? null : () => _changeStatus(e.key),
                    child: Text(e.value),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: AppColors.textMuted)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
