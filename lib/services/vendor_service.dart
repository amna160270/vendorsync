import '../models/enums/vendor_status.dart';
import '../models/vendor_model.dart';
import 'supabase_service.dart';

class VendorService {
  VendorService._();

  static const _select =
      'id, user_id, shop_name, category, status, commission_rate, wallet_balance, created_at, profiles(full_name)';

  static Future<List<VendorModel>> fetchVendors() async {
    final rows = await supabase
        .from('vendors')
        .select(_select)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => VendorModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  static Future<VendorModel> createVendor({
    required String userId,
    required String shopName,
    required String category,
    VendorStatus status = VendorStatus.pending,
  }) async {
    final row = await supabase
        .from('vendors')
        .insert({
          'user_id': userId,
          'shop_name': shopName.trim(),
          'category': category.trim(),
          'status': status.name,
        })
        .select(_select)
        .single();

    return VendorModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<VendorModel?> fetchVendorByUserId(String userId) async {
    final row = await supabase
        .from('vendors')
        .select(_select)
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) return null;
    return VendorModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<VendorModel> updateStatus({
    required String vendorId,
    required VendorStatus status,
  }) async {
    final row = await supabase
        .from('vendors')
        .update({'status': status.name})
        .eq('id', vendorId)
        .select(_select)
        .single();

    return VendorModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<VendorModel> updateCommission({
    required String vendorId,
    required double rate,
  }) async {
    final row = await supabase
        .from('vendors')
        .update({'commission_rate': rate})
        .eq('id', vendorId)
        .select(_select)
        .single();

    return VendorModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<void> deleteVendor(String vendorId) async {
    await supabase.from('vendors').delete().eq('id', vendorId);
  }

  static Future<VendorModel> updateWalletBalance({
    required String vendorId,
    required double balance,
  }) async {
    final row = await supabase
        .from('vendors')
        .update({'wallet_balance': balance})
        .eq('id', vendorId)
        .select(_select)
        .single();

    return VendorModel.fromJson(Map<String, dynamic>.from(row));
  }
}
