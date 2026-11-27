import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/nav_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_logo.dart';
import '../provider/auth_provider.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';




String? _validateEmail(String? v) {
  if (v == null || v.trim().isEmpty)
    return 'Email is required';
  final ok = RegExp(
          r'^[\w.+-]+@[\w-]+\.[\w.-]+$')
      .hasMatch(v.trim());
  if (!ok)
    return 'Enter a valid email address';
  return null;
}

String? _validatePassword(String? v) {
  if (v == null || v.isEmpty)
    return 'Password is required';
  if (v.length < 6)
    return 'Password must be at least 6 characters';
  return null;
}





const _green = Color(
    0xFF006B2D); 
const _bg = Color(
    0xFFEBFEF0); 
const _cream = Color(
    0xFFF6F3D6); 
const _amber = Color(0xFFF5B800);
const _textDark = Color(0xFF1A1C1A);

class LoginScreen
    extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const _LoginView(),
    );
  }
}

class _LoginView
    extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() =>
      _LoginViewState();
}

class _LoginViewState
    extends State<_LoginView> {
  final _formKey =
      GlobalKey<FormState>();
  final _emailCtrl =
      TextEditingController();
  final _passCtrl =
      TextEditingController();
  bool _obscure = true;
  bool _remember = false;
  bool _emailValid = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!
        .validate()) return;

    final provider =
        context.read<AuthProvider>();
    final ok = await provider.login(
      _emailCtrl.text.trim(),
      _passCtrl.text,
      _remember,
    );
    if (!mounted) return;

    if (ok) {
      context
          .read<NavProvider>()
          .reset();
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.shell,
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
            content: Text(provider
                    .error ??
                'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor:
            Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: _textDark,
          ),
          onPressed: () =>
              Navigator.maybePop(
                  context),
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
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(
                right: 16),
            
            child: CircleAvatar(
              radius: 15,
              backgroundColor:
                  Colors.white,
              child: Icon(Icons.person,
                  size: 18,
                  color:
                      Colors.black45),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets
              .symmetric(
              horizontal: 24,
              vertical: 12),
          child: Form(
            key: _formKey,
            autovalidateMode:
                AutovalidateMode
                    .onUserInteraction,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Container(
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration:
                      BoxDecoration(
                    color: const Color(
                        0xFFD6F5DF),
                    borderRadius:
                        BorderRadius
                            .circular(
                                20),
                  ),
                  child: Row(
                    mainAxisSize:
                        MainAxisSize
                            .min,
                    children: const [
                      Icon(Icons.eco,
                          size: 13,
                          color:
                              _green),
                      SizedBox(
                          width: 4),
                      Text(
                        'WELCOME TO REGAIN',
                        style:
                            TextStyle(
                          fontSize: 10,
                          fontWeight:
                              FontWeight
                                  .w700,
                          color: _green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                    height: 14),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight:
                        FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(
                    height: 8),
                const Text(
                  'Log in to continue earning green rewards and sorting waste',
                  style: TextStyle(
                      color: Colors
                          .black54),
                ),
                const SizedBox(
                    height: 24),

                
                const Text(
                  'Email Address',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight
                              .w600),
                ),
                const SizedBox(
                    height: 6),
                TextFormField(
                  controller:
                      _emailCtrl,
                  keyboardType:
                      TextInputType
                          .emailAddress,
                  validator:
                      _validateEmail,
                  onChanged: (v) => setState(
                      () => _emailValid =
                          _validateEmail(
                                  v) ==
                              null),
                  decoration:
                      _inputDecoration(
                    hint:
                        'mario.eco@example.com',
                    prefix: Icons
                        .mail_outline,
                    suffix: _emailValid
                        ? const Icon(
                            Icons
                                .check_circle,
                            color:
                                _green)
                        : null,
                  ),
                ),
                const SizedBox(
                    height: 16),

                
                const Text(
                  'Password',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          FontWeight
                              .w600),
                ),
                const SizedBox(
                    height: 6),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  validator:
                      _validatePassword,
                  decoration:
                      _inputDecoration(
                    hint:
                        'Enter your password',
                    prefix: Icons
                        .lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons
                                .visibility_off_outlined
                            : Icons
                                .visibility_outlined,
                        color: Colors
                            .black45,
                      ),
                      onPressed: () =>
                          setState(() =>
                              _obscure =
                                  !_obscure),
                    ),
                  ),
                ),
                const SizedBox(
                    height: 8),

                
                Row(
                  children: [
                    Checkbox(
                      value: _remember,
                      activeColor:
                          _green,
                      visualDensity:
                          VisualDensity
                              .compact,
                      materialTapTargetSize:
                          MaterialTapTargetSize
                              .shrinkWrap,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                                    3),
                      ),
                      onChanged: (v) =>
                          setState(() =>
                              _remember =
                                  v ??
                                      false),
                    ),
                    const SizedBox(
                        width: 6),
                    const Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight
                                .w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      
                      onPressed: () =>
                          Navigator
                              .push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const ForgotPasswordScreen(),
                        ),
                      ),
                      child: const Text(
                        'Forgot Password?',
                        style:
                            TextStyle(
                          fontSize: 12,
                          color: _green,
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                    height: 12),

                
                Consumer<AuthProvider>(
                  builder: (context,
                      provider, _) {
                    final loading =
                        provider
                            .isLoading;
                    return Container(
                      width: double
                          .infinity,
                      height: 54,
                      decoration:
                          BoxDecoration(
                        borderRadius:
                            BorderRadius
                                .circular(
                                    30),
                        boxShadow: [
                          BoxShadow(
                            color: _green
                                .withOpacity(
                                    0.30),
                            blurRadius:
                                14,
                            offset:
                                const Offset(
                                    0,
                                    6),
                          ),
                        ],
                      ),
                      child:
                          ElevatedButton(
                        style: ElevatedButton
                            .styleFrom(
                          backgroundColor:
                              _green,
                          foregroundColor:
                              Colors
                                  .white,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                                    30),
                          ),
                        ),
                        onPressed: loading
                            ? null
                            : _submit,
                        child: loading
                            ? const SizedBox(
                                width:
                                    22,
                                height:
                                    22,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth:
                                      2,
                                  color:
                                      Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign In',
                                    style:
                                        TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(
                                      width: 8),
                                  Icon(
                                      Icons.arrow_forward,
                                      size: 18),
                                ],
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(
                    height: 18),

                
                Container(
                  padding:
                      const EdgeInsets
                          .all(12),
                  decoration:
                      BoxDecoration(
                    color: _cream,
                    borderRadius:
                        BorderRadius
                            .circular(
                                14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration:
                            const BoxDecoration(
                          color: _amber,
                          shape: BoxShape
                              .circle,
                        ),
                        child:
                            const Icon(
                          Icons.eco,
                          size: 18,
                          color: Color(
                              0xFF5C4200),
                        ),
                      ),
                      const SizedBox(
                          width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: const [
                            Text(
                              'STREAK WAITING',
                              style:
                                  TextStyle(
                                fontSize:
                                    9,
                                fontWeight:
                                    FontWeight.w800,
                                color: Color(
                                    0xFF7A5A00),
                              ),
                            ),
                            SizedBox(
                                height:
                                    2),
                            Text(
                              'Earn +40 Green Coins today',
                              style:
                                  TextStyle(
                                fontSize:
                                    12,
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    _textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons
                            .chevron_right,
                        size: 20,
                        color: Color(
                            0xFF7A5A00),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                    height: 22),

                
                Row(
                  children: const [
                    Expanded(
                        child:
                            Divider()),
                    Padding(
                      padding: EdgeInsets
                          .symmetric(
                              horizontal:
                                  12),
                      child: Text(
                        'OR CONTINUE WITH',
                        style: TextStyle(
                            fontSize:
                                11,
                            color: Colors
                                .black45),
                      ),
                    ),
                    Expanded(
                        child:
                            Divider()),
                  ],
                ),
                const SizedBox(
                    height: 16),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                  children: [
                    _socialButton(
                      Icons
                          .g_mobiledata,
                      34,
                      const Color(
                          0xFFEA4335),
                    ),
                    const SizedBox(
                        width: 18),
                    _socialButton(
                        Icons.apple,
                        26,
                        Colors.black),
                    const SizedBox(
                        width: 18),
                    _socialButton(
                        Icons.facebook,
                        26,
                        const Color(
                            0xFF1877F2)),
                  ],
                ),
                const SizedBox(
                    height: 20),

                
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                  children: [
                    const Text(
                        "Don't have an account?"),
                    TextButton(
                      
                      onPressed: () =>
                          Navigator
                              .push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const SignUpScreen()),
                      ),
                      child: const Text(
                        'Sign Up',
                        style:
                            TextStyle(
                          color: _green,
                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),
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

  
  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefix,
          color: Colors.black45),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(
              vertical: 16),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: _green, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: Colors.red),
      ),
      focusedErrorBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: Colors.red,
            width: 1.5),
      ),
    );
  }

  Widget _socialButton(IconData icon,
      double size, Color color) {
    return InkWell(
      onTap: () {
        
      },
      borderRadius:
          BorderRadius.circular(30),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(0.08),
              blurRadius: 8,
              offset:
                  const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon,
            size: size, color: color),
      ),
    );
  }
}
