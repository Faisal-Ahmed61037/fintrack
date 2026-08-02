import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    _transactions = await DatabaseHelper().getAllTransactions();
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await DatabaseHelper().insertTransaction(transaction);
    await loadTransactions(); // refresh list
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await DatabaseHelper().updateTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper().deleteTransaction(id);
    await loadTransactions();
  }

  double getTotalIncome() {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double getTotalExpense() {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double getBalance() => getTotalIncome() - getTotalExpense();

  List<Transaction> getRecentTransactions({int limit = 5}) {
    List<Transaction> sorted = List<Transaction>.from(_transactions);
    sorted.sort((a,b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  // Filtering methods
  List<Transaction> filterByDateRange(DateTime start, DateTime end) {
    return _transactions.where((t) =>
    t.date.isAfter(start.subtract(const Duration(days: 1))) &&
        t.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  List<Transaction> filterByCategory(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  List<Transaction> searchTransactions(String query) {
    return _transactions.where((t) =>
    t.description.toLowerCase().contains(query.toLowerCase()) ||
        t.category.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}