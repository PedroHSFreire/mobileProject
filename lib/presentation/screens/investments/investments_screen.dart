import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';
import 'package:financeapp/data/repositories/auth_repository.dart';
import 'package:financeapp/data/repositories/investments_repository.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final popular = ref.watch(popularBrazilianStocksProvider);
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Investimentos'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
          labelColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
          tabs: const [Tab(text: 'Mercado'), Tab(text: 'Carteira')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MarketTab(
            searchCtrl: _searchCtrl,
            search: _search,
            onSearchChanged: (v) => setState(() => _search = v),
            popularStocks: popular,
          ),
          userAsync.when(
            data: (user) => user != null
                ? _PortfolioTab(userId: user.id, currency: currency)
                : const Center(child: Text('Faça login')),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erro: $e')),
          ),
        ],
      ),
    );
  }
}

class _MarketTab extends ConsumerWidget {
  final TextEditingController searchCtrl;
  final String search;
  final ValueChanged<String> onSearchChanged;
  final List<String> popularStocks;

  const _MarketTab({
    required this.searchCtrl,
    required this.search,
    required this.onSearchChanged,
    required this.popularStocks,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchCtrl,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar ação (PETR4, AAPL...)',
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchCtrl.clear();
                          onSearchChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _MarketSummaryStrip()), // const removido
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              search.isEmpty ? 'Ações em destaque' : 'Resultado',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final symbol = search.isEmpty
                  ? popularStocks[i]
                  : search.trim().toUpperCase();
              if (search.isNotEmpty && i > 0) return null;
              final stockAsync = ref.watch(stockQuoteProvider(symbol));
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: stockAsync.when(
                  data: (stock) => stock != null
                      ? _StockCard(stock: stock, currency: currency)
                          .animate()
                          .fadeIn(delay: Duration(milliseconds: i * 50))
                      : const SizedBox(),
                  loading: () => _StockCardSkeleton(), // const removido
                  error: (_, __) => const SizedBox(),
                ),
              );
            },
            childCount: search.isEmpty ? popularStocks.length : 1,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}

class _MarketSummaryStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final indices = [
      ('IBOVESPA', '128.450', '+1.24%', true),
      ('S&P 500', '5.204', '+0.87%', true),
      ('USD/BRL', '4.98', '-0.32%', false),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: indices.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final (name, value, change, up) = indices[i];
          return Container(
            width: 140,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 6,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(value,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      change,
                      style: TextStyle(
                        color: up
                            ? (isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight)
                            : AppTheme.errorDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  final StockModel stock;
  final NumberFormat currency;
  const _StockCard({required this.stock, required this.currency});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => context.go('/investments/${stock.symbol}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: (stock.isPositive
                        ? (isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight)
                        : AppTheme.errorDark)
                    .withAlpha(40),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  stock.symbol.substring(0, stock.symbol.length.clamp(0, 2)),
                  style: TextStyle(
                    color: stock.isPositive
                        ? (isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight)
                        : AppTheme.errorDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stock.symbol,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(stock.name,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(currency.format(stock.currentPrice),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (stock.isPositive
                            ? (isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight)
                            : AppTheme.errorDark)
                        .withAlpha(40),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: stock.isPositive
                          ? (isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight)
                          : AppTheme.errorDark,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StockCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
      ),
    );
  }
}

class _PortfolioTab extends ConsumerWidget {
  final String userId;
  final NumberFormat currency;
  const _PortfolioTab({required this.userId, required this.currency});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioProvider(userId));
    return portfolioAsync.when(
      data: (investments) {
        if (investments.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.chart_fail, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('Carteira vazia',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                Text('Adicione seus primeiros investimentos'),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: investments.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _PortfolioSummary(
                  investments: investments, currency: currency);
            }
            final inv = investments[i - 1];
            final stockAsync = ref.watch(stockQuoteProvider(inv.symbol));
            return stockAsync.when(
              data: (stock) {
                final price = stock?.currentPrice ?? inv.averagePrice;
                final pl = inv.profitLoss(price);
                final plPct = inv.profitLossPercent(price);
                final isPos = pl >= 0;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 6,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(inv.symbol,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            Text('${inv.quantity.toStringAsFixed(0)} ações',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(currency.format(inv.currentValue(price)),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            '${isPos ? '+' : ''}${currency.format(pl)} (${plPct.toStringAsFixed(2)}%)',
                            style: TextStyle(
                                color: isPos
                                    ? AppTheme.primaryDark
                                    : AppTheme.errorDark,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: i * 50));
              },
              loading: () => const SizedBox(height: 80),
              error: (_, __) => const SizedBox(),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro: $e')),
    );
  }
}

class _PortfolioSummary extends StatelessWidget {
  final List<UserInvestmentModel> investments;
  final NumberFormat currency;
  const _PortfolioSummary({required this.investments, required this.currency});

  @override
  Widget build(BuildContext context) {
    final total =
        investments.fold<double>(0, (s, inv) => s + inv.totalInvested);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
              color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                  .withAlpha(50),
              blurRadius: 16,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total investido',
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(currency.format(total),
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 8),
          Text('${investments.length} ativo(s)',
              style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
