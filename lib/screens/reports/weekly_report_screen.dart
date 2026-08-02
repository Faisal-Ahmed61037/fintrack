import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/currency_formatter.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  DateTime selectedWeekStart = _getStartOfWeek(DateTime.now());

  static DateTime _getStartOfWeek(DateTime date) {
    // Returns the Monday of the given week
    return date.subtract(Duration(days: date.weekday - 1));
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final currencySymbol = settings.getCurrencySymbol();

    final weekEnd = selectedWeekStart.add(const Duration(days: 6));

    // Filter transactions for the selected week
    final weeklyTransactions = transactionProvider.transactions.where((t) =>
    t.date.isAfter(selectedWeekStart.subtract(const Duration(days: 1))) &&
        t.date.isBefore(weekEnd.add(const Duration(days: 1)))).toList();

    // Calculate totals
    double income = weeklyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);

    double expense = weeklyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);

    double savings = income - expense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedWeekStart,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                helpText: 'Select any day in the week',
              );
              if (picked != null) {
                setState(() => selectedWeekStart = _getStartOfWeek(picked));
              }
            },
          ),
        ],
      ),
      body: weeklyTransactions.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No transactions this week',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Select a different week or add a transaction',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Week ${_formatDate(selectedWeekStart)} – ${_formatDate(weekEnd)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Income', income, currencySymbol, Colors.green),
                  _buildSummaryRow('Expense', expense, currencySymbol, Colors.red),
                  _buildSummaryRow('Savings', savings, currencySymbol, Colors.blue),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Transactions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...weeklyTransactions.map((t) => ListTile(
            leading: Icon(
              t.type == TransactionType.income
                  ? Icons.arrow_upward
                  : Icons.arrow_downward,
              color: t.type == TransactionType.income ? Colors.green : Colors.red,
            ),
            title: Text(t.description.isEmpty ? t.category : t.description),
            subtitle: Text(t.category),
            trailing: Text(
              formatCurrency(t.amount, currencySymbol),
              style: TextStyle(
                color: t.type == TransactionType.income ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildSummaryRow(String label, double amount, String symbol, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Text(
            formatCurrency(amount, symbol),
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}