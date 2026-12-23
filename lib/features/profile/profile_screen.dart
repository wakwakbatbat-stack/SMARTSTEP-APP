import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_provider.dart';
import 'profile_repository.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _repository = ProfileRepository();
  bool _changingLanguage = false;

  Future<void> _changeLanguage(String code) async {
    setState(() => _changingLanguage = true);
    try {
      final updated = await _repository.updateLanguage(code);
      if (!mounted) return;
      context.read<AuthProvider>().updateUser(updated);
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : 'تعذّر تغيير اللغة';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _changingLanguage = false);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final passwordCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحساب نهائيًا'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هذا الإجراء نهائي ولا يمكن التراجع عنه. أدخل كلمة السر للتأكيد:'),
            const SizedBox(height: 12),
            TextField(
              controller: passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة السر'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف نهائي', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || passwordCtrl.text.isEmpty) return;
    try {
      await _repository.deleteAccount(password: passwordCtrl.text);
      if (!mounted) return;
      await context.read<AuthProvider>().logout();
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : 'تعذّر حذف الحساب — تأكد من كلمة السر';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('البروفايل')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.chipBg,
              backgroundImage: user.photoUrl != null ? CachedNetworkImageProvider(user.photoUrl!) : null,
              child: user.photoUrl == null
                  ? Text(
                      user.name.isNotEmpty ? user.name.substring(0, 1) : '?',
                      style: const TextStyle(fontSize: 28, color: AppColors.chipText, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(user.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(
            user.roleLabels.isNotEmpty ? user.roleLabels.join(' · ') : '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                if (user.phone != null) _ProfileRow(icon: Icons.phone_outlined, label: 'الهاتف', value: user.phone!),
                if (user.email != null) _ProfileRow(icon: Icons.email_outlined, label: 'البريد الإلكتروني', value: user.email!),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: AppColors.chipText),
                  title: const Text('تعديل البيانات الشخصية'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: AppColors.chipText),
                  title: const Text('تغيير كلمة السر'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined, color: AppColors.chipText),
                  title: const Text('لغة التطبيق'),
                  trailing: _changingLanguage
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : DropdownButton<String>(
                          value: user.preferredLanguage ?? 'ar',
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'ar', child: Text('العربية')),
                            DropdownMenuItem(value: 'en', child: Text('English')),
                          ],
                          onChanged: (v) {
                            if (v != null) _changeLanguage(v);
                          },
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _confirmDeleteAccount,
            child: const Text('حذف الحساب نهائيًا', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.chipText),
      title: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      subtitle: Text(value, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
    );
  }
}
