enum PaymentMethod {
  cash,
  easypaisa,
  jazzCash;

  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.easypaisa:
        return 'EasyPaisa';
      case PaymentMethod.jazzCash:
        return 'JazzCash';
    }
  }
}
