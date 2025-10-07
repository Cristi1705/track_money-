import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 🔹 Importa todas las pantallas necesarias
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';

// 🔹 Importa tus modelos y base de datos
import 'BD_money/database_helper.dart';
import 'models/transaction_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance
      .initDB(); // inicializa la BD antes de correr la app
  runApp(const MoneyTrackApp());
}

class MoneyTrackApp extends StatelessWidget {
  const MoneyTrackApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionModelProvider(),
      child: MaterialApp(
        title: 'MoneyTrack',
        debugShowCheckedModeBanner: false, // 👈 elimina la etiqueta DEBUG
        theme: ThemeData(
          primarySwatch: Colors.teal,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}

// 🔹 Provider global para manejar las transacciones
class TransactionModelProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  void setTransactions(List<TransactionModel> items) {
    _transactions = items;
    notifyListeners();
  }

  void addTransaction(TransactionModel t) {
    _transactions.add(t);
    notifyListeners();
  }

  void removeTransactionById(int id) {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
