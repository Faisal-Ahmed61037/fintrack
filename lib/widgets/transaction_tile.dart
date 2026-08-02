import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/settings_provider.dart';
import '../utils/currency_formatter.dart';
import '../screens/transactions/edit_transaction_screen.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  const TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final color = transaction.type == TransactionType.income ? Colors.green : Colors.red;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.2),
        child: Icon(
          transaction.type == TransactionType.income ? Icons.arrow_upward : Icons.arrow_downward,
          color: color,
        ),
      ),
      title: Text(transaction.description.isEmpty ? transaction.category : transaction.description),
      subtitle: Text('${transaction.category} • ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),
      trailing: Text(
        formatCurrency(transaction.amount, settings.getCurrencySymbol()),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EditTransactionScreen(transaction: transaction)),
        );
      },
    );
  }
}