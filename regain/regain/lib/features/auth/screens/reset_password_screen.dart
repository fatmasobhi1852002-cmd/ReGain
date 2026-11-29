import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_logo.dart';
import '../provider/auth_provider.dart';
import 'login_screen.dart';

String? _validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Password is required';
  if (v.length < 8) return 'Minimum 8 characters';
  if (!v.contains(RegExp(r'[A-Z]'))) return 'Include an uppercase letter';
  if (!v.contains(RegExp(r'[0-9]'))) return 'Include a number';
  return null;
}

String? _validateConfirm(String? v, String original) {
  if (v == null || v.isEmpty) return 'Please confirm your password';
  if (v != original) return 'Passwords do not match';
  return null;
}

int _strength(String v) {
  int s = 0;
  if (v.length >= 8) s++;
  if (v.contains(RegExp(r'[A-Z]'))) s++;
  if (v.contains(RegExp(r'[0-9]'))) s++;
  if (v.contains(RegExp(r'[^A-Za-z0-9]'))) s++;
  return s;
}

const _green = Color(0xFF006B2D);
const _bg = Color(0xFFEBFEF0);
const _fieldFill = Color(0xFFE5F8EA);
const _textDark = Color(0xFF1A1C1A);
const _amber = Color(0xFFF5B800);

class ResetPasswordScreen extends StatelessWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: _ResetPasswordView(email: email),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  final String email;
  const _ResetPasswordView({required this.email});

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AuthProvider>();
    final ok = await provider.reset(widget.email, _passCtrl.text);
    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successfully ✅')),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pass = _passCtrl.text;
    final strength = _strength(pass);
    final hasLength = pass.length >= 8;
    final hasUpperNumber =
        pass.contains(RegExp(r'[A-Z]')) && pass.contains(RegExp(r'[0-9]'));

    Color strengthColor;
    String strengthLabel;
    if (pass.isEmpty) {
      strengthColor = Colors.black26;
      strengthLabel = 'Password strength';
    } else if (strength <= 1) {
      strengthColor = Colors.red;
      strengthLabel = 'Weak password';
    } else if (strength == 2) {
      strengthColor = Colors.orange;
      strengthLabel = 'Fair password';
    } else if (strength == 3) {
      strengthColor = const Color(0xFF4CAF50);
      strengthLabel = 'Good password';
    } else {
      strengthColor = _green;
      strengthLabel = 'Strong password';
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: _textDark,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Row(
          children: [
            const AppLogo(size: 26, borderRadius: 5),
            const SizedBox(width: 8),
            Text(
              'Authentication',
              style: TextStyle(
                color: _textDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 18, color: Colors.black45),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD9EFDF),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 62,
                              height: 62,
                              decoration: const BoxDecoration(
                                color: _green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.lock_reset,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 2,
                          bottom: 8,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: _amber,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.eco,
                              size: 14,
                              color: Color(0xFF5C4200),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Reset Password',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Create a new, strong password that is at least 8 characters long.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, height: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _label('New Password'),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscurePass,
                  validator: _validatePassword,
                  onChanged: (_) => setState(() {}),
                  decoration: _inputDecoration(
                    hint: 'Enter new password',
                    prefix: Icons.lock_outline,
                    suffix: _eye(
                      _obscurePass,
                      () => setState(() => _obscurePass = !_obscurePass),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      strength == 4 && pass.isNotEmpty
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 14,
                      color: strengthColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      strengthLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: strengthColor,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$strength / 4',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(4, (i) {
                    final on = pass.isNotEmpty && i < strength;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                        decoration: BoxDecoration(
                          color: on ? strengthColor : Colors.black12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                _label('Confirm New Password'),
                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _obscureConfirm,
                  validator: (v) => _validateConfirm(v, _passCtrl.text),
                  decoration: _inputDecoration(
                    hint: 'Confirm your new password',
                    prefix: Icons.verified_user_outlined,
                    suffix: _eye(
                      _obscureConfirm,
                      () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _fieldFill,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      _requirement('Minimum 8 characters', hasLength),
                      const SizedBox(height: 8),
                      _requirement(
                        'Includes uppercase and number',
                        hasUpperNumber,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Consumer<AuthProvider>(
                  builder: (context, provider, _) {
                    final loading = provider.isLoading;
                    return Container(
                      width: double.infinity,
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: _green.withOpacity(0.30),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Reset Password',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward, size: 18),
                                ],
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.lock_outline, size: 13, color: Colors.black45),
                    SizedBox(width: 6),
                    Text(
                      'Active sessions will stay protected',
                      style: TextStyle(fontSize: 11, color: Colors.black45),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Row(
          children: [
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 6),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      );

  Widget _requirement(String text, bool ok) => Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: ok ? const Color(0xFFCDEBD6) : Colors.black12,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check,
                size: 13, color: ok ? _green : Colors.black38),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style:
                TextStyle(fontSize: 12, color: ok ? _textDark : Colors.black54),
          ),
        ],
      );

  Widget _eye(bool obscure, VoidCallback onTap) => IconButton(
        icon: Icon(
          obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: Colors.black45,
          size: 20,
        ),
        onPressed: onTap,
      );

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefix,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: c, width: w),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38),
      prefixIcon: Icon(prefix, color: Colors.black54, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: border(Colors.transparent, 0),
      enabledBorder: border(Colors.transparent, 0),
      focusedBorder: border(_green, 1.5),
      errorBorder: border(Colors.red, 1),
      focusedErrorBorder: border(Colors.red, 1.5),
    );
  }
}
