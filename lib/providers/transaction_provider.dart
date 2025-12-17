import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/transaction_model.dart';

class TransactionProvider with ChangeNotifier {
  static const String baseUrl =
      'https://68e3cb458e14f4523daeb260.mockapi.io/Transactions';

  List<TransactionModel> _allTransactions = [];
  DateTime _selectedDate = DateTime.now();

  List<TransactionModel> get transactions =>
      _allTransactions
          .where(
            (tx) =>
                tx.date.year == _selectedDate.year &&
                tx.date.month == _selectedDate.month &&
                tx.date.day == _selectedDate.day,
          )
          .toList();

  List<TransactionModel> get monthlyTransactions =>
      _allTransactions
          .where(
            (tx) =>
                tx.date.year == _selectedDate.year &&
                tx.date.month == _selectedDate.month,
          )
          .toList();

  double get totalPemasukan => transactions
      .where((tx) => !tx.isExpense)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get totalPengeluaran => transactions
      .where((tx) => tx.isExpense)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get totalPemasukanBulanan => monthlyTransactions
      .where((tx) => !tx.isExpense)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get totalPengeluaranBulanan => monthlyTransactions
      .where((tx) => tx.isExpense)
      .fold(0, (sum, tx) => sum + tx.amount);

  double get sisaUangBulanan => totalPemasukanBulanan - totalPengeluaranBulanan;

  DateTime get selectedDate => _selectedDate;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Fetch semua transaksi dari API
  Future<void> loadTransactions() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _allTransactions =
            data.map((json) => TransactionModel.fromJson(json)).toList();
        notifyListeners();
      } else {
        throw Exception('Failed to load transactions');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error loading transactions: $e',
        name: 'TransactionProvider.loadTransactions',
        error: e,
        stackTrace: stackTrace,
      );
      // Bisa juga notify error atau gunakan strategi lain
    }
  }

  // Tambah transaksi via API
  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(transaction.toJson()),
      );

      if (response.statusCode == 201) {
        final newTx = TransactionModel.fromJson(jsonDecode(response.body));
        _allTransactions.add(newTx);
        notifyListeners();
      } else {
        throw Exception('Failed to add transaction');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error adding transaction: $e',
        name: 'TransactionProvider.addTransaction',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  // Hapus transaksi via API
  Future<void> deleteTransactionFromMonthly(TransactionModel tx) async {
    if (tx.id == null) return;
    try {
      final response = await http.delete(Uri.parse('$baseUrl/${tx.id}'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        _allTransactions.removeWhere((element) => element.id == tx.id);
        notifyListeners();
      } else {
        throw Exception('Failed to delete transaction');
      }
    } catch (e, stackTrace) {
      developer.log(
        'Error deleting transaction: $e',
        name: 'TransactionProvider.deleteTransactionFromMonthly',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// 🔹 UPDATE TRANSAKSI
  Future<void> updateTransaction(TransactionModel transaction) async {
    if (transaction.id == null) return;

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/${transaction.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(transaction.toJson()),
      );

      if (response.statusCode == 200) {
        final index = _allTransactions.indexWhere(
          (e) => e.id == transaction.id,
        );
        if (index != -1) {
          _allTransactions[index] = transaction;
          notifyListeners();
        }
      }
    } catch (e, st) {
      developer.log('Update error', error: e, stackTrace: st);
    }
  }
}
