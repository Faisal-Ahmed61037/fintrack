import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/currency_formatter.dart';

class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final currencySymbol = settings.getCurrencySymbol();

    // Filter transactions for the selected date
    final dailyTransactions = transactionProvider.transactions.where((t) =>
    t.date.year == selectedDate.year &&
        t.date.month == selectedDate.month &&
        t.date.day == selectedDate.day).toList();

    // Calculate totals
    double income = dailyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);

    double expense = dailyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);

    double savings = income - expense;

    return Scaffold(
      appBar: AppBar(
        title: Text('Daily Report - ${_formatDate(selectedDate)}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => selectedDate = picked);
              }
            },
          ),
        ],
      ),
      body: dailyTransactions.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No transactions on this day',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Select a different date or add a transaction',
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
                  const Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 18,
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
          ...dailyTransactions.map((t) => ListTile(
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