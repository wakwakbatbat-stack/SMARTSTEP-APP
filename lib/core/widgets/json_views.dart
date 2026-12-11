import 'package:flutter/material.dart';
import '../network/api_client.dart';
import '../network/generic_repository.dart';
import '../theme/app_theme.dart';
import 'async_state_views.dart';

/// يحوّل مفتاح JSON (زي created_at) لعنوان مقروء بسيط (Created at).
/// ده عرض مؤقت عام — استبدله بترجمة عربية حقيقية لكل حقل لما تثبّت شاشة الموديول.
String _humanizeKey(String key) => key.replaceAll('_', ' ');

bool _isDisplayable(dynamic value) => value is! Map && value is! List;

/// شاشة عامة بتعرض أي قائمة JSON في كروت — مفيدة للموديولات اللي لسه محتاجة
/// تأكيد شكل الحقول من استجابة فعلية قبل ما تتصمملها شاشة مخصصة ومنسقة.
class JsonListView extends StatefulWidget {
  final String title;
  final String endpoint;
  final String emptyMessage;
  final String Function(Map<String, dynamic> item)? titleBuilder;

  const JsonListView({
    super.key,
    required this.title,
    required this.endpoint,
    this.emptyMessage = 'لا توجد بيانات حاليًا',
    this.titleBuilder,
  });

  @override
  State<JsonListView> createState() => _JsonListViewState();
}

class _JsonListViewState extends State<JsonListView> {
  final _repo = GenericRepository();
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.fetchList(widget.endpoint);
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.fetchList(widget.endpoint));
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message =
                snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'تعذّر تحميل البيانات';
            return ErrorView(message: message, onRetry: _refresh);
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(children: [const SizedBox(height: 120), EmptyView(message: widget.emptyMessage)]),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _JsonCard(item: items[index], titleBuilder: widget.titleBuilder),
            ),
          );
        },
      ),
    );
  }
}

class _JsonCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String Function(Map<String, dynamic> item)? titleBuilder;
  const _JsonCard({required this.item, this.titleBuilder});

  @override
  Widget build(BuildContext context) {
    final entries = item.entries.where((e) => _isDisplayable(e.value) && e.key != 'id').toList();
    final heading = titleBuilder != null
        ? titleBuilder!(item)
        : (item['status']?.toString() ?? item['name']?.toString() ?? '#${item['id']}');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),
            ...entries.take(6).map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${_humanizeKey(e.key)}: ', style: const TextStyle(color: AppColors.textMuted)),
                          TextSpan(text: '${e.value}'),
                        ],
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// شاشة عامة لعرض كائن JSON واحد (مثل بيانات "عهدتي") كجدول عناصر.
class JsonDetailView extends StatefulWidget {
  final String title;
  final String endpoint;

  const JsonDetailView({super.key, required this.title, required this.endpoint});

  @override
  State<JsonDetailView> createState() => _JsonDetailViewState();
}

class _JsonDetailViewState extends State<JsonDetailView> {
  final _repo = GenericRepository();
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.fetchObject(widget.endpoint);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) {
            final message =
                snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'تعذّر تحميل البيانات';
            return ErrorView(
              message: message,
              onRetry: () => setState(() => _future = _repo.fetchObject(widget.endpoint)),
            );
          }
          final data = snapshot.data!;
          final entries = data.entries.where((e) => _isDisplayable(e.value)).toList();
          if (entries.isEmpty) {
            return const EmptyView(message: 'لا توجد بيانات لعرضها');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 20),
            itemBuilder: (context, index) {
              final e = entries[index];
              return Row(
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(_humanizeKey(e.key), style: const TextStyle(color: AppColors.textMuted)),
                  ),
                  Expanded(
                    child: Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
