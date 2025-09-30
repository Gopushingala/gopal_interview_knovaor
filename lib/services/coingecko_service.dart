import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coin_modal.dart';


class CoinGeckoService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  Future<List<Coin>> fetchCoinsList() async {
    final uri = Uri.parse('$_baseUrl/coins/list');
    final response = await http.get(uri, headers: {
      'accept': 'application/json',
    });
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => Coin.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load coins list: ${response.statusCode}');
  }

  Future<Map<String, double>> fetchPricesUsd(List<String> coinIds) async {
    if (coinIds.isEmpty) return {};
    final idsParam = coinIds.join(',');
    final uri = Uri.parse(
        '$_baseUrl/simple/price?ids=$idsParam&vs_currencies=usd');
    final response = await http.get(uri, headers: {
      'accept': 'application/json',
    });
    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
      jsonDecode(response.body) as Map<String, dynamic>;
      return data.map((key, value) => MapEntry(
        key,
        (value['usd'] as num?)?.toDouble() ?? 0.0,
      ));
    }
    throw Exception('Failed to load prices: ${response.statusCode}');
  }
}


