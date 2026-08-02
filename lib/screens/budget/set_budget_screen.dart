import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/budget.dart';
import '../../providers/settings_provider.dart';
class SetBudgetScreen extends StatefulWidget {
  const SetBudgetScreen({super.key});

  @override
  State<SetBudgetScreen> createState() => _SetBudgetScreenState();
}

class _SetBudgetScreenState extends State<SetBudgetScreen> {
  final TextEditingController amountController = TextEditingController();
  late int month;
  late int year;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = now.month;
    year = now.year;
    // Load existing budget and pre-fill
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingBudget();
    });
  }

  Future<void> _loadExistingBudget() async {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    await budgetProvider.loadBudgetForMonth(month, year);
    final current = budgetProvider.currentBudget;
    if (current != null && current.month == month && current.year == year) {
      amountController.text = current.monthlyLimit.toString();
    } else {
      amountController.clear();
    }
  }

  Future<void> _updateBudgetForNewDate() async {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    await budgetProvider.loadBudgetForMonth(month, year);
    final current = budgetProvider.currentBudget;
    if (current != null && current.month == month && current.year == year) {
      amountController.text = current.monthlyLimit.toString();
    } else {
      amountController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Set Budget')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Monthly Limit (${settings.getCurrencySymbol()})',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: month,
                    items: List.generate(12, (i) => i+1)
                        .map((m) => DropdownMenuItem(value: m, child: Text('Month $m')))
                        .toList(),
                    onChanged: (value) async {
                      setState(() => month = value!);
                      await _updateBudgetForNewDate();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: year,
                    items: [year-1, year, year+1]
                        .map((y) => DropdownMenuItem(value: y, child: Text(y.toString())))
                        .toList(),
                    onChanged: (value) async {
                      setState(() => year = value!);
                      await _updateBudgetForNewDate();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (amountController.text.isEmpty) return;
                double limit = double.parse(amountController.text);
                Budget budget = Budget(monthlyLimit: limit, month: month, year: year);
                await budgetProvider.setBudget(budget);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save Budget'),
            ),
          ],
        ),
      ),
    );
  }
}