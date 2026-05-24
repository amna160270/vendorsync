import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../models/enums/user_role.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../services/vendor_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._storage);

  final LocalStorageService _storage;

  UserModel? _user;
  bool _isLoading = false;
  String? _lastError;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  UserRole? get role => _user?.role;
  String? get lastError => _lastError;

  Future<void> restoreSession() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      await _storage.init();

      Session? session;
      try {
        session = Supabase.instance.client.auth.currentSession;
        if (session == null) {
          _user = null;
          await _clearLocalSession();
          return;
        }
      } catch (_) {
        _user = null;
        await _clearLocalSession();
        return;
      }

      await _loadProfile(session.user);
    } catch (e) {
      _user = null;
      _lastError = _messageFrom(e);
      await _clearLocalSession();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// `needsEmailConfirmation` is true when sign-up succeeded but session is absent.
  Future<({bool success, bool needsEmailConfirmation})> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String? shopName,
    String? shopCategory,
  }) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final response = await supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'role': role.name,
          if (role == UserRole.vendor && shopName != null)
            'shop_name': shopName.trim(),
          if (role == UserRole.vendor && shopCategory != null)
            'shop_category': shopCategory.trim(),
        },
      );

      final authUser = response.user;
      if (authUser == null) {
        _lastError = 'Sign up failed. Please try again.';
        return (success: false, needsEmailConfirmation: false);
      }

      if (response.session == null) {
        return (success: true, needsEmailConfirmation: true);
      }

      await supabase.from('profiles').update({
        'full_name': fullName.trim(),
        'email': email.trim(),
        'role': role.name,
      }).eq('id', authUser.id);

      if (role == UserRole.vendor) {
        await _createVendorIfNeeded(
          authUser.id,
          shopName: shopName,
          shopCategory: shopCategory,
          userMetadata: authUser.userMetadata,
        );
      }

      await _loadProfile(authUser);

      await _storage.setString(AppConstants.prefAuthUser, _user!.email);
      await _storage.setString(AppConstants.prefAuthRole, _user!.role.name);

      return (success: true, needsEmailConfirmation: false);
    } on AuthException catch (e) {
      _lastError = e.message;
      _user = null;
      return (success: false, needsEmailConfirmation: false);
    } catch (e) {
      _lastError = _messageFrom(e);
      _user = null;
      return (success: false, needsEmailConfirmation: false);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    UserRole? asRole,
  }) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        _lastError = 'Sign in failed. Please try again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _loadProfile(authUser, expectedRole: asRole);

      await _storage.setString(AppConstants.prefAuthUser, _user!.email);
      await _storage.setString(AppConstants.prefAuthRole, _user!.role.name);

      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _lastError = e.message;
    } catch (e) {
      _lastError = _messageFrom(e);
    }

    _user = null;
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (_) {}
    _user = null;
    _lastError = null;
    await _clearLocalSession();
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? phone, String? city}) async {
    if (_user == null) return;

    if (name != null && name.trim().isNotEmpty) {
      await supabase
          .from('profiles')
          .update({'full_name': name.trim()})
          .eq('id', _user!.id);
    }

    _user = _user!.copyWith(
      name: name ?? _user!.name,
      phone: phone ?? _user!.phone,
      city: city ?? _user!.city,
    );
    notifyListeners();
  }

  Future<void> _loadProfile(
    User authUser, {
    UserRole? expectedRole,
  }) async {
    final row = await supabase
        .from('profiles')
        .select('id, email, role, full_name')
        .eq('id', authUser.id)
        .maybeSingle();

    if (row == null) {
      throw Exception(
        'No profile found for this account. Run supabase/schema.sql and '
        'ensure the profiles row exists (or sign up again).',
      );
    }

    final profileRole = UserRole.fromString(row['role'] as String? ?? 'customer');

    if (expectedRole != null && profileRole != expectedRole) {
      await supabase.auth.signOut();
      throw Exception(
        'This account is registered as ${profileRole.label}, not ${expectedRole.label}.',
      );
    }

    String? vendorId;
    if (profileRole == UserRole.vendor) {
      await _createVendorIfNeeded(
        authUser.id,
        userMetadata: authUser.userMetadata,
      );
      final vendorRow = await supabase
          .from('vendors')
          .select('id')
          .eq('user_id', authUser.id)
          .maybeSingle();
      vendorId = vendorRow?['id'] as String?;
    }

    _user = UserModel(
      id: authUser.id,
      name: (row['full_name'] as String?)?.trim().isNotEmpty == true
          ? row['full_name'] as String
          : _nameFromEmail(row['email'] as String? ?? authUser.email),
      email: row['email'] as String? ?? authUser.email ?? '',
      phone: authUser.phone ?? '',
      city: 'Karachi',
      role: profileRole,
      vendorId: vendorId,
    );
  }

  Future<void> _createVendorIfNeeded(
    String userId, {
    String? shopName,
    String? shopCategory,
    Map<String, dynamic>? userMetadata,
  }) async {
    final existing = await VendorService.fetchVendorByUserId(userId);
    if (existing != null) return;

    final meta = userMetadata ?? {};
    final name = (shopName ?? meta['shop_name'] as String?)?.trim();
    final category =
        (shopCategory ?? meta['shop_category'] as String?)?.trim() ?? 'Other';

    if (name == null || name.isEmpty) return;

    await VendorService.createVendor(
      userId: userId,
      shopName: name,
      category: category,
    );
  }

  Future<void> _clearLocalSession() async {
    await _storage.remove(AppConstants.prefAuthUser);
    await _storage.remove(AppConstants.prefAuthRole);
  }

  String _nameFromEmail(String? email) {
    if (email == null || !email.contains('@')) return 'User';
    return email.split('@').first;
  }

  String _messageFrom(Object e) {
    if (e is AuthException) return e.message;
    final text = e.toString();
    if (text.startsWith('Exception: ')) {
      return text.substring('Exception: '.length);
    }
    return text;
  }
}
