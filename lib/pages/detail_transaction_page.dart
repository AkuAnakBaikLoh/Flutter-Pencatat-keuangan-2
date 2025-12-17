import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';

class DetailTransactionPage extends StatelessWidget {
  final String title;
  final List<TransactionModel> transactions;

  const DetailTransactionPage({
    super.key,
    required this.title,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final tx = transactions[index];
          return ListTile(
            leading: Icon(
              tx.isExpense ? Icons.upload : Icons.download,
              color: tx.isExpense ? Colors.red : Colors.green,
            ),
            title: Text("Rp ${tx.amount}"),
            subtitle: Text(
              "${tx.category} - ${DateFormat('dd MMM yyyy').format(tx.date)}",
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditDialog(context, tx),
            ),
          );
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, TransactionModel tx) {
    final categoryCtrl = TextEditingController(text: tx.category);
    final amountCtrl = TextEditingController(text: tx.amount.toString());
    DateTime selectedDate = tx.date;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Edit Transaksi'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat('dd MMM yyyy').format(selectedDate),
                      ),
                    ),
                    TextButton(
                      child: const Text('Pilih Tanggal'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          selectedDate = picked;
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                child: const Text('Batal'),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: const Text('Simpan'),
                onPressed: () {
                  final updatedTx = TransactionModel(
                    id: tx.id,
                    isExpense: tx.isExpense,
                    category: categoryCtrl.text,
                    amount: int.parse(amountCtrl.text),
                    date: selectedDate,
                  );

                  context.read<TransactionProvider>().updateTransaction(
                    updatedTx,
                  );

                  Navigator.pop(context);
                },
              ),
            ],
          ),
    );
  }
}
