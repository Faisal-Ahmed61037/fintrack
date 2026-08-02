import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../models/category.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/custom_app_bar.dart';

class EditTransactionScreen extends StatefulWidget {
  final Transaction transaction;
  const EditTransactionScreen({super.key, required this.transaction});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late TextEditingController amountController;
  late TextEditingController descriptionController;
  late String selectedCategory;
  late DateTime selectedDate;
  late TransactionType type;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(text: widget.transaction.amount.toString());
    descriptionController = TextEditingController(text: widget.transaction.description);
    selectedCategory = widget.transaction.category;
    selectedDate = widget.transaction.date;
    type = widget.transaction.type;
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final settings = Provider.of<SettingsProvider>(context);
    final categories = type == TransactionType.income ? incomeCategories : expenseCategories;

    return Scaffold(
      appBar: CustomAppBar(title: 'Edit Transaction'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount (${settings.getCurrencySymbol()})',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (value) => setState(() => selectedCategory = value!),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text('Date: ${selectedDate.toLocal()}'.split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      double amount = double.parse(amountController.text);

                      // For expenses only: check if user has enough balance
                      if (type == TransactionType.expense) {
                        double currentBalance = transactionProvider.getBalance();
                        // When editing, we should check against the balance including the old expense amount
                        // Simple approach: check if new amount > (current balance + old amount)
                        double adjustedBalance = currentBalance + widget.transaction.amount;
                        if (amount > adjustedBalance) {
                          _showInsufficientBalanceDialog(context, adjustedBalance);
                          return;
                        }
                      }

                      Transaction updated = Transaction(
                        id: widget.transaction.id,
                        amount: amount,
                        category: selectedCategory,
                        date: selectedDate,
                        description: descriptionController.text,
                        type: type,
                      );
                      await transactionProvider.updateTransaction(updated);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Update'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      await transactionProvider.deleteTransaction(widget.transaction.id!);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInsufficientBalanceDialog(BuildContext context, double currentBalance) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final currencySymbol = settings.getCurrencySymbol();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Insufficient Balance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You don\'t have enough money for this expense.'),
            const SizedBox(height: 8),
            Text(
              'Available Balance: ${currencySymbol}${currentBalance.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please reduce the amount or add income first.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}