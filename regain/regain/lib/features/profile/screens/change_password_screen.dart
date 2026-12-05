import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  bool get _longEnough => _password.text.length >= 8;
  bool get _hasNumberAndSymbol =>
      RegExp(r'\d').hasMatch(_password.text) &&
      RegExp(r'[^A-Za-z0-9\s]').hasMatch(_password.text);

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      setState(
          () => _error = 'Sign in with your email to change your password.');
      return;
    }
    final nextPassword = _password.text;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: _current.text),
      );
      await user.updatePassword(nextPassword);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated.')),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _error = switch (error.code) {
              'wrong-password' ||
              'invalid-credential' =>
                'The current password is incorrect.',
              'weak-password' => 'Choose a stronger password.',
              'network-request-failed' =>
                'Check your connection and try again.',
              _ => 'Could not update your password. Please try again.',
            });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Authentication')),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Card(
                color: AppColors.tile,
                elevation: 0,
                child: ListTile(
                  leading:
                      Icon(Icons.shield_outlined, color: AppColors.primary),
                  title: Text('Security Tip'),
                  subtitle: Text(
                      'Choose a strong password that you do not use for other accounts.'),
                ),
              ),
              const SizedBox(height: 24),
              _PasswordField(
                controller: _current,
                label: 'Current Password',
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter your current password'
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.pushNamed(
                          context, AppRoutes.forgotPassword),
                  child: const Text('Forgot your current password?'),
                ),
              ),
              _PasswordField(
                controller: _password,
                label: 'New Password',
                onChanged: (_) => setState(() {}),
                validator: (_) => _longEnough && _hasNumberAndSymbol
                    ? null
                    : 'Check the password requirements below',
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (_longEnough ? .5 : 0) + (_hasNumberAndSymbol ? .5 : 0),
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 20),
              _PasswordField(
                controller: _confirm,
                label: 'Confirm New Password',
                validator: (value) =>
                    value == _password.text && value!.isNotEmpty
                        ? null
                        : 'Passwords must match',
              ),
              const SizedBox(height: 18),
              Card(
                color: AppColors.tile,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      _requirement('At least 8 characters', _longEnough),
                      _requirement('At least 1 number & 1 special character',
                          _hasNumberAndSymbol),
                    ],
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!,
                      style: const TextStyle(color: AppColors.error)),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Updating…' : 'Update Password'),
              ),
            ],
          ),
        ),
      );

  Widget _requirement(String label, bool met) => Row(
        children: [
          Icon(met ? Icons.check_circle : Icons.circle_outlined,
              color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
        ],
      );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.validator,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onChanged: widget.onChanged,
        obscureText: _hidden,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _hidden ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => _hidden = !_hidden),
            icon: Icon(_hidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      );
}
