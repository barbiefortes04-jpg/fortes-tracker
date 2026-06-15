import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';
import '../models/debt_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get expenses stream for a specific user
  Stream<List<Expense>> getExpenses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Expense.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Add a new expense
  Future<void> addExpense(String userId, Expense expense) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .add(expense.toMap());
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  // Update an existing expense
  Future<void> updateExpense(String userId, Expense expense) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .doc(expense.id)
          .update(expense.toMap());
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  // Delete an expense
  Future<void> deleteExpense(String userId, String expenseId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .doc(expenseId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }
  
  // Set budget limit
  Future<void> setBudget(String userId, double budget) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'monthlyBudget': budget,
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to set budget: $e');
    }
  }

  // Get budget stream
  Stream<double> getBudget(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return (snapshot.data()!['monthlyBudget'] ?? 0.0).toDouble();
      }
      return 0.0;
    });
  }

  // Get debts stream for a specific user
  Stream<List<Debt>> getDebts(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('debts')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Debt.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Add a new debt
  Future<void> addDebt(String userId, Debt debt) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('debts')
          .add(debt.toMap());
    } catch (e) {
      throw Exception('Failed to add debt: $e');
    }
  }

  // Update an existing debt (e.g. to mark as paid)
  Future<void> updateDebt(String userId, Debt debt) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('debts')
          .doc(debt.id)
          .update(debt.toMap());
    } catch (e) {
      throw Exception('Failed to update debt: $e');
    }
  }
}
