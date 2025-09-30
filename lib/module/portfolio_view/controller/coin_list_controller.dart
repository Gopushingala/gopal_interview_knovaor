import 'package:get/get.dart';
import '../../../models/coin_modal.dart';
import '../../../services/coingecko_Service.dart';
import '../../../services/local_storage_service.dart';

class CoinListController extends GetxController {
  final CoinGeckoService _api;
  final LocalStorageService _storage;

  CoinListController({CoinGeckoService? api, LocalStorageService? storage})
      : _api = api ?? CoinGeckoService(),
        _storage = storage ?? LocalStorageService();

  final RxList<Coin> coins = <Coin>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Maps for fast lookup/search
  final Map<String, Coin> idToCoin = {};
  final Map<String, List<Coin>> symbolIndex = {};
  final Map<String, List<Coin>> nameIndex = {};

  @override
  void onInit() {
    super.onInit();
    _loadCachedCoins();
  }

  Future<void> _loadCachedCoins() async {
    final cached = await _storage.loadCoinsCache();
    if (cached.isNotEmpty) {
      _setCoins(cached);
    }
  }

  Future<void> fetchAndCacheCoins() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await _api.fetchCoinsList();
      _setCoins(list);
      await _storage.saveCoinsCache(list);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void _setCoins(List<Coin> list) {
    coins.assignAll(list);
    idToCoin
      ..clear()
      ..addEntries(list.map((c) => MapEntry(c.id, c)));

    symbolIndex.clear();
    nameIndex.clear();
    for (final c in list) {
      final sym = c.symbol.toUpperCase();
      symbolIndex.putIfAbsent(sym, () => []).add(c);

      final tokens = c.name.toUpperCase().split(RegExp(r'\s+'));
      for (final t in tokens) {
        nameIndex.putIfAbsent(t, () => []).add(c);
      }
    }
  }

  List<Coin> search(String query) {
    if (query.trim().isEmpty) return coins.take(50).toList();
    final q = query.toUpperCase();
    final Set<Coin> results = {};

    // Exact/starts-with symbol match fast path
    for (final entry in symbolIndex.entries) {
      if (entry.key.startsWith(q)) {
        results.addAll(entry.value);
      }
    }

    // Name token starts-with
    for (final entry in nameIndex.entries) {
      if (entry.key.startsWith(q)) {
        results.addAll(entry.value);
      }
    }

    // Fallback contains search on name if small result
    if (results.length < 20) {
      for (final c in coins) {
        if (c.name.toUpperCase().contains(q)) results.add(c);
        if (results.length >= 50) break;
      }
    }

    return results.take(50).toList();
  }
}


