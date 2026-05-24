import 'package:flutter/material.dart';
import '../models/dashboard_stat.dart';
import 'app_card.dart';

class StatCard extends StatelessWidget {
  final DashboardStat stat;

  const StatCard({super.key, required this.stat});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: stat.color.withValues(alpha: 0.12),
            child: Icon(stat.icon, color: stat.color),
          ),
          const Spacer(),
          Text(stat.title, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 4),
          Text(
            stat.value,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            stat.change,
            style: const TextStyle(
              color: Color(0xFF16C784),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}