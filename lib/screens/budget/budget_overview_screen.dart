import 'package:flutter/material.dart';
import 'dart:math' show pi;
import 'package:provider/provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/currency_formatter.dart';
import 'set_budget_screen.dart';

class BudgetOverviewScreen extends StatelessWidget {
  const BudgetOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final now = DateTime.now();
    final month = now.month;
    final year = now.year;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      budgetProvider.loadBudgetForMonth(month, year);
    });

    final double totalBalance = transactionProvider.getBalance();
    final double spent = budgetProvider.getSpentAmount(
      transactionProvider.transactions,
      month,
      year,
    );
    final double remaining = budgetProvider.getRemaining(spent);
    final double progress = budgetProvider.getProgressPercentage(spent);
    final bool hasBudget = budgetProvider.currentBudget != null;
    final currencySymbol = settings.getCurrencySymbol();

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Overview')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasBudget) ...[
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: TwoColorProgressRing(
                      progress: progress,
                      spentColor: Colors.red,
                      remainingColor: Colors.green,
                      strokeWidth: 12,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Total Balance',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        formatCurrency(totalBalance, currencySymbol),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoColumn('Spent', formatCurrency(spent, currencySymbol), Colors.red),
                  _buildInfoColumn('Remaining', formatCurrency(remaining, currencySymbol), Colors.green),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${(progress * 100).toStringAsFixed(1)}% of budget used',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ] else ...[
              const Text('No budget set for this month'),
            ],
            const SizedBox(height: 30),
            // FIXED: Refresh after returning from SetBudgetScreen
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SetBudgetScreen()),
                );
                // Refresh after returning
                await budgetProvider.loadBudgetForMonth(month, year);
              },
              child: Text(hasBudget ? 'Edit Budget' : 'Set Budget'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ============================================================================
// TwoColorProgressRing (unchanged)
// ============================================================================

class TwoColorProgressRing extends StatelessWidget {
  final double progress;
  final Color spentColor;
  final Color remainingColor;
  final double strokeWidth;

  const TwoColorProgressRing({
    super.key,
    required this.progress,
    required this.spentColor,
    required this.remainingColor,
    required this.strokeWidth,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RingPainter(
        progress: progress,
        spentColor: spentColor,
        remainingColor: remainingColor,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color spentColor;
  final Color remainingColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.spentColor,
    required this.remainingColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = -pi / 2;
    final spentSweep = 2 * pi * progress;
    final remainingSweep = 2 * pi * (1 - progress);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    if (progress > 0) {
      paint.color = spentColor;
      canvas.drawArc(rect, startAngle, spentSweep, false, paint);
    }
    if (progress < 1) {
      paint.color = remainingColor;
      canvas.drawArc(rect, startAngle + spentSweep, remainingSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.spentColor != spentColor ||
        oldDelegate.remainingColor != remainingColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}