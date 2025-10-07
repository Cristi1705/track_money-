import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onDelete;

  const TransactionTile({Key? key, required this.transaction, this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
    final date = DateTime.fromMillisecondsSinceEpoch(transaction.timestamp);
    final isIncome = transaction.type == 'income';

    return ListTile(
      leading: CircleAvatar(
        child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward),
        backgroundColor: isIncome ? Colors.green[100] : Colors.red[100],
        foregroundColor: isIncome ? Colors.green[700] : Colors.red[700],
      ),
      title: Text(transaction.title),
      subtitle: Text('${DateFormat.yMMMd().add_jm().format(date)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(f.format(transaction.amount),
              style: TextStyle(
                  color: isIncome ? Colors.green[700] : Colors.red[700])),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          )
        ],
      ),
    );
  }
}
