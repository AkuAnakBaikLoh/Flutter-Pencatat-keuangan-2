import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  bool isExpense = true;

  // Kategori dipisahkan
  final List<String> expenseCategories = [
    'Transportasi',
    'Makan & Minum',
    'Hiburan',
    'Tagihan',
    'Belanja',
    'Lainnya',
  ];

  final List<String> incomeCategories = [
    'Gaji',
    'Bonus',
    'Tabungan',
    'Investasi',
    'Lainnya',
  ];

  late String dropDownValue;

  final TextEditingController dateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController customCategoryController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    dropDownValue = expenseCategories.first;
  }

  List<String> get currentCategoryList =>
      isExpense ? expenseCategories : incomeCategories;

  void _onSwitchChanged(bool value) {
    setState(() {
      isExpense = value;
      dropDownValue = currentCategoryList.first;
      customCategoryController.clear();
    });
  }

  @override
  void dispose() {
    dateController.dispose();
    amountController.dispose();
    customCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF185A9D),
        title: Text(
          "Tambah Transaksi",
          style: GoogleFonts.montserrat(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Switch Pengeluaran / Pemasukan
                Row(
                  children: [
                    Switch(
                      value: isExpense,
                      onChanged: _onSwitchChanged,
                      inactiveTrackColor: Colors.green[200],
                      inactiveThumbColor: Colors.green,
                      activeColor: Colors.red,
                    ),
                    Text(
                      isExpense ? 'Pengeluaran' : 'Pemasukan',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Jumlah
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Jumlah",
                    border: const OutlineInputBorder(),
                    labelStyle: GoogleFonts.montserrat(),
                  ),
                ),
                const SizedBox(height: 20),

                // Dropdown Keterangan
                Text(
                  "Keterangan (${isExpense ? 'Pengeluaran' : 'Pemasukan'})",
                  style: GoogleFonts.montserrat(fontSize: 16),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: dropDownValue,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items:
                      currentCategoryList.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: GoogleFonts.montserrat()),
                        );
                      }).toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        dropDownValue = value;
                        if (value != 'Lainnya') {
                          customCategoryController.clear();
                        }
                      });
                    }
                  },
                ),

                // Input tambahan jika pilih "Lainnya"
                if (dropDownValue == 'Lainnya') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: customCategoryController,
                    decoration: InputDecoration(
                      labelText: "Masukkan keterangan lainnya",
                      border: const OutlineInputBorder(),
                      labelStyle: GoogleFonts.montserrat(),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Tanggal
                TextField(
                  readOnly: true,
                  controller: dateController,
                  decoration: InputDecoration(
                    labelText: "Tanggal Transaksi",
                    border: const OutlineInputBorder(),
                    labelStyle: GoogleFonts.montserrat(),
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2050),
                    );

                    if (pickedDate != null) {
                      dateController.text = DateFormat(
                        'yyyy-MM-dd',
                      ).format(pickedDate);
                    }
                  },
                ),
                const SizedBox(height: 30),

                // Simpan
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF185A9D),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      if (amountController.text.isEmpty ||
                          dateController.text.isEmpty) {
                        return;
                      }

                      final String finalCategory =
                          dropDownValue == 'Lainnya' &&
                                  customCategoryController.text.isNotEmpty
                              ? customCategoryController.text
                              : dropDownValue;

                      final transaction = TransactionModel(
                        isExpense: isExpense,
                        category: finalCategory,
                        amount: int.parse(amountController.text),
                        date: DateFormat(
                          'yyyy-MM-dd',
                        ).parse(dateController.text),
                      );

                      Provider.of<TransactionProvider>(
                        context,
                        listen: false,
                      ).addTransaction(transaction);

                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: Text(
                      "Simpan",
                      style: GoogleFonts.montserrat(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
