import 'package:flutter/material.dart';

class HistoryEntry {
  final String score;
  final String day;
  const HistoryEntry({required this.score, required this.day});
}

const List<HistoryEntry> kDemoHistory = [
  HistoryEntry(score: '8.4', day: 'TUE'),
  HistoryEntry(score: '7.9', day: 'MON'),
  HistoryEntry(score: '9.1', day: 'SUN'),
  HistoryEntry(score: '6.8', day: 'SAT'),
  HistoryEntry(score: '8.2', day: 'FRI'),
  HistoryEntry(score: '7.4', day: 'THU'),
  HistoryEntry(score: '8.8', day: 'WED'),
  HistoryEntry(score: '7.1', day: 'TUE'),
  HistoryEntry(score: '8.0', day: 'MON'),
];

/// Drives the history/trends screen: switchable 7d / 30d / All range,
/// average + delta, and the sparkline bar heights — ported from the
/// design's `sparkVals` / period logic.
class HistoryViewModel extends ChangeNotifier {
  String period = '30d';

  void setPeriod(String value) {
    period = value;
    notifyListeners();
  }

  String get average => period == '7d' ? '8.0' : '7.8';
  String get delta => period == '7d' ? '+0.4' : '+0.9';

  List<double> get sparkValues => period == '7d'
      ? [7.2, 8.0, 6.8, 8.4, 9.0, 8.1, 8.4]
      : [6.4, 7.1, 6.8, 7.9, 7.4, 8.2, 8.0, 8.6, 8.1, 8.4];
}
