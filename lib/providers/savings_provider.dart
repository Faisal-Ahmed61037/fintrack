import 'package:flutter/material.dart';
import '../models/savings_goal.dart';
import '../database/database_helper.dart';

class SavingsProvider extends ChangeNotifier {
  List<SavingsGoal> _goals = [];
  List<SavingsGoal> get goals => _goals;

  SavingsProvider() {
    loadGoals();
  }

  Future<void> loadGoals() async {
    _goals = await DatabaseHelper().getAllSavingsGoals();
    notifyListeners();
  }

  Future<void> addGoal(SavingsGoal goal) async {
    await DatabaseHelper().insertSavingsGoal(goal);
    await loadGoals();
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    await DatabaseHelper().updateSavingsGoal(goal);
    await loadGoals();
  }

  Future<void> deleteGoal(int id) async {
    await DatabaseHelper().deleteSavingsGoal(id);
    await loadGoals();
  }
}