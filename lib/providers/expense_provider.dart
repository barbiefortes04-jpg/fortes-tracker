import 'dart:async';
import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../models/debt_model.dart';
import '../services/firestore_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final String userId;

  List<Expense> _expenses = [];
  List<Debt> _debts = [];
  double _monthlyBudget = 0.0;
  bool _isLoading = true;

  StreamSubscription<List<Expense>>? _expensesSubscription;
  StreamSubscription<List<Debt>>? _debtsSubscription;
  StreamSubscription<double>? _budgetSubscription;

  ExpenseProvider({required this.userId}) {
    _listenToExpenses();
    _listenToDebts();
    _listenToBudget();
  }

  List<Expense> get expenses => _expenses;
  List<Debt> get debts => _debts;
  double get monthlyBudget => _monthlyBudget;
  bool get isLoading => _isLoading;

  double get totalExpenses {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double get totalDebts {
    return _debts.where((d) => !d.isPaid).fold(0.0, (sum, debt) => sum + debt.amount);
  }

  double get remainingBudget {
    return _monthlyBudget + totalDebts - totalExpenses;
  }

  Map<String, double> get expensesByCategory {
    Map<String, double> data = {};
    for (var expense in _expenses) {
      if (data.containsKey(expense.category)) {
        data[expense.category] = data[expense.category]! + expense.amount;
      } else {
        data[expense.category] = expense.amount;
      }
    }
    return data;
  }

  void _listenToExpenses() {
    _isLoading = true;
    notifyListeners();

    _expensesSubscription = _firestoreService.getExpenses(userId).listen((expensesList) {
      _expenses = expensesList;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _isLoading = false;
      notifyListeners();
    });
  }

  void _listenToDebts() {
    _debtsSubscription = _firestoreService.getDebts(userId).listen((debtsList) {
      _debts = debtsList;
      notifyListeners();
    });
  }

  void _listenToBudget() {
    _budgetSubscription = _firestoreService.getBudget(userId).listen((budget) {
      _monthlyBudget = budget;
      notifyListeners();
    });
  }

  Future<void> addExpense(Expense expense) async {
    await _firestoreService.addExpense(userId, expense);
  }

  Future<void> updateExpense(Expense expense) async {
    await _firestoreService.updateExpense(userId, expense);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _firestoreService.deleteExpense(userId, expenseId);
  }

  Future<void> setBudget(double budget) async {
    await _firestoreService.setBudget(userId, budget);
  }

  Future<void> addDebt(Debt debt) async {
    await _firestoreService.addDebt(userId, debt);
  }

  Future<void> markDebtAsPaid(Debt debt, bool isPaid) async {
    final updatedDebt = debt.copyWith(isPaid: isPaid);
    await _firestoreService.updateDebt(userId, updatedDebt);
  }

  @override
  void dispose() {
    _expensesSubscription?.cancel();
    _debtsSubscription?.cancel();
    _budgetSubscription?.cancel();
    super.dispose();
  }
}
