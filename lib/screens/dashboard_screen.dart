import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;

  const DashboardScreen({
    super.key,
    required this.userName,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final rupiah = NumberFormat('#,###', 'id_ID');
  List<Map<String, dynamic>> transactions = [];

  int totalIncome = 0;
  int totalExpense = 0;
  int totalBalance = 0;

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final data =
    await DatabaseHelper.instance.getAllTransactions();

    int income = 0;
    int expense = 0;

    for (var item in data) {
      if (item['type'] == 'Pemasukan') {
        income += item['amount'] as int;
      } else {
        expense += item['amount'] as int;
      }
    }

    setState(() {
      transactions = data;
      totalIncome = income;
      totalExpense = expense;
      totalBalance = income - expense;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F0FF),

      appBar: AppBar(
        title: const Text("MoneyMate"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundImage: AssetImage(
                      'assets/images/dashboard_girl.jpeg',
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Halo, ${widget.userName} 👋",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          "Selamat datang di MoneyMate",
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF9C6BFF),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Total Saldo",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                      "Rp ${rupiah.format(totalBalance)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius:
                      BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.arrow_downward,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 5),
                        const Text("Pemasukan"),
                        Text(
                            "Rp ${rupiah.format(totalIncome)}",
                          style: const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius:
                      BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.arrow_upward,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 5),
                        const Text("Pengeluaran"),
                        Text(
                            "Rp ${rupiah.format(totalExpense)}",
                          style: const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Riwayat Transaksi",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: transactions.isEmpty
                  ? const Center(
                child: Text(
                  "Belum ada transaksi",
                ),
              )
                  : ListView.builder(
                itemCount: transactions.length,
                itemBuilder:
                    (context, index) {
                  final item =
                  transactions[index];

                  return Card(
                    child: ListTile(
                      leading: Icon(
                        item['type'] ==
                            'Pemasukan'
                            ? Icons
                            .arrow_downward
                            : Icons
                            .arrow_upward,
                        color: item['type'] ==
                            'Pemasukan'
                            ? Colors.green
                            : Colors.red,
                      ),
                      title:
                      Text(item['title']),
                      subtitle:
                      Text(item['type']),
                      trailing: Row(
                        mainAxisSize:
                        MainAxisSize.min,
                        children: [
                          Text(
                      "Rp ${rupiah.format(item['amount'])}",
                    ),

                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color:
                              Colors.blue,
                            ),
                            onPressed:
                                () async {
                              final result =
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddTransactionScreen(
                                        transaction:
                                        item,
                                      ),
                                ),
                              );

                              if (result ==
                                  true) {
                                loadTransactions();
                              }
                            },
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color:
                              Colors.red,
                            ),
                            onPressed:
                                () async {
                              await DatabaseHelper
                                  .instance
                                  .deleteTransaction(
                                item['id'],
                              );

                              loadTransactions();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton:
      FloatingActionButton(
        backgroundColor:
        const Color(0xFF9C6BFF),
        child: const Icon(Icons.add),
        onPressed: () async {
          final result =
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
              const AddTransactionScreen(),
            ),
          );

          if (result == true) {
            loadTransactions();
          }
        },
      ),
    );
  }
}