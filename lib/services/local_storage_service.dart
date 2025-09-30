import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/coin_modal.dart';
import '../models/portfolio_modal.dart';

class LocalStorageService {
  static const String _portfolioKey = 'portfolio_json';
  static const String _coinsKey = 'coins_cache_json';

  Future<void> savePortfolio(Portfolio portfolio) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_portfolioKey, jsonEncode(portfolio.toJson()));
  }

  Future<Portfolio> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_portfolioKey);
    if (jsonStr == null) return Portfolio.empty();
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return Portfolio.fromJson(map);
    } catch (_) {
      return Portfolio.empty();
    }
  }

  Future<void> saveCoinsCache(List<Coin> coins) async {
    final prefs = await SharedPreferences.getInstance();
    final list = coins.map((e) => e.toJson()).toList();
    await prefs.setString(_coinsKey, jsonEncode(list));
  }

  Future<List<Coin>> loadCoinsCache() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_coinsKey);
    if (jsonStr == null) return [];
    try {
      final List<dynamic> data = jsonDecode(jsonStr) as List<dynamic>;
      return data
          .map((e) => Coin.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}


