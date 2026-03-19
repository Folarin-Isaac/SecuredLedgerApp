import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:secured_ledger_app/features/auth/bloc/auth_bloc.dart';
import 'package:secured_ledger_app/features/auth/bloc/auth_event.dart';
import 'package:secured_ledger_app/features/auth/bloc/auth_state.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_bloc.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_event.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_state.dart';
import 'package:secured_ledger_app/features/auth/presentation/widgets/lock_dialog.dart';
import 'package:secured_ledger_app/features/transactions/presentation/widgets/ledger_app_bar.dart';
import 'package:secured_ledger_app/features/transactions/presentation/widgets/transaction_card.dart';
import 'package:secured_ledger_app/features/transactions/presentation/widgets/transaction_error_view.dart';
import 'package:secured_ledger_app/features/transactions/presentation/widgets/transaction_shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  bool _lockDialogVisible = false;

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(const LoadTransactions());
    context.read<AuthBloc>().add(const ResetInactivityTimer());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final maxExtent = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= maxExtent - 200) {
      context.read<TransactionBloc>().add(const LoadMoreTransactions());
    }
  }

  void _showLockDialog() {
    if (_lockDialogVisible) return;
    _lockDialogVisible = true;

    showLockDialog(
      context,
      onUnlocked: () {
        _lockDialogVisible = false;
        context.read<AuthBloc>().add(const UnlockApp());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLocked) _showLockDialog();
      },
      child: Listener(
        onPointerDown: (_) =>
            context.read<AuthBloc>().add(const ResetInactivityTimer()),
        onPointerMove: (_) =>
            context.read<AuthBloc>().add(const ResetInactivityTimer()),
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F9FF),
          appBar: const LedgerAppBar(),
          body: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, state) {
              return switch (state) {
                TransactionLoading() => const TransactionShimmer(),
                TransactionError(:final message) => TransactionErrorView(
                    message: message,
                    onRetry: () => context
                        .read<TransactionBloc>()
                        .add(const LoadTransactions()),
                  ),
                TransactionLoaded(
                  :final transactions,
                  :final isLoadingMore,
                  :final hasReachedMax,
                ) =>
                  RefreshIndicator(
                    color: const Color(0xFF4F46E5),
                    onRefresh: () async => context
                        .read<TransactionBloc>()
                        .add(const LoadTransactions()),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: transactions.length +
                          (isLoadingMore && !hasReachedMax ? 1 : 0),
                      itemBuilder: (_, index) {
                        if (index == transactions.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          );
                        }
                        return TransactionCard(
                          transaction: transactions[index],
                        );
                      },
                    ),
                  ),
                _ => const SizedBox.shrink(),
              };
            },
          ),
        ),
      ),
    );
  }
}