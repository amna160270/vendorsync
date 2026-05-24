class TopProductStat {
  final int rank;
  final String emoji;
  final String name;
  final int unitsSold;
  final double revenuePkr;
  final double sharePercent;

  const TopProductStat({
    required this.rank,
    required this.emoji,
    required this.name,
    required this.unitsSold,
    required this.revenuePkr,
    required this.sharePercent,
  });
}
