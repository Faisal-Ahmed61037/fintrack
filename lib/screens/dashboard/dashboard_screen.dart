import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/transaction_tile.dart';
import '../transactions/add_income_screen.dart';
import '../transactions/add_expense_screen.dart';
import '../transactions/transactions_screen.dart';
import '../budget/budget_overview_screen.dart';
import '../reports/reports_main_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});   // add key

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
     const DashboardHome(),
     TransactionsScreen(),
     const BudgetOverviewScreen(),
     ReportsMainScreen(),
     SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Transactions'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Budget'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final currencySymbol = settings.getCurrencySymbol();

    double totalIncome = transactionProvider.getTotalIncome();
    double totalExpense = transactionProvider.getTotalExpense();
    double balance = transactionProvider.getBalance();

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => transactionProvider.loadTransactions(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Total Balance', style: TextStyle(fontSize: 18)),
                    Text(formatCurrency(balance, currencySymbol),
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('Income', style: TextStyle(color: Colors.green)),
                            Text(formatCurrency(totalIncome, currencySymbol),
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Expense', style: TextStyle(color: Colors.red)),
                            Text(formatCurrency(totalExpense, currencySymbol),
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) =>  AddIncomeScreen())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Income'),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const AddExpenseScreen())),
                  icon: const Icon(Icons.remove),
                  label: const Text('Add Expense'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Recent Transactions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...transactionProvider.getRecentTransactions().map(
                  (t) => TransactionTile(transaction: t),
            ),
          ],
        ),
      ),
    );
  }
}