import 'package:flutter/material.dart';

class PlanOption {
  final String key; // 'month' | 'year'
  final String name;
  final String sub;
  final String price;
  final String badge;
  const PlanOption({
    required this.key,
    required this.name,
    required this.sub,
    required this.price,
    required this.badge,
  });
}

const List<PlanOption> kPlans = [
  PlanOption(key: 'month', name: 'Monthly', sub: 'Cancel anytime', price: '\$5.99', badge: ''),
  PlanOption(key: 'year', name: 'Yearly', sub: '\$3.25 / month, billed annually', price: '\$38.99', badge: 'SAVE 46%'),
];

const List<String> kProFeatures = [
  'Unlimited ratings, every day',
  'Category breakdown with the one change that lifts your score',
  "Closet memory — it learns which colours score best on you",
  'Occasion presets: work, date, event, travel',
];

/// Drives the paywall's plan selection and the CTA copy that depends on it.
class PaywallViewModel extends ChangeNotifier {
  String plan = 'year';

  void selectPlan(String key) {
    plan = key;
    notifyListeners();
  }

  String get ctaLabel =>
      plan == 'year' ? 'Start 7 days free — then \$38.99/yr' : 'Start 7 days free — then \$5.99/mo';
}
