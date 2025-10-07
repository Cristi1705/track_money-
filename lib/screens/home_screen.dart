import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../bd_money/database_helper.dart';
import '../models/transaction_model.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';
import 'reports_screen.dart';
import '../main.dart'; // para el provider

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _balance = 0.0;
  List<TransactionModel> _transactions = [];
  String _nombreUsuario = 'Usuario'; // 👈 nombre por defecto

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 👇 Recupera el usuario pasado desde LoginScreen
    final user = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (user != null && user['nombre'] != null) {
      setState(() {
        _nombreUsuario = user['nombre'];
      });
    }
  }

  Future<void> _loadData() async {
    final txs = await DatabaseHelper.instance.getAllTransactions();
    final bal = await DatabaseHelper.instance.getBalance();
    if (!mounted) return;
    setState(() {
      _transactions = txs;
      _balance = bal;
    });

    // Actualiza provider global (si se usa)
    final provider = Provider.of<TransactionModelProvider>(context, listen: false);
    provider.setTransactions(txs);
  }

  Future<void> _deleteTransaction(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bienvenido, $_nombreUsuario 👋'), // 👈 Aquí mostramos el nombre
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          children: [
            BalanceCard(balance: _balance),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Últimas transacciones',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            if (_transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(
                  child: Text('No hay transacciones, añade la primera.'),
                ),
              )
            else
              ..._transactions.map(
                (t) => TransactionTile(
                  transaction: t,
                  onDelete: () {
                    if (t.id != null) _deleteTransaction(t.id!);
                  },
                ),
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
          if (res == true) await _loadData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
