import 'package:equatable/equatable.dart';
import 'package:secured_ledger_app/features/transactions/data/models/transaction_model.dart';

sealed class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

final class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

final class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

final class TransactionLoaded extends TransactionState {
  const TransactionLoaded({
    required this.transactions,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  final List<TransactionModel> transactions;
  final bool hasReachedMax;
  final bool isLoadingMore;

  TransactionLoaded copyWith({
    List<TransactionModel>? transactions,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return TransactionLoaded(
      transactions: transactions ?? this.transactions,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [transactions, hasReachedMax, isLoadingMore];
}

final class TransactionError extends TransactionState {
  const TransactionError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}