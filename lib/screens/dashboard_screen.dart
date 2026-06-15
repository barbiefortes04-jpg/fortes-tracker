import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/theme_utils.dart';
import '../widgets/add_expense_dialog.dart';
import '../widgets/add_debt_dialog.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We listen to changes in expense provider
    final expenseProvider = context.watch<ExpenseProvider?>();
    
    if (expenseProvider == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final formatCurrency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(context.watch<ThemeProvider>().isDarkMode 
                ? Icons.light_mode 
                : Icons.dark_mode),
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().signOut();
            },
          )
        ],
      ),
      body: expenseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSummaryCard(expenseProvider, formatCurrency, context),
                    const SizedBox(height: 24),
                    const Text(
                      'Expense Breakdown',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildChart(expenseProvider),
                    const SizedBox(height: 24),
                    const Text(
                      'Active Debts',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDebtsList(expenseProvider, formatCurrency, context),
                    const SizedBox(height: 24),
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTransactionsList(expenseProvider, formatCurrency, context),
                    const SizedBox(height: 80), // Padding for FAB
                  ],
                ),
              ),
            ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: ThemeUtils.instagramGradient,
          shape: BoxShape.circle,
        ),
        child: FloatingActionButton(
          onPressed: () {
            _showAddOptionsBottomSheet(context);
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  void _showAddOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFF09433).withValues(alpha: 0.2),
                  child: const Icon(Icons.receipt_long, color: Color(0xFFDC2743)),
                ),
                title: const Text('Add Expense'),
                subtitle: const Text('Log a new transaction'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => const AddExpenseDialog(),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green.withValues(alpha: 0.2),
                  child: const Icon(Icons.account_balance_wallet, color: Colors.green),
                ),
                title: const Text('Record Debt'),
                subtitle: const Text('Money borrowed from someone'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => const AddDebtDialog(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(ExpenseProvider provider, NumberFormat formatter, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: ThemeUtils.gradientBoxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Expenses',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white70, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _showBudgetDialog(context, provider),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatter.format(provider.totalExpenses),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Budget',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    formatter.format(provider.monthlyBudget),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Total Debts',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    '+${formatter.format(provider.totalDebts)}',
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Remaining',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    formatter.format(provider.remainingBudget),
                    style: TextStyle(
                      color: provider.remainingBudget < 0 ? Colors.red[100] : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, ExpenseProvider provider) {
    final controller = TextEditingController(text: provider.monthlyBudget.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget Amount',
            prefixText: '₱ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null) {
                provider.setBudget(amount);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ExpenseProvider provider) {
    if (provider.expenses.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No expenses to show')),
      );
    }

    final data = provider.expensesByCategory;
    int index = 0;
    
    // Instagram gradient colors mapping for chart
    final List<Color> colors = [
      const Color(0xFFF09433),
      const Color(0xFFE6683C),
      const Color(0xFFDC2743),
      const Color(0xFFCC2366),
      const Color(0xFFBC1888),
      Colors.deepPurple,
      Colors.indigo,
    ];

    List<PieChartSectionData> sections = data.entries.map((entry) {
      final color = colors[index % colors.length];
      index++;
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${(entry.value / provider.totalExpenses * 100).toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: data.entries.length,
              itemBuilder: (context, idx) {
                final entry = data.entries.elementAt(idx);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        color: colors[idx % colors.length],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(ExpenseProvider provider, NumberFormat formatter, BuildContext context) {
    if (provider.expenses.isEmpty) {
      return const Center(child: Text('No recent transactions'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.expenses.length,
      itemBuilder: (context, index) {
        final expense = provider.expenses[index];
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 8),
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFF09433).withValues(alpha: 0.2),
              child: const Icon(Icons.receipt_long, color: Color(0xFFDC2743)),
            ),
            title: Text(
              expense.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${expense.category} • ${DateFormat('MMM dd').format(expense.date)}',
            ),
            trailing: Text(
              '-${formatter.format(expense.amount)}',
              style: const TextStyle(
                color: Color(0xFFDC2743),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            onLongPress: () {
              // Option to delete
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Expense?'),
                  content: Text('Are you sure you want to delete ${expense.title}?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        provider.deleteExpense(expense.id);
                        Navigator.pop(context);
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDebtsList(ExpenseProvider provider, NumberFormat formatter, BuildContext context) {
    final activeDebts = provider.debts.where((d) => !d.isPaid).toList();
    if (activeDebts.isEmpty) {
      return const Center(child: Text('No active debts', style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activeDebts.length,
      itemBuilder: (context, index) {
        final debt = activeDebts[index];
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 8),
          color: isDark ? Theme.of(context).cardColor : Colors.green[50],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: isDark ? Colors.green.withValues(alpha: 0.3) : Colors.green[200]!),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.withValues(alpha: 0.2),
              child: const Icon(Icons.attach_money, color: Colors.green),
            ),
            title: Text(
              'Borrowed from ${debt.lenderName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Date: ${DateFormat('MMM dd').format(debt.date)}',
            ),
            trailing: Text(
              '+${formatter.format(debt.amount)}',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            onTap: () {
              // Option to mark as paid
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Mark Debt as Paid?'),
                  content: Text('Did you pay back ${formatter.format(debt.amount)} to ${debt.lenderName}?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        provider.markDebtAsPaid(debt, true);
                        Navigator.pop(context);
                      },
                      child: const Text('Mark as Paid', style: TextStyle(color: Colors.green)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
