class CheckoutException implements Exception {
  CheckoutException(this.message);

  final String message;

  @override
  String toString() => message;

  static String friendlyMessage(Object error) {
    final text = error.toString();
    if (error is CheckoutException) return error.message;

    if (text.contains('Insufficient stock')) {
      final match = RegExp(
        r'Insufficient stock for "([^"]+)"\. Available: (\d+), requested: (\d+)',
      ).firstMatch(text);
      if (match != null) {
        return '${match.group(1)} only has ${match.group(2)} left in stock '
            '(cart has ${match.group(3)}).';
      }
      return 'Some items in your cart are out of stock. Please update quantities.';
    }

    if (text.startsWith('Exception: ')) {
      return text.substring('Exception: '.length);
    }
    if (text.startsWith('CheckoutException: ')) {
      return text.substring('CheckoutException: '.length);
    }

    return 'Could not complete checkout. Please try again.';
  }
}
