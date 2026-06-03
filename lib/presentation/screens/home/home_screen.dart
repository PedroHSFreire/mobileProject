import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';
import 'package:financeapp/data/repositories/auth_repository.dart';
import 'package:financeapp/data/repositories/transactions_repository.dart';
import 'package:financeapp/presentation/widgets/transaction_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentUserProvider);
          ref.invalidate(monthlySummaryProvider);
          ref.invalidate(recentTransactionsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              userAsync.when(
                data: (user) => _Header(user: user),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              userAsync.when(
                data: (user) => _BalanceSection(userId: user?.id ?? ''),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const _QuickActionsRow(),
              userAsync.when(
                data: (user) => _MonthlyChartSection(userId: user?.id ?? ''),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              userAsync.when(
                data: (user) =>
                    _CategoryBreakdownSection(userId: user?.id ?? ''),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const _RecentTransactionsHeader(),
              userAsync.when(
                data: (user) => _RecentTransactionsList(userId: user?.id ?? ''),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final UserModel? user;
  const _Header({this.user});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia';
    if (hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_getGreeting()},',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(user?.name.split(' ').first ?? 'Usuário',
                    style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
          ),
          CircleAvatar(
            radius: 32,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppTheme.primaryDark.withAlpha(40)
                : AppTheme.primaryLight.withAlpha(40),
            child: Text(
              user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.primaryDark
                    : AppTheme.primaryLight,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ).animate().fadeIn().slideY(begin: -0.1),
    );
  }
}

class _BalanceSection extends ConsumerWidget {
  final String userId;
  const _BalanceSection({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider(userId));
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Padding(
      padding: const EdgeInsets.all(24),
      child: summaryAsync.when(
        data: (summary) =>
            _BalanceCard(summary: summary, currencyFormat: currency),
        loading: () => const SizedBox(),
        error: (_, __) => const _BalanceCard.empty(currencyFormat: null),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final BudgetSummaryModel? summary;
  final NumberFormat? currencyFormat;
  const _BalanceCard({this.summary, this.currencyFormat});
  const _BalanceCard.empty({this.currencyFormat}) : summary = null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryDark,
              AppTheme.secondaryDark,
              AppTheme.accentDark
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryLight,
              AppTheme.secondaryLight,
              AppTheme.accentLight
            ],
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                .withAlpha(60),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saldo disponível',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            summary != null
                ? currencyFormat!.format(summary!.balance)
                : 'R\$ 0,00',
            style: const TextStyle(
                color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _BalanceItem(
                  icon: Iconsax.arrow_down,
                  label: 'Receitas',
                  amount: summary?.totalIncome ?? 0,
                  currencyFormat: currencyFormat,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _BalanceItem(
                  icon: Iconsax.arrow_up,
                  label: 'Despesas',
                  amount: summary?.totalExpenses ?? 0,
                  currencyFormat: currencyFormat,
                  isExpense: true,
                ),
              ),
            ],
          ),
          if (summary != null && summary!.totalIncome > 0) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (summary!.totalExpenses / summary!.totalIncome)
                    .clamp(0.0, 1.0),
                backgroundColor: Colors.white30,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${summary!.savingsRate.toStringAsFixed(1)}% de economia',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final double amount;
  final NumberFormat? currencyFormat;
  final bool isExpense;
  const _BalanceItem({
    required this.icon,
    required this.label,
    required this.amount,
    this.currencyFormat,
    this.isExpense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 22),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(
              currencyFormat != null ? currencyFormat!.format(amount) : 'R\$ 0',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          const Expanded(
            child: _QuickAction(
              icon: Iconsax.add_circle,
              label: 'Nova',
              color: AppTheme.primaryDark,
              route: '/transactions/add',
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: _QuickAction(
              icon: Iconsax.chart_2,
              label: 'Investir',
              color: AppTheme.secondaryDark,
              route: '/investments',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _QuickAction(
              icon: Iconsax.calculator,
              label: 'Calcular',
              color: AppTheme.accentDark,
              onTap: () => _showCalculator(context),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: _QuickAction(
              icon: Iconsax.profile_circle,
              label: 'Perfil',
              color: Colors.grey,
              route: '/profile',
            ),
          ),
        ],
      ),
    );
  }

  void _showCalculator(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => const _FinancialCalculatorSheet(),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String? route;
  final VoidCallback? onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    this.route,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? (route != null ? () => context.go(route!) : null),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _MonthlyChartSection extends ConsumerWidget {
  final String userId;
  const _MonthlyChartSection({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final evolutionAsync = ref.watch(FutureProvider((_) => ref
        .read(transactionsRepositoryProvider)
        .getMonthlyEvolution(userId, months: 6)));
    return Padding(
      padding: const EdgeInsets.all(24),
      child: evolutionAsync.when(
        data: (evolution) => _MonthlyChart(data: evolution),
        loading: () => const SizedBox(),
        error: (_, __) => const SizedBox(),
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  final Map<String, List<double>> data;
  const _MonthlyChart({required this.data});

  List<String> _getLastMonths(int count) {
    final now = DateTime.now();
    final months = <String>[];
    for (int i = count - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i);
      months.add(DateFormat.MMM('pt_BR').format(date));
    }
    return months;
  }

  double _maxY(List<double> values) =>
      values.isEmpty ? 5000 : values.reduce((a, b) => a > b ? a : b) * 1.2;

  @override
  Widget build(BuildContext context) {
    final incomes = data['income'] ?? [];
    final expenses = data['expenses'] ?? [];
    final months = _getLastMonths(6);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Evolução mensal',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                maxY: _maxY([...incomes, ...expenses]),
                barGroups: List.generate(
                    months.length,
                    (i) => BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: incomes[i],
                              color: isDark
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryLight,
                              width: 14,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            BarChartRodData(
                              toY: expenses[i],
                              color: isDark
                                  ? AppTheme.errorDark
                                  : AppTheme.errorLight,
                              width: 14,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        )),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(months[v.toInt()],
                          style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownSection extends ConsumerWidget {
  final String userId;
  const _CategoryBreakdownSection({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider(userId));
    return Padding(
      padding: const EdgeInsets.all(24),
      child: summaryAsync.when(
        data: (summary) {
          if (summary.expensesByCategory.isEmpty) return const SizedBox();
          return _CategoryBreakdown(summary: summary);
        },
        loading: () => const SizedBox(),
        error: (_, __) => const SizedBox(),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  final BudgetSummaryModel summary;
  const _CategoryBreakdown({required this.summary});

  @override
  Widget build(BuildContext context) {
    final sorted = summary.expensesByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(4).toList();
    final colors = [
      AppTheme.primaryDark,
      AppTheme.secondaryDark,
      AppTheme.accentDark,
      Colors.grey
    ];
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gastos por categoria',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 16),
          ...top.asMap().entries.map((e) {
            final pct = summary.totalExpenses > 0
                ? e.value.value / summary.totalExpenses
                : 0.0;
            final color = isDark ? colors[e.key] : colors[e.key].withAlpha(200);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.value.key, style: const TextStyle(fontSize: 14)),
                      Text(currency.format(e.value.value),
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: color.withAlpha(40),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RecentTransactionsHeader extends StatelessWidget {
  const _RecentTransactionsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Transações recentes',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
          TextButton(
              onPressed: () => context.go('/transactions'),
              child: const Text('Ver tudo')),
        ],
      ),
    );
  }
}

class _RecentTransactionsList extends ConsumerWidget {
  final String userId;
  const _RecentTransactionsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(recentTransactionsProvider(userId));
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return recentAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(48),
            child: Center(
                child: Text('Nenhuma transação recente',
                    style: TextStyle(color: Colors.grey))),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: transactions.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TransactionTile(
                transaction: transactions[i], currencyFormat: currency),
          ),
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }
}

class _FinancialCalculatorSheet extends StatefulWidget {
  const _FinancialCalculatorSheet();

  @override
  State<_FinancialCalculatorSheet> createState() =>
      _FinancialCalculatorSheetState();
}

class _FinancialCalculatorSheetState extends State<_FinancialCalculatorSheet> {
  final _principalCtrl = TextEditingController(text: '10000');
  final _rateCtrl = TextEditingController(text: '12');
  final _periodCtrl = TextEditingController(text: '12');
  double? _result;

  void _calculate() {
    final p = double.tryParse(_principalCtrl.text) ?? 0;
    final r = (double.tryParse(_rateCtrl.text) ?? 0) / 100;
    final n = int.tryParse(_periodCtrl.text) ?? 0;
    double result = p;
    for (int i = 0; i < n; i++) {
      result *= (1 + r / 12);
    }
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Juros compostos',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _principalCtrl,
            decoration:
                const InputDecoration(labelText: 'Capital inicial (R\$)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _rateCtrl,
            decoration: const InputDecoration(labelText: 'Taxa anual (%)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _periodCtrl,
            decoration: const InputDecoration(labelText: 'Período (meses)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _calculate, child: const Text('Calcular')),
          if (_result != null) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                    .withAlpha(30),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  const Text('Montante final',
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  Text(
                    format.format(_result!),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                        ),
                  ),
                  Text(
                    'Lucro: ${format.format(_result! - (double.tryParse(_principalCtrl.text) ?? 0))}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
