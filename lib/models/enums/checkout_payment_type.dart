enum CheckoutPaymentType {
  cod,
  easypaisa,
  jazzCash,
  card;

  String get label {
    switch (this) {
      case CheckoutPaymentType.cod:
        return 'Cash on Delivery';
      case CheckoutPaymentType.easypaisa:
        return 'EasyPaisa';
      case CheckoutPaymentType.jazzCash:
        return 'JazzCash';
      case CheckoutPaymentType.card:
        return 'Card';
    }
  }

  bool get available => this != CheckoutPaymentType.card;
}
