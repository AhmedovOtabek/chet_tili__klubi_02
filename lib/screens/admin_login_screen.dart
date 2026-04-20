import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _codeCtrl = TextEditingController();
  bool _obscure = true;
  bool _checking = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Admin kirish'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppTheme.primary,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Admin Panel',
                      style: AppTheme.headingLarge.copyWith(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    'Faqat boshqaruv uchun. Bu yerda klublar, darslar, foydalanuvchilar va statistikani o‘zgartirasiz.',
                    style: AppTheme.bodyMedium.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _codeCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Admin kodi',
                      hintText: 'Masalan: admin2024',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _checking ? null : _login,
                      child: _checking
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Admin panelga kirish'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Kod demo uchun ichki nazorat usuli hisoblanadi.',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() => _checking = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    if (code == 'admin2024') {
      context.read<AppProvider>().switchToAdmin();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/admin');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin kodi noto‘g‘ri'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }

    if (mounted) {
      setState(() => _checking = false);
    }
  }
}
