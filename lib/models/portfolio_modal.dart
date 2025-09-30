import 'package:gopal_interview_knovator/models/portfolio_item_modal.dart';


class Portfolio {
  final List<PortfolioItem> items;

  const Portfolio({required this.items});

  factory Portfolio.empty() => const Portfolio(items: []);

  Portfolio addOrUpdate(PortfolioItem item) {
    final List<PortfolioItem> updated = List.of(items);
    final index = updated.indexWhere((e) => e.coinId == item.coinId);
    if (index >= 0) {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + item.quantity,
      );
    } else {
      updated.add(item);
    }
    return Portfolio(items: updated);
  }

  Portfolio removeById(String coinId) {
    final updated = items.where((e) => e.coinId != coinId).toList();
    return Portfolio(items: updated);
  }

  factory Portfolio.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return Portfolio(items: list);
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
  };
}


