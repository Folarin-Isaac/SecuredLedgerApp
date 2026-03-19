import 'package:secured_ledger_app/features/transactions/data/models/transaction_model.dart';

abstract class TransactionRepository {
  Future<List<TransactionModel>> fetchTransactions({
    required int page,
    required int limit,
  });
}
