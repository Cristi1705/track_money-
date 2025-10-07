import 'package:flutter/material.dart';
import '../BD_money/database_helper.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<TransactionModel> _transactions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await DatabaseHelper.instance.getAllTransactions();
    setState(() => _transactions = list);
  }

  Future<void> _delete(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historia completa'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          itemCount: _transactions.length,
          itemBuilder: (context, idx) {
            final t = _transactions[idx];
            return TransactionTile(
              transaction: t,
              onDelete: () {
                if (t.id != null) _delete(t.id!);
              },
            );
          },
        ),
      ),
    );
  }
}
