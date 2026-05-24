class ProductEmojiUtils {
  ProductEmojiUtils._();

  static const _byName = {
    'Wireless Earbuds Pro': '🎧',
    'Smart Watch Series 5': '⌚',
    'Khaddar Kurta': '👗',
    'Basmati Rice 5kg': '🍚',
    'Organic Honey 500g': '🍯',
    'Vitamin C Serum': '💄',
    'Running Shoes Pro': '👟',
    'LED Desk Lamp': '💡',
  };

  static String forProduct(String name) => _byName[name] ?? '📦';
}
