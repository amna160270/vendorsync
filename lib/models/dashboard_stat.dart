import 'package:flutter/material.dart';

class DashboardStat {
  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color color;

  const DashboardStat({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
  });
}
