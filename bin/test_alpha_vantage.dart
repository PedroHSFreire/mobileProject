// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:financeapp/core/constants/app_constants.dart';

Future<void> main(List<String> args) async {
  final symbol = args.isNotEmpty ? args[0] : 'IBM';
  final dio = Dio(BaseOptions(baseUrl: AppConstants.alphaVantageBaseUrl));

  print(
      'Using API key: ${AppConstants.alphaVantageApiKey.isEmpty ? '<empty>' : '***'}');
  print('Testing Alpha Vantage for symbol: $symbol');

  try {
    // Global Quote
    final quoteResp = await dio.get('', queryParameters: {
      'function': 'GLOBAL_QUOTE',
      'symbol': symbol,
      'apikey': AppConstants.alphaVantageApiKey,
    });
    print('\n=== GLOBAL_QUOTE ===');
    print(jsonEncode(quoteResp.data));

    // Symbol Search
    final searchResp = await dio.get('', queryParameters: {
      'function': 'SYMBOL_SEARCH',
      'keywords': symbol,
      'apikey': AppConstants.alphaVantageApiKey,
    });
    print('\n=== SYMBOL_SEARCH ===');
    print(jsonEncode(searchResp.data));

    // Time Series Daily
    final histResp = await dio.get('', queryParameters: {
      'function': 'TIME_SERIES_DAILY',
      'symbol': symbol,
      'outputsize': 'compact',
      'apikey': AppConstants.alphaVantageApiKey,
    });
    print('\n=== TIME_SERIES_DAILY (sample) ===');
    // Print only a small part to avoid huge output
    if (histResp.data is Map &&
        histResp.data.containsKey('Time Series (Daily)')) {
      final ts = histResp.data['Time Series (Daily)'] as Map;
      final keys = ts.keys.take(5);
      final sample = Map.fromEntries(keys.map((k) => MapEntry(k, ts[k])));
      print(jsonEncode({'Time Series (Daily)': sample}));
    } else {
      print(jsonEncode(histResp.data));
    }
  } catch (e, st) {
    print('Error calling Alpha Vantage: $e');
    print(st);
  }
}
