import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:financeapp/core/theme/app_theme.dart';
import 'package:financeapp/data/models/models.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextCapitalization textCapitalization;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class LoadingButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final Widget child;

  const LoadingButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      ),
      child: isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : child,
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final NumberFormat currencyFormat;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currencyFormat,
    this.onDelete,
  });

  IconData _getIcon(String cat) {
    switch (cat) {
      case 'Alimentação':
        return Iconsax.coffee;
      case 'Transporte':
        return Iconsax.car;
      case 'Moradia':
        return Iconsax.home;
      case 'Saúde':
        return Iconsax.health;
      case 'Educação':
        return Iconsax.book;
      case 'Lazer':
        return Iconsax.game;
      case 'Roupas':
        return Iconsax.bag;
      case 'Tecnologia':
        return Iconsax.cpu;
      case 'Investimentos':
        return Iconsax.chart_2;
      case 'Salário':
        return Iconsax.dollar_circle;
      case 'Freelance':
        return Iconsax.briefcase;
      default:
        return Iconsax.receipt;
    }
  }

  Color _getColor(String cat) {
    switch (cat) {
      case 'Alimentação':
        return const Color(0xFFEF4444);
      case 'Transporte':
        return const Color(0xFF3B82F6);
      case 'Moradia':
        return const Color(0xFF8B5CF6);
      case 'Saúde':
        return const Color(0xFF10B981);
      case 'Educação':
        return const Color(0xFFF59E0B);
      case 'Lazer':
        return const Color(0xFF06B6D4);
      case 'Roupas':
        return const Color(0xFFEC4899);
      case 'Tecnologia':
        return const Color(0xFF6366F1);
      case 'Investimentos':
      case 'Salário':
        return AppTheme.primaryDark;
      case 'Freelance':
        return AppTheme.secondaryDark;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = _getColor(transaction.category);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(transaction.id),
      direction: onDelete != null
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: Container(
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppTheme.errorDark,
          borderRadius: BorderRadius.circular(28),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Iconsax.trash, color: Colors.white),
      ),
      onDismissed: (_) => onDelete?.call(),
      child: Container(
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
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withAlpha(40),
                borderRadius: BorderRadius.circular(20),
              ),
              child:
                  Icon(_getIcon(transaction.category), color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.title,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(transaction.category,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'} ${currencyFormat.format(transaction.amount)}',
                  style: TextStyle(
                    color: isIncome
                        ? (isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight)
                        : AppTheme.errorDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (transaction.isRecurring)
                  const Icon(Iconsax.repeat, size: 12, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
