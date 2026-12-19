import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../products/presentation/bloc/product_event.dart';
import '../../../shell/presentation/pages/main_shell_page.dart';

/// Minimalist animated splash screen:
/// - Red-on-White logo slowly fades in with a soft pulse glow
/// - "Shop Pro" animates letter-by-letter from start to end
/// - Subtle filled pill badge fades in, then the whole screen softly fades out
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.apiConfig,
    this.splashDuration = const Duration(milliseconds: 2800),
  });

  final ApiConfig apiConfig;
  final Duration splashDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const String _brandName = 'Shop Pro';

  late final AnimationController _controller;
  late final Animation<double> _logoFadeIn;
  late final Animation<double> _logoScale;
  late final Animation<double> _pillFadeIn;
  late final Animation<double> _overallFadeOut;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.splashDuration,
    );

    _logoFadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.34, curve: Curves.easeOutCubic),
      ),
    );
    _pillFadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.56, 0.72, curve: Curves.easeOut),
    );
    _overallFadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.82, 1.0, curve: Curves.easeInOut),
      ),
    );

    context.read<ProductBloc>().add(const ProductsFetched());

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 360),
            pageBuilder: (_, _, _) => MainShellPage(apiConfig: widget.apiConfig),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: animation,
              child: child,
            ),
          ),
        );
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chars = _brandName.split('');

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Opacity(
              opacity: _overallFadeOut.value,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Red-on-White Logo with gentle fade-in & scale
                    Opacity(
                      opacity: _logoFadeIn.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Container(
                          width: 124,
                          height: 124,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.red.withValues(alpha: 0.14),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.red.withValues(
                                  alpha: 0.14 * _logoFadeIn.value,
                                ),
                                blurRadius: 28,
                                spreadRadius: 2,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(
                                Icons.inventory_2_rounded,
                                size: 60,
                                color: AppColors.red,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Letter-by-letter animated reveal for "Shop Pro"
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(chars.length, (i) {
                        final start = 0.22 + (i * 0.045);
                        final end = (start + 0.12).clamp(0.0, 0.78);
                        final progress = Interval(
                          start,
                          end,
                          curve: Curves.easeOutCubic,
                        ).transform(_controller.value);

                        final isProPart = i >= 5;
                        return Opacity(
                          opacity: progress,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - progress)),
                            child: Text(
                              chars[i],
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                color:
                                    isProPart ? AppColors.red : AppColors.ink,
                              ),
                            ),
                          ),
                        );
                      }),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtle compact red-filled pill tagline
                    Opacity(
                      opacity: _pillFadeIn.value,
                      child: Transform.translate(
                        offset: Offset(0, 6 * (1 - _pillFadeIn.value)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'POS & INVENTORY',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
