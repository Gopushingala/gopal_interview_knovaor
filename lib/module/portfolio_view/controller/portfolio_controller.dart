import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/portfolio_item_modal.dart';
import '../../../models/portfolio_modal.dart';
import '../../../services/coingecko_Service.dart';
import '../../../services/local_storage_service.dart';

class PortfolioController extends GetxController {
  final LocalStorageService _storage;
  final CoinGeckoService _api;

  PortfolioController({LocalStorageService? storage, CoinGeckoService? api})
      : _storage = storage ?? LocalStorageService(),
        _api = api ?? CoinGeckoService();

   Rx<Portfolio> portfolio = Portfolio.empty().obs;
   RxMap<String, double> pricesUsd = <String, double>{}.obs;
  RxBool isLoadingPrices = false.obs;
  RxString errorMessage = ''.obs;

  final NumberFormat currencyFmt = NumberFormat.simpleCurrency(name: 'USD');

  @override
  Future<void> onInit() async {
    super.onInit();
    portfolio.value = await _storage.loadPortfolio();
    await refreshPrices();
  }

  Future<void> refreshPrices() async {
    final ids = portfolio.value.items.map((e) => e.coinId).toSet().toList();
    if (ids.isEmpty) {
      pricesUsd.clear();
      return;
    }
    try {
      isLoadingPrices.value = true;
      errorMessage.value = '';
      final data = await _api.fetchPricesUsd(ids);
      pricesUsd.assignAll(data);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoadingPrices.value = false;
    }
  }

  Future<void> addOrUpdateItem(PortfolioItem item) async {
    portfolio.value = portfolio.value.addOrUpdate(item);
    await _storage.savePortfolio(portfolio.value);
    await refreshPrices();
  }

  Future<void> removeById(String coinId) async {
    portfolio.value = portfolio.value.removeById(coinId);
    await _storage.savePortfolio(portfolio.value);
    pricesUsd.remove(coinId);
  }

  double holdingValue(PortfolioItem item) {
    final price = pricesUsd[item.coinId] ?? 0.0;
    return item.quantity * price;
  }

  double totalValue() {
    return portfolio.value.items
        .map((e) => holdingValue(e))
        .fold(0.0, (a, b) => a + b);
  }
}


