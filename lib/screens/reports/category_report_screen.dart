import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/transaction.dart';              // <-- ADD THIS
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';

class CategoryReportScreen extends StatefulWidget {
  const CategoryReportScreen({super.key});

  @override
  State<CategoryReportScreen> createState() => _CategoryReportScreenState();
}

class _CategoryReportScreenState extends State<CategoryReportScreen> {
  DateTime selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);

    var monthExpenses = transactionProvider.transactions.where((t) =>
    t.type == TransactionType.expense &&
        t.date.month == selectedMonth.month &&
        t.date.year == selectedMonth.year).toList();

    Map<String, double> categoryTotals = {};
    for (var exp in monthExpenses) {
      categoryTotals[exp.category] = (categoryTotals[exp.category] ?? 0) + exp.amount;
    }

    // Sort categories by amount descending
    var sortedCategories = categoryTotals.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    var colors = [Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.yellow, Colors.brown, Colors.grey];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Category-wise Expense'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedMonth,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDatePickerMode: DatePickerMode.year,
              );
              if (picked != null) setState(() => selectedMonth = picked);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections: sortedCategories.asMap().entries.map((entry) {
                  int idx = entry.key;
                  var cat = entry.value;
                  return PieChartSectionData(
                    value: cat.value,
                    title: '${cat.key}\n${settings.getCurrencySymbol()}${cat.value.toStringAsFixed(0)}',
                    color: colors[idx % colors.length],
                    radius: 100,
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: sortedCategories.length,
              itemBuilder: (ctx, i) {
                var cat = sortedCategories[i];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: colors[i % colors.length]),
                  title: Text(cat.key),
                  trailing: Text('${settings.getCurrencySymbol()}${cat.value.toStringAsFixed(2)}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}