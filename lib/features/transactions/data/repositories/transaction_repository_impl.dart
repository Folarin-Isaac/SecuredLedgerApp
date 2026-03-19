import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:secured_ledger_app/features/transactions/data/models/transaction_model.dart';
import 'package:secured_ledger_app/features/transactions/data/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._dio, this._prefs);

  final Dio _dio;
  final SharedPreferences _prefs;

  static const _cacheDataKey = 'txn_cache_page1';
  static const _cacheTsKey = 'txn_cache_ts';
  static const _cacheTtl = Duration(minutes: 5);

  @override
  Future<List<TransactionModel>> fetchTransactions({
    required int page,
    required int limit,
  }) async {
    if (page == 1) {
      final cached = _loadCachedFirstPage();
      if (cached != null) return cached;
    }

    final start = (page - 1) * limit;
    final response = await _dio.get<dynamic>(
      '/posts',
      queryParameters: {'_limit': limit, '_start': start},
    );

    final rawList = response.data as List<dynamic>? ?? [];
    final transactions = rawList
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();

    if (page == 1) _saveFirstPageCache(transactions);

    return transactions;
  }

  List<TransactionModel>? _loadCachedFirstPage() {
    final tsRaw = _prefs.getString(_cacheTsKey);
    if (tsRaw == null) return null;

    final ts = DateTime.tryParse(tsRaw);
    if (ts == null || DateTime.now().difference(ts) > _cacheTtl) return null;

    final json = _prefs.getString(_cacheDataKey);
    if (json == null) return null;

    try {
      final list = jsonDecode(json) as List<dynamic>;
      return list
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  void _saveFirstPageCache(List<TransactionModel> transactions) {
    _prefs.setString(
      _cacheDataKey,
      jsonEncode(transactions.map((t) => t.toJson()).toList()),
    );
    _prefs.setString(_cacheTsKey, DateTime.now().toIso8601String());
  }
}