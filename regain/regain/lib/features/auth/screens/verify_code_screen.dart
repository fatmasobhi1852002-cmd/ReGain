import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_logo.dart';
import '../provider/auth_provider.dart';
import 'reset_password_screen.dart';





const _green = Color(0xFF006B2D);
const _bg = Color(0xFFEBFEF0);
const _fieldFill = Color(0xFFE5F8EA);
const _textDark = Color(0xFF1A1C1A);
const _amber = Color(0xFFF5B800);
const _amberSoft = Color(0xFFFFE0A3);

const _codeLength = 6;
const _resendSeconds = 30;

class VerifyCodeScreen extends StatelessWidget {
  final String email;
  const VerifyCodeScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: _VerifyCodeView(email: email),
    );
  }
}

class _VerifyCodeView extends StatefulWidget {
  final String email;
  const _VerifyCodeView({required this.email});

  @override
  State<_VerifyCodeView> createState() => _VerifyCodeViewState();
}

class _VerifyCodeViewState extends State<_VerifyCodeView> {
  String _code = '';
  int _seconds = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_seconds > 0) _seconds--;
        if (_seconds == 0) t.cancel();
      });
    });
  }

  String get _timeText => '00:${_seconds.toString().padLeft(2, '0')}';

  void _onDigit(String d) {
    if (_code.length >= _codeLength) return;
    setState(() => _code += d);
  }

  void _onBackspace() {
    if (_code.isEmpty) return;
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    setState(
      () => _code = digits.length > _codeLength
          ? digits.substring(0, _codeLength)
          : digits,
    );
  }

  Future<void> _submit() async {
    if (_code.length != _codeLength) return;

    final provider = context.read<AuthProvider>();
    final ok = await provider.verify(widget.email, _code);
    if (!mounted) return;

    if (ok) {
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: widget.email),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Something went wrong')),
      );
      setState(() => _code = '');
    }
  }

  Future<void> _resend() async {
    if (_seconds > 0) return;
    setState(() {
      _code = '';
      _startTimer();
    });
    await context.read<AuthProvider>().resend(widget.email);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('A new code has been sent')));
  }

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              const SizedBox(height: 4),

              
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F4E8),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _green.withOpacity(0.15),
                            blurRadius: 28,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 62,
                          height: 62,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_user,
                            color: _green,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 6,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: _amber,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.history,
                          size: 16,
                          color: Color(0xFF5C4200),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                'Verify Code',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'We sent a 6-digit code to',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),

              
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _fieldFill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          widget.email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit, size: 13, color: _green),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_codeLength, _otpBox),
              ),
              const SizedBox(height: 16),

              
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _seconds == 0 ? _resend : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _fieldFill,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule,
                        size: 14,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 6),
                      if (_seconds > 0) ...[
                        const Text(
                          'Resend code in ',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        Text(
                          _timeText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                      ] else
                        const Text(
                          'Resend code',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _green,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Didn't receive an email? Check Spam folder",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
              const SizedBox(height: 16),

              
              Consumer<AuthProvider>(
                builder: (context, provider, _) {
                  final loading = provider.isLoading;
                  final enabled = _code.length == _codeLength && !loading;
                  return Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: enabled
                          ? [
                              BoxShadow(
                                color: _green.withOpacity(0.30),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : null,
                    ),
                    
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _green.withOpacity(0.45),
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: enabled ? _submit : null,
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
                                  'Verify & Proceed',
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

              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: const [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: _amberSoft,
                      child: Icon(
                        Icons.eco,
                        size: 17,
                        color: Color(0xFF5C4200),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Instant 50 Green Points',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Securing your account unlocks zero-waste rewards!',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              
              _numRow(['1', '2', '3']),
              _numRow(['4', '5', '6']),
              _numRow(['7', '8', '9']),
              Row(
                children: [
                  _key(
                    onTap: _paste,
                    child: const Icon(
                      Icons.content_paste,
                      size: 20,
                      color: _textDark,
                    ),
                    color: Colors.transparent,
                  ),
                  _key(
                    onTap: () => _onDigit('0'),
                    child: const Text(
                      '0',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _key(
                    onTap: _onBackspace,
                    child: const Icon(
                      Icons.backspace_outlined,
                      size: 20,
                      color: _textDark,
                    ),
                    color: const Color(0xFFD9EFDF),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _otpBox(int i) {
    final filled = i < _code.length;
    final active = i == _code.length;
    return Container(
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF1FAF4) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: active
            ? Border.all(color: _green.withOpacity(0.5), width: 1.2)
            : null,
        boxShadow: active
            ? [
                BoxShadow(
                  color: _green.withOpacity(0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: filled
          ? Text(
              _code[i],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            )
          : active
          ? Container(width: 2, height: 22, color: _green)
          : Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.black12,
                shape: BoxShape.circle,
              ),
            ),
    );
  }

  Widget _numRow(List<String> digits) => Row(
    children: digits
        .map(
          (d) => _key(
            onTap: () => _onDigit(d),
            child: Text(
              d,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
        )
        .toList(),
  );

  Widget _key({
    required Widget child,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox(height: 50, child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}
