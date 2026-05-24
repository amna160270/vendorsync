import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/enums/checkout_payment_type.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/order_provider.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, this.onContinueShopping});

  final VoidCallback? onContinueShopping;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _cities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Peshawar',
  ];

  int _step = 0;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _walletCtrl = TextEditingController();
  String _city = 'Karachi';
  bool _saveAddress = true;
  CheckoutPaymentType _payment = CheckoutPaymentType.cod;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl.text = user?.name ?? '';
    _phoneCtrl.text = user?.phone ?? '';
    _city = user?.city ?? 'Karachi';
    if (!_cities.contains(_city)) _city = _cities.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _walletCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty ||
          _phoneCtrl.text.trim().isEmpty ||
          _addressCtrl.text.trim().isEmpty) {
        _snack('Please fill all address fields');
        return;
      }
    }
    if (_step == 1) {
      if ((_payment == CheckoutPaymentType.easypaisa ||
              _payment == CheckoutPaymentType.jazzCash) &&
          _walletCtrl.text.trim().length < 11) {
        _snack('Enter valid mobile number');
        return;
      }
    }
    setState(() => _step++);
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.inter(color: Colors.white),
        ),
        backgroundColor: isError ? const Color(0xFF7F1D1D) : null,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: isError ? 5 : 3),
      ),
    );
  }

  Future<void> _placeOrder() async {
    setState(() => _placing = true);
    final cart = context.read<CartProvider>();
    final catalog = context.read<CatalogProvider>();
    final orders = context.read<OrderProvider>();

    final orderId = await orders.placeCustomerCheckout(
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _city,
      paymentMethod: _payment == CheckoutPaymentType.cod
          ? _payment.label
          : '${_payment.label} (${_walletCtrl.text.trim()})',
      itemsByVendor: cart.itemsByVendor,
      deliveryFeeTotal: cart.deliveryFee,
      discountTotal: cart.discountAmount,
    );

    if (!mounted) return;

    if (orderId == null) {
      setState(() => _placing = false);
      final message = orders.lastError ?? 'Could not place order. Try again.';
      _snack(message, isError: true);
      await cart.loadCart();
      await catalog.loadProducts();
      return;
    }

    final clearError = await cart.clear();
    if (clearError != null && mounted) {
      _snack(clearError);
    }

    await catalog.loadProducts();

    if (!mounted) return;
    setState(() => _placing = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(
          orderId: orderId,
          onContinueShopping: widget.onContinueShopping,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Checkout', style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Column(
        children: [
          _StepIndicator(current: _step),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _step == 0
                  ? _AddressStep(
                      nameCtrl: _nameCtrl,
                      phoneCtrl: _phoneCtrl,
                      addressCtrl: _addressCtrl,
                      city: _city,
                      cities: _cities,
                      saveAddress: _saveAddress,
                      onCity: (c) => setState(() => _city = c),
                      onSave: (v) => setState(() => _saveAddress = v),
                    )
                  : _step == 1
                      ? _PaymentStep(
                          payment: _payment,
                          walletCtrl: _walletCtrl,
                          cart: cart,
                          onPayment: (p) => setState(() => _payment = p),
                        )
                      : _ConfirmStep(
                          cart: cart,
                          name: _nameCtrl.text,
                          phone: _phoneCtrl.text,
                          address: _addressCtrl.text,
                          city: _city,
                          payment: _payment,
                          wallet: _walletCtrl.text,
                        ),
            ),
          ),
          _BottomBar(
            step: _step,
            placing: _placing,
            onBack: _step > 0 ? () => setState(() => _step--) : null,
            onNext: _step < 2 ? _next : _placeOrder,
            nextLabel: _step < 2 ? 'Continue' : 'Place Order',
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['Address', 'Payment', 'Confirm'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: List.generate(3, (i) {
          final active = i <= current;
          final isCurrent = i == current;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.border,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: GoogleFonts.inter(
                              color: active ? Colors.white : AppColors.mutedText,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[i],
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w500,
                          color: isCurrent ? AppColors.primary : AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < 2)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: i < current ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _AddressStep extends StatelessWidget {
  const _AddressStep({
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.addressCtrl,
    required this.city,
    required this.cities,
    required this.saveAddress,
    required this.onCity,
    required this.onSave,
  });

  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController addressCtrl;
  final String city;
  final List<String> cities;
  final bool saveAddress;
  final ValueChanged<String> onCity;
  final ValueChanged<bool> onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Address',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        _field(nameCtrl, 'Full name', Icons.person_outline),
        const SizedBox(height: 12),
        _field(phoneCtrl, 'Phone (+92)', Icons.phone_outlined,
            keyboard: TextInputType.phone),
        const SizedBox(height: 12),
        _field(addressCtrl, 'Full address', Icons.home_outlined, maxLines: 2),
        const SizedBox(height: 12),
        Text('City', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: city,
              isExpanded: true,
              items: cities
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => onCity(v!),
            ),
          ),
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          value: saveAddress,
          onChanged: (v) => onSave(v ?? false),
          activeColor: AppColors.primary,
          title: Text('Save address for next time',
              style: GoogleFonts.inter(fontSize: 14)),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.payment,
    required this.walletCtrl,
    required this.cart,
    required this.onPayment,
  });

  final CheckoutPaymentType payment;
  final TextEditingController walletCtrl;
  final CartProvider cart;
  final ValueChanged<CheckoutPaymentType> onPayment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        ...CheckoutPaymentType.values.map((p) {
          final enabled = p.available;
          final selected = payment == p;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Opacity(
              opacity: enabled ? 1 : 0.45,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: enabled ? () => onPayment(p) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.label,
                                  style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700)),
                              if (p == CheckoutPaymentType.card)
                                Text(
                                  'Coming soon',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        if (payment == CheckoutPaymentType.easypaisa ||
            payment == CheckoutPaymentType.jazzCash) ...[
          const SizedBox(height: 8),
          TextField(
            controller: walletCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: '${payment.label} mobile number',
              prefixIcon: const Icon(Icons.phone_android, color: AppColors.primary),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        _OrderSummaryCard(cart: cart),
      ],
    );
  }
}

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({
    required this.cart,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.payment,
    required this.wallet,
  });

  final CartProvider cart;
  final String name;
  final String phone;
  final String address;
  final String city;
  final CheckoutPaymentType payment;
  final String wallet;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order Review',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        ...cart.itemsByVendor.entries.map((e) {
          final items = e.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  items.first.product.vendorName,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...items.map(
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Text('${i.quantity}x ', style: GoogleFonts.inter()),
                        Expanded(child: Text(i.product.name)),
                        Text(CurrencyUtils.format(i.lineTotal),
                            style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        _infoBlock('Delivery', '$name\n$phone\n$address, $city'),
        _infoBlock(
          'Payment',
          payment == CheckoutPaymentType.cod
              ? payment.label
              : '${payment.label} · $wallet',
        ),
        const SizedBox(height: 12),
        _OrderSummaryCard(cart: cart),
      ],
    );
  }

  Widget _infoBlock(String title, String body) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(body, style: GoogleFonts.inter(color: AppColors.mutedText)),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkText,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _row('Items', CurrencyUtils.format(cart.itemsSubtotal)),
          _row('Delivery', CurrencyUtils.format(cart.deliveryFee)),
          if (cart.discountAmount > 0)
            _row('Discount', '-${CurrencyUtils.format(cart.discountAmount)}',
                color: AppColors.primary),
          Divider(color: Colors.white.withValues(alpha: 0.24)),
          _row('Total', CurrencyUtils.format(cart.checkoutTotal), bold: true),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(l, style: GoogleFonts.inter(color: Colors.white70)),
          const Spacer(),
          Text(
            v,
            style: GoogleFonts.inter(
              color: color ?? Colors.white,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.step,
    required this.placing,
    required this.onNext,
    this.onBack,
    required this.nextLabel,
  });

  final int step;
  final bool placing;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (onBack != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: placing ? null : onBack,
                  child: const Text('Back'),
                ),
              ),
            if (onBack != null) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: placing ? null : onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: placing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          nextLabel,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
