import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';
import 'package:financeapp/data/repositories/auth_repository.dart';
import 'package:financeapp/presentation/widgets/loading_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: userAsync.when(
        data: (user) => user == null
            ? _ErrorMessage(onRetry: () => ref.invalidate(currentUserProvider))
            : _ProfileContent(user: user, themeMode: themeMode),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            _ErrorMessage(onRetry: () => ref.invalidate(currentUserProvider)),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorMessage({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.warning_2, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Erro ao carregar perfil'),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: onRetry, child: const Text('Tentar novamente')),
        ],
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  final UserModel user;
  final ThemeMode themeMode;
  const _ProfileContent({required this.user, required this.themeMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 56,
            backgroundColor:
                (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                    .withAlpha(40),
            child: Text(
              user.name[0].toUpperCase(),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 40),
          const _SectionTitle('Configurações'),
          _SettingsTile(
            icon: Iconsax.moon,
            title: 'Tema escuro',
            trailing: Switch(
              value: themeMode == ThemeMode.dark,
              onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              activeThumbColor:
                  isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            ),
          ),
          _SettingsTile(
            icon: Iconsax.user_edit,
            title: 'Editar perfil',
            onTap: () => _editProfile(context, ref),
          ),
          _SettingsTile(
            icon: Iconsax.wallet,
            title: 'Orçamento mensal',
            onTap: () => _budgetConfig(context, ref),
          ),
          const SizedBox(height: 28),
          const _SectionTitle('Sobre'),
          const _SettingsTile(
            icon: Iconsax.info_circle,
            title: 'Versão',
            trailing: Text('1.0.0'),
          ),
          _SettingsTile(
            icon: Iconsax.shield_tick,
            title: 'Privacidade',
            onTap: () {},
          ),
          const SizedBox(height: 28),
          _SettingsTile(
            icon: Iconsax.logout,
            title: 'Sair',
            titleColor: AppTheme.errorDark,
            iconColor: AppTheme.errorDark,
            onTap: () => _logout(context, ref),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController(text: user.name);
    final incomeCtrl =
        TextEditingController(text: user.monthlyIncome.toStringAsFixed(0));
    bool loading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Editar perfil',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: incomeCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Renda mensal (R\$)'),
              ),
              const SizedBox(height: 28),
              LoadingButton(
                onPressed: () async {
                  setLocal(() => loading = true);
                  await ref.read(authRepositoryProvider).updateProfile(
                        user.copyWith(
                          name: nameCtrl.text.trim(),
                          monthlyIncome: double.tryParse(incomeCtrl.text) ?? 0,
                        ),
                      );
                  ref.invalidate(currentUserProvider);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                isLoading: loading,
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _budgetConfig(BuildContext context, WidgetRef ref) {
    final budgetCtrl =
        TextEditingController(text: user.monthlyBudget.toStringAsFixed(0));
    bool loading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Orçamento mensal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('Defina o limite de gastos mensais',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              TextField(
                controller: budgetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              ),
              const SizedBox(height: 28),
              LoadingButton(
                onPressed: () async {
                  setLocal(() => loading = true);
                  await ref.read(authRepositoryProvider).updateProfile(
                        user.copyWith(
                            monthlyBudget:
                                double.tryParse(budgetCtrl.text) ?? 0),
                      );
                  ref.invalidate(currentUserProvider);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                isLoading: loading,
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: const Text('Sair'),
        content: const Text('Tem certeza?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/auth/login');
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorDark),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.w500, fontSize: 14, color: Colors.grey)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final Color? iconColor;
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 4,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: iconColor ??
              (Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.primaryDark
                  : AppTheme.primaryLight),
        ),
        title: Text(title, style: TextStyle(color: titleColor)),
        trailing: trailing ??
            (onTap != null ? const Icon(Icons.chevron_right) : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
    );
  }
}
