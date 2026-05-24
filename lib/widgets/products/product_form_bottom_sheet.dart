import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../models/product_model.dart';
import '../../services/storage_service.dart';

const kProductEmojis = [
  '📦',
  '🎧',
  '⌚',
  '👜',
  '👔',
  '🍚',
  '🫒',
  '📱',
  '👟',
  '💄',
  '🍕',
  '☕',
];

const kProductCategories = [
  'Electronics',
  'Fashion',
  'Gadgets',
  'Food',
  'Other',
];

typedef ProductFormSaveCallback = Future<void> Function(ProductModel product);

class ProductFormBottomSheet extends StatefulWidget {
  const ProductFormBottomSheet({
    super.key,
    this.product,
    required this.vendorId,
    required this.vendorName,
    required this.onSave,
  });

  final ProductModel? product;
  final String vendorId;
  final String vendorName;
  final ProductFormSaveCallback onSave;

  static Future<void> showAdd(
    BuildContext context, {
    required String vendorId,
    required String vendorName,
    required ProductFormSaveCallback onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductFormBottomSheet(
        vendorId: vendorId,
        vendorName: vendorName,
        onSave: onSave,
      ),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required ProductModel product,
    required ProductFormSaveCallback onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductFormBottomSheet(
        product: product,
        vendorId: product.vendorId,
        vendorName: product.vendorName,
        onSave: onSave,
      ),
    );
  }

  @override
  State<ProductFormBottomSheet> createState() => _ProductFormBottomSheetState();
}

class _ProductFormBottomSheetState extends State<ProductFormBottomSheet> {
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late String _category;
  late String _emoji;

  XFile? _pickedImage;
  String? _existingImageUrl;
  bool _uploading = false;
  bool _clearImage = false;

  bool get _isEdit => widget.product != null;

  String? get _previewUrl {
    if (_clearImage) return null;
    if (_pickedImage != null) return null;
    return _existingImageUrl;
  }

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
      text: p != null ? p.pricePkr.toStringAsFixed(0) : '',
    );
    _stockCtrl = TextEditingController(text: p?.stock.toString() ?? '');
    _category = p?.category ?? 'Electronics';
    _emoji = p?.imageEmoji ?? '📦';
    if (p?.hasNetworkImage == true) {
      _existingImageUrl = p!.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() {
        _pickedImage = file;
        _clearImage = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not pick image: $e', style: GoogleFonts.inter()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final description = _descCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim());
    final stock = int.tryParse(_stockCtrl.text.trim());

    if (name.isEmpty || price == null || stock == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fill all required fields', style: GoogleFonts.inter()),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _uploading = true);

    try {
      String? imageUrl;
      if (_pickedImage != null) {
        imageUrl = await StorageService.uploadProductImage(
          vendorId: widget.vendorId,
          file: _pickedImage!,
          productId: widget.product?.id,
        );
      } else if (!_clearImage && _existingImageUrl != null) {
        imageUrl = _existingImageUrl;
      } else {
        imageUrl = _emoji;
      }

      final product = ProductModel(
        id: widget.product?.id ?? '',
        vendorId: widget.vendorId,
        vendorName: widget.vendorName,
        name: name,
        category: _category,
        pricePkr: price,
        stock: stock.clamp(0, 99999),
        imageUrl: imageUrl,
        imageEmoji: _emoji,
        description: description.isEmpty
            ? 'Quality product from ${widget.vendorName}.'
            : description,
        createdAt: widget.product?.createdAt,
      );

      await widget.onSave(product);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e', style: GoogleFonts.inter()),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _imagePreview() {
    if (_pickedImage != null) {
      return FutureBuilder<Uint8List>(
        future: _pickedImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              snapshot.data!,
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
            ),
          );
        },
      );
    }

    final url = _previewUrl;
    if (url != null && url.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          url,
          width: double.infinity,
          height: 160,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _emojiPreview(),
        ),
      );
    }

    return _emojiPreview();
  }

  Widget _emojiPreview() {
    return Container(
      height: 160,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(_emoji, style: const TextStyle(fontSize: 64)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: const EdgeInsets.only(top: 48),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  _isEdit ? 'Edit Product' : 'Add Product',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _uploading ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Product photo',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.mutedText,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _imagePreview(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _uploading ? null : _pickImage,
                    icon: const Icon(Icons.upload_rounded, size: 20),
                    label: Text(
                      _pickedImage != null || _previewUrl != null
                          ? 'Change photo'
                          : 'Upload photo',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                if (_pickedImage != null ||
                    (_previewUrl != null && !_clearImage)) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _uploading
                        ? null
                        : () => setState(() {
                              _pickedImage = null;
                              _existingImageUrl = null;
                              _clearImage = true;
                            }),
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: AppColors.danger,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Or pick an emoji fallback',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kProductEmojis.map((e) {
                final selected = e == _emoji;
                return GestureDetector(
                  onTap: _uploading ? null : () => setState(() => _emoji = e),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          selected ? AppColors.primaryLight : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            selected ? AppColors.primary : AppColors.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _field(_nameCtrl, 'Product name', Icons.label_outline_rounded),
            const SizedBox(height: 12),
            _field(
              _descCtrl,
              'Description',
              Icons.notes_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            _field(
              _priceCtrl,
              'Price (PKR)',
              Icons.payments_outlined,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _field(
              _stockCtrl,
              'Stock quantity',
              Icons.inventory_2_outlined,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            Text(
              'Category',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: kProductCategories.contains(_category)
                      ? _category
                      : 'Other',
                  isExpanded: true,
                  items: kProductCategories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: GoogleFonts.inter()),
                        ),
                      )
                      .toList(),
                  onChanged: _uploading ? null : (v) => setState(() => _category = v!),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _uploading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _uploading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEdit ? 'Save Changes' : 'Save Product',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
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
      enabled: !_uploading,
      keyboardType: keyboard,
      maxLines: maxLines,
      style: GoogleFonts.inter(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: AppColors.mutedText),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
