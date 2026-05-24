import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/routing/role_home.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../models/enums/user_role.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/products/product_form_bottom_sheet.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _shopNameController = TextEditingController();

  UserRole _selectedRole = UserRole.customer;
  String _shopCategory = kProductCategories.first;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _shopNameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (name.isEmpty) {
      _showMessage('Please enter your full name', isError: true);
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showMessage('Please enter a valid email', isError: true);
      return;
    }
    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters', isError: true);
      return;
    }
    if (password != confirm) {
      _showMessage('Passwords do not match', isError: true);
      return;
    }
    if (_selectedRole == UserRole.vendor) {
      if (_shopNameController.text.trim().isEmpty) {
        _showMessage('Please enter your shop name', isError: true);
        return;
      }
    }

    final auth = context.read<AuthProvider>();
    final result = await auth.register(
      fullName: name,
      email: email,
      password: password,
      role: _selectedRole,
      shopName: _selectedRole == UserRole.vendor
          ? _shopNameController.text.trim()
          : null,
      shopCategory:
          _selectedRole == UserRole.vendor ? _shopCategory : null,
    );

    if (!mounted) return;

    if (!result.success) {
      _showMessage(
        auth.lastError ?? 'Registration failed. Please try again.',
        isError: true,
      );
      return;
    }

    if (result.needsEmailConfirmation) {
      _showMessage(
        'Account created! Check your email to confirm, then sign in.',
        isError: false,
      );
      Navigator.pop(context);
      return;
    }

    _showMessage('Welcome to VendorSync!', isError: false);
    _navigateToHome(auth.role ?? _selectedRole);
  }

  void _navigateToHome(UserRole role) {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => homeScreenForRole(role),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
      (_) => false,
    );
  }

  void _showMessage(String text, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: isError
            ? const Color(0xFF7F1D1D)
            : const Color(0xFF065F46),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: auth.isLoading ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create Account',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Join VendorSync marketplace — Lahore, Karachi & beyond',
                  style: GoogleFonts.inter(
                    color: Colors.white54,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Account type',
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _RoleSelector(
                  selected: _selectedRole,
                  onChanged: auth.isLoading
                      ? null
                      : (role) => setState(() => _selectedRole = role),
                ),
                if (_selectedRole == UserRole.vendor) ...[
                  const SizedBox(height: 24),
                  _RegisterTextField(
                    controller: _shopNameController,
                    hint: 'Shop name',
                    icon: Icons.storefront_outlined,
                    textInputAction: TextInputAction.next,
                    enabled: !auth.isLoading,
                  ),
                  const SizedBox(height: 16),
                  _VendorCategoryField(
                    value: _shopCategory,
                    enabled: !auth.isLoading,
                    onChanged: (value) =>
                        setState(() => _shopCategory = value),
                  ),
                ],
                const SizedBox(height: 24),
                _RegisterTextField(
                  controller: _nameController,
                  hint: 'Full name',
                  icon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  enabled: !auth.isLoading,
                ),
                const SizedBox(height: 16),
                _RegisterTextField(
                  controller: _emailController,
                  hint: 'Email address',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !auth.isLoading,
                ),
                const SizedBox(height: 16),
                _RegisterTextField(
                  controller: _passwordController,
                  hint: 'Password (min. 6 characters)',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  enabled: !auth.isLoading,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white54,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _RegisterTextField(
                  controller: _confirmPasswordController,
                  hint: 'Confirm password',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  enabled: !auth.isLoading,
                  onSubmitted: (_) => _handleRegister(),
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white54,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: AppDecorations.buttonHeight,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _handleRegister,
                    style: AppDecorations.primaryButton.copyWith(
                      shadowColor: WidgetStatePropertyAll(
                        AppColors.primary.withValues(alpha: 0.35),
                      ),
                      elevation: const WidgetStatePropertyAll(4),
                    ),
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: auth.isLoading ? null : () => Navigator.pop(context),
                    child: Text(
                      'Already have an account? Sign in',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.selected,
    required this.onChanged,
  });

  final UserRole selected;
  final ValueChanged<UserRole>? onChanged;

  @override
  Widget build(BuildContext context) {
    const roles = UserRole.values;

    return LayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = constraints.maxWidth - 8;
        final slotWidth = innerWidth / roles.length;
        final index = roles.indexOf(selected);

        return Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: AppDecorations.anim,
                curve: AppDecorations.animCurve,
                left: 4 + index * slotWidth,
                width: slotWidth,
                top: 4,
                bottom: 4,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.45),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: roles.map((role) {
                  final isActive = role == selected;
                  return Expanded(
                    child: GestureDetector(
                      onTap: onChanged == null ? null : () => onChanged!(role),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.45),
                          ),
                          child: Text(role.label),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VendorCategoryField extends StatelessWidget {
  const _VendorCategoryField({
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          iconEnabledColor: const Color(0xFF16C784),
          style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
          items: kProductCategories
              .map(
                (c) => DropdownMenuItem(
                  value: c,
                  child: Text(c),
                ),
              )
              .toList(),
          onChanged: enabled ? (v) { if (v != null) onChanged(v); } : null,
        ),
      ),
    );
  }
}

class _RegisterTextField extends StatelessWidget {
  const _RegisterTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.suffix,
    this.enabled = true,
    this.onSubmitted,
  });

  static const _fieldBg = Color(0xFF1E293B);
  static const _fieldBorder = Color(0xFF334155);
  static const _cursorColor = Color(0xFF16C784);
  static const _inputStyle = TextStyle(color: Colors.white, fontSize: 16);
  static const _hintStyle = TextStyle(color: Colors.white54);

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? suffix;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  static final _outlineBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: _fieldBorder, width: 1),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: _inputStyle,
      cursorColor: _cursorColor,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: _hintStyle,
        filled: true,
        fillColor: _fieldBg,
        prefixIcon: Icon(icon, color: _cursorColor, size: 22),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: _outlineBorder,
        enabledBorder: _outlineBorder,
        focusedBorder: _outlineBorder.copyWith(
          borderSide: const BorderSide(color: _cursorColor, width: 1),
        ),
      ),
    );
  }
}
