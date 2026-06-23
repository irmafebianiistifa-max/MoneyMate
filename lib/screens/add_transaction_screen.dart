import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AddTransactionScreen extends StatefulWidget {

  final Map<String, dynamic>? transaction;

  const AddTransactionScreen({
    super.key,
    this.transaction,
  });

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends State<AddTransactionScreen> {

  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String selectedType = 'Pemasukan';

  @override
  void initState() {
    super.initState();

    if (widget.transaction != null) {
      titleController.text =
      widget.transaction!['title'];

      amountController.text =
          widget.transaction!['amount'].toString();

      selectedType =
      widget.transaction!['type'];
    }
  }

  Future<void> saveTransaction() async {

    if (titleController.text.isEmpty ||
        amountController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Semua data harus diisi",
          ),
        ),
      );
      return;
    }

    if (widget.transaction == null) {

      await DatabaseHelper.instance
          .insertTransaction({
        'title': titleController.text,
        'amount':
        int.parse(amountController.text),
        'type': selectedType,
      });

    } else {

      await DatabaseHelper.instance
          .updateTransaction(
        widget.transaction!['id'],
        {
          'title': titleController.text,
          'amount':
          int.parse(amountController.text),
          'type': selectedType,
        },
      );
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF7F0FF),

      appBar: AppBar(
        title: Text(
          widget.transaction == null
              ? "Tambah Transaksi"
              : "Edit Transaksi",
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration: InputDecoration(
                hintText: "Judul Transaksi",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: amountController,
              keyboardType:
              TextInputType.number,
              decoration: InputDecoration(
                hintText: "Nominal",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(15),
              ),
              child: DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                underline: const SizedBox(),
                items: const [

                  DropdownMenuItem(
                    value: 'Pemasukan',
                    child: Text('Pemasukan'),
                  ),

                  DropdownMenuItem(
                    value: 'Pengeluaran',
                    child: Text('Pengeluaran'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(0xFF9C6BFF),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                  ),
                ),
                onPressed: saveTransaction,
                child: Text(
                  widget.transaction == null
                      ? "Simpan"
                      : "Update",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}