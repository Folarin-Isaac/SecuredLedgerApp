import 'package:equatable/equatable.dart';

sealed class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page, replacing any existing data.
final class LoadTransactions extends TransactionEvent {
  const LoadTransactions();
}

/// Appends the next page to the existing list.
final class LoadMoreTransactions extends TransactionEvent {
  const LoadMoreTransactions();
}