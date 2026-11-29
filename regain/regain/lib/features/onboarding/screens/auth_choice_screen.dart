import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';

class AuthChoiceScreen extends StatefulWidget {
  const AuthChoiceScreen({super.key});

  @override
  State<AuthChoiceScreen> createState() => _AuthChoiceScreenState();
}

class _AuthChoiceScreenState extends State<AuthChoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _enter;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _enter = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openLogin() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  void _openSignUp() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.signUp,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCF7),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFFEAF6EC)],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.07),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _enter,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(_enter),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 650;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 36,
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                tooltip: 'Back',
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Color(0xFF173B27),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 4 : 12),
                            _EcoHero(compact: compact),
                            SizedBox(height: compact ? 18 : 26),
                            const Text(
                              'Your greener journey\nstarts here',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF173B27),
                                fontSize: 29,
                                height: 1.12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Choose how you want to continue',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF66806F),
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: compact ? 18 : 28),
                            _AuthOptionCard(
                              icon: Icons.login_rounded,
                              title: 'Log in',
                              subtitle: 'Continue with your existing account',
                              accent: const Color(0xFF2F7D4A),
                              onTap: _openLogin,
                              filled: true,
                            ),
                            const SizedBox(height: 12),
                            _AuthOptionCard(
                              icon: Icons.person_add_alt_1_rounded,
                              title: 'Create account',
                              subtitle: 'Join ReGain and start making impact',
                              accent: AppColors.primary,
                              onTap: _openSignUp,
                              filled: false,
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Recycle more • Waste less • Live greener',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF8A9B8F),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EcoHero extends StatelessWidget {
  final bool compact;

  const _EcoHero({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 132.0 : 174.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFDDEEDF),
              border: Border.all(color: Colors.white, width: 7),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
          ),
          Container(
            width: size * 0.68,
            height: size * 0.68,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: AppLogo(size: size * 0.58, borderRadius: size * 0.16),
          ),
          Positioned(
            top: 4,
            right: 3,
            child: _FloatBadge(
              icon: Icons.recycling_rounded,
              color: const Color(0xFF2F7D4A),
              size: compact ? 38 : 44,
            ),
          ),
          Positioned(
            bottom: 2,
            left: 0,
            child: _FloatBadge(
              icon: Icons.eco_rounded,
              color: const Color(0xFF75A95C),
              size: compact ? 34 : 40,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _FloatBadge({
    required this.icon,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1EEE3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: size * 0.58),
    );
  }
}

class _AuthOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  final bool filled;

  const _AuthOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.white : const Color(0xFF173B27);
    return Material(
      color: filled ? accent : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 78,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: filled ? null : Border.all(color: const Color(0xFFD7E7DA)),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled
                      ? Colors.white.withOpacity(0.16)
                      : accent.withOpacity(0.10),
                ),
                child: Icon(icon, color: filled ? Colors.white : accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: filled
                            ? Colors.white.withOpacity(0.78)
                            : const Color(0xFF77877B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: filled ? Colors.white : accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
