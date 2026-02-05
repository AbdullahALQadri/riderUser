import 'package:flutter/material.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Config/Themes/app_theme.dart';
import 'package:ride_on/Core/Extensions/workspace.dart';

// ============================================================================
// RAIDEN SPLASH SCREEN
// Modern animated splash with lightning bolt reveal effect
// ============================================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _mainController;
  late AnimationController _pulseController;

  // Animations
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) getUserDataLocallyToHandleTheState(context);
    });
  }

  void _initializeAnimations() {
    // Main animation controller - controls logo and text reveal
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Pulse animation controller - loops for loading indicator
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Logo fade in (0ms - 600ms)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    // Logo scale animation (0ms - 800ms)
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );

    // Lightning slide animation - diagonal reveal (200ms - 800ms)
    _slideAnimation = Tween<double>(begin: -100.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.1, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    // Text fade in (600ms - 1200ms)
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeIn),
      ),
    );

    // Pulse animation for loading
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startAnimations() {
    _mainController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: splashGradient,
        ),
        child: Stack(
          children: [
            // Background lightning pattern (subtle)
            _buildBackgroundPattern(),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Logo
                  _buildAnimatedLogo(),

                  const SizedBox(height: RaidenSpacing.xl),

                  // Brand name "RAIDEN"
                  _buildBrandName(),

                  const SizedBox(height: RaidenSpacing.lg),

                  // Tagline
                  _buildTagline(),
                ],
              ),
            ),

            // Loading indicator at bottom
            _buildLoadingIndicator(),

            // Decorative corner elements
            _buildCornerDecorations(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundPattern() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _mainController,
        builder: (context, child) {
          return CustomPaint(
            painter: _LightningPatternPainter(
              progress: _mainController.value,
              color: raidenGold.withValues(alpha: 0.05),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value * 0.5, _slideAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(RaidenRadius.xl),
                  boxShadow: [
                    BoxShadow(
                      color: raidenGold.withValues(alpha: 0.3 * _fadeAnimation.value),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(RaidenRadius.xl),
                  child: Image.asset(
                    'assets/images/appIcon.png',
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBrandName() {
    return AnimatedBuilder(
      animation: _textFadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _textFadeAnimation.value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - _textFadeAnimation.value)),
            child: Text(
              'RAIDEN',
              style: TextStyle(
                fontFamily: RaidenTypography.fontFamilyFallback,
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: raidenGold,
                letterSpacing: 12.0,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTagline() {
    return AnimatedBuilder(
      animation: _textFadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _textFadeAnimation.value,
          child: Text(
            'Fast. Electric. Reliable.',
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: RaidenTypography.bodyMedium,
              fontWeight: FontWeight.w400,
              color: sparkWhite.withValues(alpha: 0.7),
              letterSpacing: 2.0,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: Listenable.merge([_textFadeAnimation, _pulseAnimation]),
        builder: (context, child) {
          return Opacity(
            opacity: _textFadeAnimation.value,
            child: Column(
              children: [
                // Animated lightning bolt icon
                Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Icon(
                    Icons.bolt,
                    color: raidenGold,
                    size: 28,
                  ),
                ),
                const SizedBox(height: RaidenSpacing.sm),
                Text(
                  'Charging up...',
                  style: TextStyle(
                    fontFamily: RaidenTypography.fontFamilyFallback,
                    fontSize: RaidenTypography.caption,
                    fontWeight: FontWeight.w400,
                    color: sparkWhite.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCornerDecorations() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Top right decoration
            Positioned(
              top: -50,
              right: -50,
              child: Opacity(
                opacity: _fadeAnimation.value * 0.3,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        raidenGold.withValues(alpha: 0.2),
                        raidenGold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom left decoration
            Positioned(
              bottom: -80,
              left: -80,
              child: Opacity(
                opacity: _fadeAnimation.value * 0.2,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        raidenGold.withValues(alpha: 0.15),
                        raidenGold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Custom painter for subtle lightning pattern in background
class _LightningPatternPainter extends CustomPainter {
  final double progress;
  final Color color;

  _LightningPatternPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.3) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final effectiveProgress = ((progress - 0.3) / 0.7).clamp(0.0, 1.0);

    // Draw diagonal lightning lines
    _drawLightningBolt(
      canvas,
      paint,
      Offset(size.width * 0.1, size.height * 0.2),
      Offset(size.width * 0.3, size.height * 0.5),
      effectiveProgress,
    );

    _drawLightningBolt(
      canvas,
      paint,
      Offset(size.width * 0.7, size.height * 0.1),
      Offset(size.width * 0.9, size.height * 0.4),
      effectiveProgress,
    );

    _drawLightningBolt(
      canvas,
      paint,
      Offset(size.width * 0.8, size.height * 0.6),
      Offset(size.width * 0.95, size.height * 0.85),
      effectiveProgress,
    );
  }

  void _drawLightningBolt(
    Canvas canvas,
    Paint paint,
    Offset start,
    Offset end,
    double progress,
  ) {
    final path = Path();
    final midX = (start.dx + end.dx) / 2;
    final midY = (start.dy + end.dy) / 2;

    path.moveTo(start.dx, start.dy);
    path.lineTo(midX + 10, midY - 20);
    path.lineTo(midX - 5, midY);
    path.lineTo(end.dx, end.dy);

    final pathMetrics = path.computeMetrics().first;
    final extractPath = pathMetrics.extractPath(
      0,
      pathMetrics.length * progress,
    );

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _LightningPatternPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
