enum AnalyticsDateRange {
  week,
  month,
  year;

  String get label {
    switch (this) {
      case AnalyticsDateRange.week:
        return 'This Week';
      case AnalyticsDateRange.month:
        return 'This Month';
      case AnalyticsDateRange.year:
        return 'This Year';
    }
  }
}
