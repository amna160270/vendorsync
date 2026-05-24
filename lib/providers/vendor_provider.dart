import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/seed/admin_seed_data.dart';
import '../models/admin_activity_model.dart';
import '../models/analytics_point.dart';
import '../models/enums/vendor_status.dart';
import '../models/payout_record_model.dart';
import '../models/vendor_model.dart';
import '../models/vendor_rank_model.dart';
import '../services/vendor_service.dart';

class VendorProvider extends ChangeNotifier {
  final _uuid = const Uuid();

  final List<VendorModel> _vendors = [];
  final List<PayoutRecordModel> _payoutHistory =
      List<PayoutRecordModel>.from(AdminSeedData.initialPayoutHistory());
  List<AdminActivityModel> _activities =
      List<AdminActivityModel>.from(AdminSeedData.initialActivities());
  List<AnalyticsPoint> _platformRevenue30 =
      AdminSeedData.platformRevenue30Days();

  bool _isLoading = false;
  String? _lastError;

  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  List<VendorModel> get vendors => List.unmodifiable(_vendors);

  List<VendorModel> get featuredVendors =>
      _vendors.where((v) => v.isActive).toList();

  List<PayoutRecordModel> get payoutHistory =>
      List.unmodifiable(_payoutHistory);

  List<AdminActivityModel> get activities =>
      List.unmodifiable(_activities);

  List<AnalyticsPoint> get platformRevenue30Days =>
      List.unmodifiable(_platformRevenue30);

  int get pendingVendorCount =>
      _vendors.where((v) => v.status == VendorStatus.pending).length;

  int get activeVendorCount =>
      _vendors.where((v) => v.status == VendorStatus.active).length;

  double get platformGmv =>
      _vendors.fold<double>(0, (s, v) => s + v.revenuePkr);

  double get platformGmvGrowth => AdminSeedData.platformGmvGrowthPercent;

  int get totalOrders =>
      _vendors.fold<int>(0, (s, v) => s + v.orderCount);

  double get commissionEarned => _vendors.fold<double>(
        0,
        (s, v) => s + (v.revenuePkr * v.commissionRate / 100),
      );

  double get pendingPayoutsTotal => _vendors
      .where((v) => v.walletBalancePkr > 0 && v.status == VendorStatus.active)
      .fold<double>(0, (s, v) => s + v.walletBalancePkr);

  double get processedThisMonth => _payoutHistory
      .where(
        (p) =>
            p.isProcessed &&
            p.processedAt.month == DateTime.now().month &&
            p.processedAt.year == DateTime.now().year,
      )
      .fold<double>(0, (s, p) => s + p.amountPkr);

  double get commissionHeld => commissionEarned * 0.18;

  Map<String, double> get commissionByCategory =>
      AdminSeedData.commissionByCategory;

  List<VendorRankModel> get topVendors {
    final sorted = List<VendorModel>.from(_vendors)
      ..sort((a, b) => b.revenuePkr.compareTo(a.revenuePkr));
    return sorted
        .take(5)
        .toList()
        .asMap()
        .entries
        .map(
          (e) => VendorRankModel(
            rank: e.key + 1,
            vendorId: e.value.id,
            shopName: e.value.name,
            logoEmoji: e.value.logoEmoji,
            revenuePkr: e.value.revenuePkr,
            orderCount: e.value.orderCount,
            status: e.value.status,
          ),
        )
        .toList();
  }

  VendorModel? vendorById(String id) {
    try {
      return _vendors.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  List<VendorModel> vendorsByStatus(VendorStatus? filter) {
    if (filter == null) return vendors;
    return _vendors.where((v) => v.status == filter).toList();
  }

  Future<void> loadVendors() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final list = await VendorService.fetchVendors();
      _vendors
        ..clear()
        ..addAll(list);
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void approveVendor(String id) {
    _updateVendorStatus(id, VendorStatus.active);
    _prependActivity(
      AdminActivityModel(
        id: _uuid.v4(),
        type: AdminActivityType.vendorJoined,
        title: '${vendorById(id)?.name ?? 'Vendor'} approved',
        subtitle: 'Now active on marketplace',
        at: DateTime.now(),
      ),
    );
  }

  void suspendVendor(String id) {
    _updateVendorStatus(id, VendorStatus.suspended);
    _prependActivity(
      AdminActivityModel(
        id: _uuid.v4(),
        type: AdminActivityType.vendorJoined,
        title: '${vendorById(id)?.name ?? 'Vendor'} suspended',
        subtitle: 'Store hidden from customers',
        at: DateTime.now(),
      ),
    );
  }

  void deleteVendor(String id) {
    final index = _vendors.indexWhere((v) => v.id == id);
    if (index < 0) return;
    _vendors.removeAt(index);
    notifyListeners();

    VendorService.deleteVendor(id).catchError((_) {
      loadVendors();
    });
  }

  void updateCommission(String id, double rate) {
    final clamped = rate.clamp(0, 50).toDouble();
    final index = _vendors.indexWhere((v) => v.id == id);
    if (index < 0) return;
    _vendors[index] = _vendors[index].copyWith(commissionRate: clamped);
    notifyListeners();

    VendorService.updateCommission(vendorId: id, rate: clamped).then((updated) {
      _replaceVendor(updated);
    }).catchError((_) {});
  }

  bool processPayout(String vendorId) {
    final index = _vendors.indexWhere((v) => v.id == vendorId);
    if (index < 0) return false;
    final vendor = _vendors[index];
    if (vendor.walletBalancePkr <= 0 || vendor.status != VendorStatus.active) {
      return false;
    }

    final amount = vendor.walletBalancePkr;
    _vendors[index] = vendor.copyWith(
      walletBalancePkr: 0,
      lastPayoutDate: DateTime.now(),
    );

    _payoutHistory.insert(
      0,
      PayoutRecordModel(
        id: 'pay_${_uuid.v4().substring(0, 8)}',
        vendorId: vendor.id,
        vendorName: vendor.name,
        amountPkr: amount,
        processedAt: DateTime.now(),
      ),
    );

    _prependActivity(
      AdminActivityModel(
        id: _uuid.v4(),
        type: AdminActivityType.payoutProcessed,
        title: 'Payout processed',
        subtitle: '${vendor.name} · PKR ${amount.toStringAsFixed(0)}',
        at: DateTime.now(),
      ),
    );
    notifyListeners();

    () async {
      try {
        await VendorService.updateWalletBalance(
          vendorId: vendorId,
          balance: 0,
        );
      } catch (_) {}
    }();
    return true;
  }

  int processAllPayouts() {
    var count = 0;
    for (final v in List<VendorModel>.from(_vendors)) {
      if (v.walletBalancePkr > 0 && v.status == VendorStatus.active) {
        if (processPayout(v.id)) count++;
      }
    }
    return count;
  }

  void _updateVendorStatus(String id, VendorStatus status) {
    final index = _vendors.indexWhere((v) => v.id == id);
    if (index < 0) return;
    _vendors[index] = _vendors[index].copyWith(status: status);
    notifyListeners();

    VendorService.updateStatus(vendorId: id, status: status).then((updated) {
      _replaceVendor(updated);
    }).catchError((_) {
      loadVendors();
    });
  }

  void _replaceVendor(VendorModel updated) {
    final index = _vendors.indexWhere((v) => v.id == updated.id);
    if (index < 0) {
      _vendors.insert(0, updated);
    } else {
      _vendors[index] = updated;
    }
    notifyListeners();
  }

  void _prependActivity(AdminActivityModel activity) {
    _activities.insert(0, activity);
    if (_activities.length > 20) {
      _activities = _activities.take(20).toList();
    }
  }

  Future<void> refresh() async {
    await loadVendors();
    _platformRevenue30 = AdminSeedData.platformRevenue30Days();
    notifyListeners();
  }
}
