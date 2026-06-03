import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:financeapp/core/constants/app_constants.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';
import 'package:financeapp/data/repositories/auth_repository.dart';
import 'package:financeapp/data/repositories/transactions_repository.dart';
import 'package:financeapp/presentation/widgets/loading_button.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String _category = AppConstants.transactionCategories.first;
  DateTime _date = DateTime.now();
  bool _recurring = false;
  bool _loading = false;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Alimentação',
      'icon': Iconsax.coffee,
      'color': const Color(0xFFEF4444)
    },
    {
      'name': 'Transporte',
      'icon': Iconsax.car,
      'color': const Color(0xFF3B82F6)
    },
    {'name': 'Moradia', 'icon': Iconsax.home, 'color': const Color(0xFF8B5CF6)},
    {'name': 'Saúde', 'icon': Iconsax.health, 'color': const Color(0xFF10B981)},
    {
      'name': 'Educação',
      'icon': Iconsax.book,
      'color': const Color(0xFFF59E0B)
    },
    {'name': 'Lazer', 'icon': Iconsax.game, 'color': const Color(0xFF06B6D4)},
    {'name': 'Roupas', 'icon': Iconsax.bag, 'color': const Color(0xFFEC4899)},
    {
      'name': 'Tecnologia',
      'icon': Iconsax.cpu,
      'color': const Color(0xFF6366F1)
    },
    {
      'name': 'Investimentos',
      'icon': Iconsax.chart_2,
      'color': AppTheme.primaryDark
    },
    {
      'name': 'Salário',
      'icon': Iconsax.dollar_circle,
      'color': AppTheme.primaryDark
    },
    {
      'name': 'Freelance',
      'icon': Iconsax.briefcase,
      'color': AppTheme.secondaryDark
    },
    {'name': 'Outros', 'icon': Iconsax.more_circle, 'color': Colors.grey},
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = await ref.read(currentUserProvider.future);
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(transactionsRepositoryProvider).addTransaction(
            userId: user.id,
            title: _titleCtrl.text.trim(),
            amount: double.parse(_amountCtrl.text.replaceAll(',', '.')),
            type: _type,
            category: _category,
            description:
                _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
            date: _date,
            isRecurring: _recurring,
          );
      ref.invalidate(transactionsProvider(user.id));
      ref.invalidate(monthlySummaryProvider(user.id));
      ref.invalidate(recentTransactionsProvider(user.id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transação adicionada!')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Erro: $e'), backgroundColor: AppTheme.errorDark));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Nova transação'),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => context.pop())),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: TransactionType.values.map((type) {
                    final selected = _type == type;
                    final isIncome = type == TransactionType.income;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = type),
                        child: AnimatedContainer(
                          duration: 200.ms,
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isIncome
                                    ? AppTheme.primaryDark
                                    : AppTheme.errorDark)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                    isIncome
                                        ? Iconsax.arrow_down
                                        : Iconsax.arrow_up,
                                    color:
                                        selected ? Colors.white : Colors.grey,
                                    size: 18),
                                const SizedBox(width: 6),
                                Text(isIncome ? 'Receita' : 'Despesa',
                                    style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : Colors.grey,
                                        fontWeight: FontWeight.w600)),
                              ]),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ).animate().fadeIn(),
              const SizedBox(height: 28),
              Text('Valor', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: _type == TransactionType.income
                        ? AppTheme.primaryDark
                        : AppTheme.errorDark),
                decoration: const InputDecoration(
                    prefixText: 'R\$ ',
                    hintText: '0,00',
                    border: InputBorder.none,
                    fillColor: Colors.transparent),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Digite o valor';
                  if (double.tryParse(v.replaceAll(',', '.')) == null) {
                    return 'Valor inválido';
                  }
                  if (double.parse(v.replaceAll(',', '.')) <= 0) {
                    return 'Valor deve ser maior que zero';
                  }
                  return null;
                },
              ),
              const Divider(),
              const SizedBox(height: 24),
              Text('Descrição', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(hintText: 'Ex: Almoço'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Digite uma descrição'
                      : null),
              const SizedBox(height: 24),
              Text('Categoria', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final selected = _category == cat['name'];
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _category = cat['name'] as String),
                      child: AnimatedContainer(
                        duration: 200.ms,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? (cat['color'] as Color).withAlpha(40)
                              : Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                              color: selected
                                  ? cat['color'] as Color
                                  : Colors.transparent,
                              width: 2),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                      color:
                                          (cat['color'] as Color).withAlpha(50),
                                      blurRadius: 8)
                                ]
                              : null,
                        ),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(cat['icon'] as IconData,
                                  color: cat['color'] as Color, size: 28),
                              const SizedBox(height: 4),
                              Text(cat['name'],
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: cat['color'] as Color)),
                            ]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text('Data', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                      locale: const Locale('pt', 'BR'));
                  if (picked != null) setState(() => _date = picked);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(28)),
                  child: Row(children: [
                    const Icon(Iconsax.calendar),
                    const SizedBox(width: 12),
                    Text(DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR')
                        .format(_date)),
                    const Spacer(),
                    const Icon(Icons.chevron_right)
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              Text('Observações (opcional)',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(hintText: 'Notas adicionais...')),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(28)),
                child: SwitchListTile(
                  title: const Text('Transação recorrente'),
                  subtitle: const Text('Repete todo mês'),
                  value: _recurring,
                  onChanged: (v) => setState(() => _recurring = v),
                  activeThumbColor:
                      isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 40),
              LoadingButton(
                  onPressed: _save,
                  isLoading: _loading,
                  child: const Text('Salvar transação')),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
