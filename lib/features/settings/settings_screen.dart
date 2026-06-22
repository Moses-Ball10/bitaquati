import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/periods_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              S.settings,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 24),
            // ── Appearance ──
            _buildSectionHeader(context, S.appearance, Icons.palette_outlined),
            const SizedBox(height: 8),
            _buildSettingCard(
              context,
              isDark: isDark,
              children: [
                ListTile(
                  leading: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: Text(isDark ? S.darkMode : S.lightMode),
                  subtitle: Text(
                    isDark ? 'الوضع الداكن مفعّل' : 'الوضع الفاتح مفعّل',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: Switch.adaptive(
                    value: isDark,
                    onChanged: (_) =>
                        ref.read(themeProvider.notifier).toggle(),
                    activeTrackColor: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // ── Account ──
            _buildSectionHeader(
                context, S.account, Icons.person_outline),
            const SizedBox(height: 8),
            _buildSettingCard(
              context,
              isDark: isDark,
              children: [
                authState.when(
                  loading: () => const ListTile(
                    leading: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text(S.loading),
                  ),
                  error: (e, _) => ListTile(
                    leading: const Icon(Icons.error_outline, color: Colors.red),
                    title: Text('${S.error}: $e'),
                  ),
                  data: (user) {
                    if (user == null) {
                      return ListTile(
                        leading: Icon(
                          Icons.login,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                        title: const Text(S.signInAnonymously),
                        subtitle: const Text('ادخل كزائر للبدء'),
                        onTap: () async {
                          await ref.read(authProvider).signInAnonymously();
                        },
                      );
                    }
                    return Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isDark
                                ? AppColors.primaryContainerDark
                                : AppColors.primaryContainer,
                            child: Icon(
                              user.isAnonymous
                                  ? Icons.person_outline
                                  : Icons.person,
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                            ),
                          ),
                          title: Text(user.isAnonymous
                              ? 'زائر'
                              : (user.email ?? 'مستخدم')),
                          subtitle: Text(
                            'ID: ${user.uid.substring(0, 8)}...',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.logout,
                              color: Colors.red.shade400),
                          title: Text(S.signOut,
                              style: TextStyle(color: Colors.red.shade400)),
                          onTap: () async {
                            await ref.read(authProvider).signOut();
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            // ── Data & Sync ──
            _buildSectionHeader(
                context, S.dataAndSync, Icons.cloud_sync_outlined),
            const SizedBox(height: 8),
            _buildSettingCard(
              context,
              isDark: isDark,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.file_download_outlined,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: const Text(S.exportData),
                  subtitle: const Text('تصدير جميع البطاقات كملف JSON'),
                  onTap: () => _exportData(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // ── About ──
            _buildSectionHeader(context, S.about, Icons.info_outline),
            const SizedBox(height: 8),
            _buildSettingCard(
              context,
              isDark: isDark,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.school_outlined,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: const Text(S.appName),
                  subtitle: const Text('${S.version} 1.0.0'),
                ),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.primaryLight : AppColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: isDark ? AppColors.primaryLight : AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardSurfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(children: children),
      ),
    );
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    try {
      final service = ref.read(firestoreServiceProvider);
      final data = await service.exportAllData();
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text(S.exportData),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: SingleChildScrollView(
                child: SelectableText(
                  jsonStr,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(S.close),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.error}: $e')),
        );
      }
    }
  }
}
