import 'package:flutter/material.dart';
import '../BD_money/database_helper.dart';
import '../models/transaction_model.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  double _totalIncome = 0.0;
  double _totalExpense = 0.0;
  List<TransactionModel> _txs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DatabaseHelper.instance.getAllTransactions();
    double income = 0, expense = 0;
    for (var t in list) {
      if (t.type == 'income')
        income += t.amount;
      else
        expense += t.amount;
    }
    setState(() {
      _txs = list;
      _totalIncome = income;
      _totalExpense = expense;
    });
  }

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat.simpleCurrency(locale: 'en_US');
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text('Ingresos totales'),
                trailing: Text(f.format(_totalIncome)),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Gastos totales'),
                trailing: Text(f.format(_totalExpense)),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _txs.isEmpty
                  ? const Center(child: Text('No hay datos'))
                  : ListView.builder(
                      itemCount: _txs.length,
                      itemBuilder: (context, i) {
                        final t = _txs[i];
                        return ListTile(
                          title: Text(t.title),
                          subtitle: Text(t.type),
                          trailing: Text(f.format(t.amount)),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}
