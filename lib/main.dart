import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:secured_ledger_app/app/router.dart';
import 'package:secured_ledger_app/core/network/dio_client.dart';
import 'package:secured_ledger_app/features/auth/bloc/auth_bloc.dart';
import 'package:secured_ledger_app/features/transactions/bloc/transaction_bloc.dart';
import 'package:secured_ledger_app/features/transactions/data/repositories/transaction_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SecuredLedgerApp(prefs: prefs));
}

class SecuredLedgerApp extends StatelessWidget {
  const SecuredLedgerApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(
          create: (_) => TransactionBloc(
            TransactionRepositoryImpl(DioClient.instance, prefs),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'Secured Ledger',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F46E5),
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F9FF),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}