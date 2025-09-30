import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gopal_interview_knovator/module/portfolio_view/controller/portfolio_controller.dart';
import 'package:intl/intl.dart';
import '../../../models/portfolio_item_modal.dart';
import '../../../utils/color.dart';
import '../../../utils/strings.dart';
import '../controller/coin_list_controller.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PortfolioController());
    final coinCtl = Get.find<CoinListController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.portfolio),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        final items = controller.portfolio.value.items;
        final currencyFmt = controller.currencyFmt;
        return RefreshIndicator(
          onRefresh: controller.refreshPrices,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _TotalCard(
                    total: controller.totalValue(),
                    fmt: currencyFmt,
                    loading: controller.isLoadingPrices.value,
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      AppStrings.emptyPortfolio,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final price =
                        controller.pricesUsd[item.coinId] ?? 0.0;
                    final value = item.quantity * price;
                    return Dismissible(
                      key: ValueKey(item.coinId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: AppColors.danger,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => controller.removeById(item.coinId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: _HoldingCard(
                          item: item,
                          price: price,
                          value: value,
                          fmt: currencyFmt,
                        ),
                      ),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddAssetSheet(context, coinCtl),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addAsset),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _openAddAssetSheet(BuildContext context, CoinListController coinCtl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddAssetSheet(coinCtl: coinCtl),
    );
  }
}

class _TotalCard extends StatelessWidget {
  final double total;
  final NumberFormat fmt;
  final bool loading;
  const _TotalCard({
    required this.total,
    required this.fmt,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.totalValue,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  fmt.format(total),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (loading)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const Icon(Icons.refresh, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _HoldingCard extends StatelessWidget {
  final PortfolioItem item;
  final double price;
  final double value;
  final NumberFormat fmt;
  const _HoldingCard({
    required this.item,
    required this.price,
    required this.value,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Text(item.coinSymbol.substring(0, 1)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.coinName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.coinSymbol,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fmt.format(price)),
                const SizedBox(height: 4),
                Text(
                  '${item.quantity}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  fmt.format(value),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _AddAssetSheet extends StatefulWidget {
  final CoinListController coinCtl;
  const _AddAssetSheet({required this.coinCtl});

  @override
  State<_AddAssetSheet> createState() => _AddAssetSheetState();
}

class _AddAssetSheetState extends State<_AddAssetSheet> {
  final TextEditingController _searchCtl = TextEditingController();
  final TextEditingController _qtyCtl = TextEditingController();
  String? _selectedCoinId;
  String? _selectedCoinName;
  String? _selectedCoinSymbol;

  @override
  void initState() {
    super.initState();
    _searchCtl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    _qtyCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.coinCtl.search(_searchCtl.text);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                AppStrings.addAsset,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchCtl,
                decoration: const InputDecoration(
                  hintText: AppStrings.searchCoin,
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final coin = results[index];
                  final selected = _selectedCoinId == coin.id;
                  return ListTile(
                    title: Text(coin.name),
                    subtitle: Text(coin.symbol),
                    trailing: selected
                        ? const Icon(Icons.check_circle, color: AppColors.accent)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedCoinId = coin.id;
                        _selectedCoinName = coin.name;
                        _selectedCoinSymbol = coin.symbol.toUpperCase();
                      });
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _qtyCtl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        hintText: AppStrings.quantity,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _onSave,
                    child: const Text(AppStrings.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSave() {
    final portfolioCtl = Get.find<PortfolioController>();
    final qty = double.tryParse(_qtyCtl.text);
    if (_selectedCoinId == null || qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select coin and valid quantity')),
      );
      return;
    }
    portfolioCtl.addOrUpdateItem(PortfolioItem(
      coinId: _selectedCoinId!,
      coinSymbol: _selectedCoinSymbol!,
      coinName: _selectedCoinName!,
      quantity: qty,
    ));
    Navigator.of(context).pop();
  }
}


