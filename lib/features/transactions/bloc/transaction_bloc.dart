import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_event.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_state.dart';
import 'package:secured_ledger_app/features/transactions/data/repositories/transaction_repository.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc(this._repository) : super(const TransactionInitial()) {
    on<LoadTransactions>(_onLoad);
    on<LoadMoreTransactions>(_onLoadMore);
  }

  final TransactionRepository _repository;

  static const _pageSize = 15;
  int _currentPage = 1;

  Future<void> _onLoad(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(const TransactionLoading());
    try {
      _currentPage = 1;
      final items = await _repository.fetchTransactions(
        page: _currentPage,
        limit: _pageSize,
      );
      emit(TransactionLoaded(
        transactions: items,
        hasReachedMax: items.length < _pageSize,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onLoadMore(
    LoadMoreTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    final current = state;
    if (current is! TransactionLoaded) return;
    if (current.hasReachedMax || current.isLoadingMore) return;

    emit(current.copyWith(isLoadingMore: true));

    try {
      _currentPage++;
      final newItems = await _repository.fetchTransactions(
        page: _currentPage,
        limit: _pageSize,
      );

      if (newItems.isEmpty) {
        emit(current.copyWith(hasReachedMax: true, isLoadingMore: false));
      } else {
        emit(TransactionLoaded(
          transactions: [...current.transactions, ...newItems],
          hasReachedMax: newItems.length < _pageSize,
          isLoadingMore: false,
        ));
      }
    } catch (_) {
      _currentPage--;
      emit(current.copyWith(isLoadingMore: false));
    }
  }
}