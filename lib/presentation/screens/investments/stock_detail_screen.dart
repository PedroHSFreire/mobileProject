import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';
import 'package:financeapp/data/repositories/auth_repository.dart';
import 'package:financeapp/data/repositories/investments_repository.dart';
import 'package:financeapp/presentation/widgets/loading_button.dart';

class StockDetailScreen extends ConsumerStatefulWidget {
  final String symbol;
  const StockDetailScreen({super.key, required this.symbol});

  @override
  ConsumerState<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends ConsumerState<StockDetailScreen> {
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _buying = false;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockAsync = ref.watch(stockQuoteProvider(widget.symbol));
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.symbol),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => context.pop())),
      body: stockAsync.when(
        data: (stock) => stock == null
            ? const Center(child: Text('Ação não encontrada'))
            : _DetailContent(
                stock: stock,
                currency: currency,
                onBuy: () => _showBuySheet(stock, currency)),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
      ),
    );
  }

  void _showBuySheet(StockModel stock, NumberFormat fmt) {
    _priceCtrl.text = stock.currentPrice.toStringAsFixed(2);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Adicionar à carteira',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(stock.symbol),
              const SizedBox(height: 24),
              TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantidade')),
              const SizedBox(height: 16),
              TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Preço médio (R\$)')),
              const SizedBox(height: 28),
              StatefulBuilder(
                  builder: (ctx, setLocal) => LoadingButton(
                        onPressed: () async {
                          final user =
                              await ref.read(currentUserProvider.future);
                          if (user == null) return;
                          final qty = double.tryParse(_qtyCtrl.text) ?? 0;
                          final price = double.tryParse(_priceCtrl.text) ?? 0;
                          if (qty <= 0 || price <= 0) return;
                          setLocal(() => _buying = true);
                          try {
                            await ref
                                .read(investmentsRepositoryProvider)
                                .addInvestment(
                                    userId: user.id,
                                    symbol: stock.symbol,
                                    name: stock.name,
                                    quantity: qty,
                                    price: price,
                                    purchaseDate: DateTime.now());
                            ref.invalidate(portfolioProvider(user.id));
                            // ignore: use_build_context_synchronously
                            if (context.mounted) Navigator.pop(context);
                          } finally {
                            setLocal(() => _buying = false);
                          }
                        },
                        isLoading: _buying,
                        child: const Text('Adicionar'),
                      )),
            ]),
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  final StockModel stock;
  final NumberFormat currency;
  final VoidCallback onBuy;
  const _DetailContent(
      {required this.stock, required this.currency, required this.onBuy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(currency.format(stock.currentPrice),
                    style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(width: 14),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                        color: (stock.isPositive
                                ? (isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight)
                                : AppTheme.errorDark)
                            .withAlpha(40),
                        borderRadius: BorderRadius.circular(30)),
                    child: Text(
                        '${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                            color: stock.isPositive
                                ? (isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight)
                                : AppTheme.errorDark,
                            fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 28),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: ref
                    .read(investmentsRepositoryProvider)
                    .getHistoricalData(stock.symbol),
                builder: (_, snap) {
                  if (!snap.hasData) {
                    return Container(
                        height: 220,
                        decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(28)),
                        child:
                            const Center(child: CircularProgressIndicator()));
                  }
                  final spots = snap.data!
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(),
                          (e.value['close'] as num).toDouble()))
                      .toList();
                  final minY =
                      spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
                  final maxY =
                      spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
                  return Container(
                      height: 220,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(28)),
                      child: LineChart(LineChartData(
                        minY: minY * 0.98,
                        maxY: maxY * 1.02,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: stock.isPositive
                                  ? (isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight)
                                  : AppTheme.errorDark,
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                  show: true,
                                  color: (stock.isPositive
                                          ? (isDark
                                              ? AppTheme.primaryDark
                                              : AppTheme.primaryLight)
                                          : AppTheme.errorDark)
                                      .withAlpha(40)))
                        ],
                      )));
                },
              ),
              const SizedBox(height: 28),
              const Text('Detalhes',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
              const SizedBox(height: 16),
              GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  children: [
                    _StatTile(
                        label: 'Abertura',
                        value: currency.format(stock.openPrice ?? 0)),
                    _StatTile(
                        label: 'Máxima',
                        value: currency.format(stock.highPrice ?? 0)),
                    _StatTile(
                        label: 'Mínima',
                        value: currency.format(stock.lowPrice ?? 0)),
                    _StatTile(
                        label: 'Volume',
                        value: _formatVolume(stock.volume ?? 0)),
                  ]),
            ]),
          ),
        ),
        Padding(
            padding: const EdgeInsets.all(24),
            child: ElevatedButton.icon(
                onPressed: onBuy,
                icon: const Icon(Iconsax.add_circle),
                label: const Text('Adicionar à carteira'),
                style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40))))),
      ],
    );
  }

  String _formatVolume(double v) {
    if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(1)}B';
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _StatTile extends StatelessWidget {
  final String label, value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
            ]),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600))
            ]));
  }
}
