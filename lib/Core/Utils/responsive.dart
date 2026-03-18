import 'package:flutter/material.dart';

// ============================================================================
// RAIDEN RESPONSIVE UTILITIES
// MediaQuery-based responsive design system
// ============================================================================

/// Responsive utility class for handling different screen sizes.
///
/// Usage:
/// ```dart
/// // Get responsive values
/// final padding = Responsive.of(context).wp(5); // 5% of screen width
/// final height = Responsive.of(context).hp(10); // 10% of screen height
///
/// // Check device type
/// if (Responsive.of(context).isMobile) { ... }
///
/// // Get scaled font size
/// final fontSize = Responsive.of(context).sp(16);
/// ```
class Responsive {
  final BuildContext context;
  late final Size _screenSize;
  late final double _screenWidth;
  late final double _screenHeight;
  late final double _blockSizeHorizontal;
  late final double _blockSizeVertical;
  late final double _safeAreaHorizontal;
  late final double _safeAreaVertical;
  late final double _safeBlockHorizontal;
  late final double _safeBlockVertical;
  late final EdgeInsets _padding;
  late final double _pixelRatio;
  late final double _textScaleFactor;

  Responsive.of(this.context) {
    final mediaQuery = MediaQuery.of(context);
    _screenSize = mediaQuery.size;
    _screenWidth = _screenSize.width;
    _screenHeight = _screenSize.height;
    _pixelRatio = mediaQuery.devicePixelRatio;
    _textScaleFactor = mediaQuery.textScaler.scale(1);
    _padding = mediaQuery.padding;

    _blockSizeHorizontal = _screenWidth / 100;
    _blockSizeVertical = _screenHeight / 100;

    _safeAreaHorizontal = _screenWidth - _padding.left - _padding.right;
    _safeAreaVertical = _screenHeight - _padding.top - _padding.bottom;

    _safeBlockHorizontal = _safeAreaHorizontal / 100;
    _safeBlockVertical = _safeAreaVertical / 100;
  }

  // ---------------------------------------------------------------------------
  // Screen Dimensions
  // ---------------------------------------------------------------------------

  /// Full screen width
  double get screenWidth => _screenWidth;

  /// Full screen height
  double get screenHeight => _screenHeight;

  /// Screen size
  Size get screenSize => _screenSize;

  /// Device pixel ratio
  double get pixelRatio => _pixelRatio;

  /// Text scale factor
  double get textScaleFactor => _textScaleFactor;

  /// Safe area padding
  EdgeInsets get padding => _padding;

  /// Safe area width (excluding horizontal padding)
  double get safeWidth => _safeAreaHorizontal;

  /// Safe area height (excluding vertical padding)
  double get safeHeight => _safeAreaVertical;

  // ---------------------------------------------------------------------------
  // Percentage-based Sizing
  // ---------------------------------------------------------------------------

  /// Width percentage (0-100)
  /// Example: wp(50) returns 50% of screen width
  double wp(double percentage) => _blockSizeHorizontal * percentage;

  /// Height percentage (0-100)
  /// Example: hp(50) returns 50% of screen height
  double hp(double percentage) => _blockSizeVertical * percentage;

  /// Safe width percentage (excluding horizontal safe area)
  double swp(double percentage) => _safeBlockHorizontal * percentage;

  /// Safe height percentage (excluding vertical safe area)
  double shp(double percentage) => _safeBlockVertical * percentage;

  // ---------------------------------------------------------------------------
  // Responsive Font Size
  // ---------------------------------------------------------------------------

  /// Scaled font size based on screen width
  /// Base: 375px width (standard mobile)
  double sp(double fontSize) {
    final scaleFactor = _screenWidth / 375;
    return fontSize * scaleFactor.clamp(0.8, 1.3);
  }

  /// Scaled font size with text scale factor consideration
  double spWithTextScale(double fontSize) {
    return sp(fontSize) * _textScaleFactor;
  }

  // ---------------------------------------------------------------------------
  // Device Type Detection
  // ---------------------------------------------------------------------------

  /// Is mobile device (width < 600)
  bool get isMobile => _screenWidth < 600;

  /// Is tablet device (600 <= width < 1024)
  bool get isTablet => _screenWidth >= 600 && _screenWidth < 1024;

  /// Is desktop device (width >= 1024)
  bool get isDesktop => _screenWidth >= 1024;

  /// Is small mobile (width < 360)
  bool get isSmallMobile => _screenWidth < 360;

  /// Is large mobile (360 <= width < 600)
  bool get isLargeMobile => _screenWidth >= 360 && _screenWidth < 600;

  /// Is portrait orientation
  bool get isPortrait => _screenHeight > _screenWidth;

  /// Is landscape orientation
  bool get isLandscape => _screenWidth > _screenHeight;

  // ---------------------------------------------------------------------------
  // Adaptive Values
  // ---------------------------------------------------------------------------

  /// Returns different values based on device type
  T adaptive<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }

  /// Returns value based on screen width breakpoints
  T breakpoint<T>({
    required T small,
    required T medium,
    T? large,
  }) {
    if (_screenWidth >= 1024 && large != null) return large;
    if (_screenWidth >= 600) return medium;
    return small;
  }

  // ---------------------------------------------------------------------------
  // Responsive Spacing
  // ---------------------------------------------------------------------------

  /// Responsive horizontal padding
  double get horizontalPadding => adaptive(
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      );

  /// Responsive vertical padding
  double get verticalPadding => adaptive(
        mobile: 16.0,
        tablet: 20.0,
        desktop: 24.0,
      );

  /// Responsive card padding
  EdgeInsets get cardPadding => EdgeInsets.all(adaptive(
        mobile: 16.0,
        tablet: 20.0,
        desktop: 24.0,
      ));

  /// Responsive screen padding
  EdgeInsets get screenPadding => EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      );

  // ---------------------------------------------------------------------------
  // Responsive Sizing
  // ---------------------------------------------------------------------------

  /// Responsive icon size
  double get iconSize => adaptive(
        mobile: 24.0,
        tablet: 28.0,
        desktop: 32.0,
      );

  /// Responsive button height
  double get buttonHeight => adaptive(
        mobile: 52.0,
        tablet: 56.0,
        desktop: 60.0,
      );

  /// Responsive avatar size
  double get avatarSize => adaptive(
        mobile: 48.0,
        tablet: 56.0,
        desktop: 64.0,
      );

  /// Responsive logo size (percentage of screen width, clamped)
  double logoSize({double percentage = 35, double min = 100, double max = 180}) {
    return (wp(percentage)).clamp(min, max);
  }

  /// Responsive splash logo size
  double get splashLogoSize => logoSize(percentage: 40, min: 120, max: 220);

  /// Responsive auth logo size
  double get authLogoSize => logoSize(percentage: 35, min: 100, max: 160);

  // ---------------------------------------------------------------------------
  // Responsive Border Radius
  // ---------------------------------------------------------------------------

  /// Responsive small radius
  double get radiusSmall => adaptive(mobile: 8.0, tablet: 10.0, desktop: 12.0);

  /// Responsive medium radius
  double get radiusMedium => adaptive(mobile: 12.0, tablet: 14.0, desktop: 16.0);

  /// Responsive large radius
  double get radiusLarge => adaptive(mobile: 16.0, tablet: 20.0, desktop: 24.0);

  // ---------------------------------------------------------------------------
  // Responsive Grid
  // ---------------------------------------------------------------------------

  /// Number of columns for grid layouts
  int get gridColumns => adaptive(mobile: 2, tablet: 3, desktop: 4);

  /// Grid cross axis count for home screen items
  int get homeGridColumns => adaptive(mobile: 4, tablet: 5, desktop: 6);

  /// Grid item aspect ratio
  double get gridAspectRatio => adaptive(mobile: 1.0, tablet: 1.1, desktop: 1.2);
}

// =============================================================================
// EXTENSION FOR EASIER ACCESS
// =============================================================================

extension ResponsiveExtension on BuildContext {
  /// Quick access to Responsive utilities
  Responsive get responsive => Responsive.of(this);

  /// Screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Is mobile device
  bool get isMobile => screenWidth < 600;

  /// Is tablet device
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;

  /// Is desktop device
  bool get isDesktop => screenWidth >= 1024;

  /// Safe area padding
  EdgeInsets get safePadding => MediaQuery.of(this).padding;

  /// Keyboard is visible
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;

  /// Keyboard height
  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;
}

// =============================================================================
// RESPONSIVE WIDGET BUILDERS
// =============================================================================

/// Widget that rebuilds based on screen size changes
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, Responsive responsive) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return builder(context, Responsive.of(context));
  }
}

/// Widget that shows different content based on device type
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    if (responsive.isDesktop && desktop != null) {
      return desktop!;
    }
    if (responsive.isTablet && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}

/// Responsive SizedBox for spacing
class ResponsiveGap extends StatelessWidget {
  final double? width;
  final double? height;

  const ResponsiveGap({super.key, this.width, this.height});

  /// Horizontal gap (width percentage)
  const ResponsiveGap.horizontal(double percentage, {super.key})
      : width = percentage,
        height = null;

  /// Vertical gap (height percentage)
  const ResponsiveGap.vertical(double percentage, {super.key})
      : width = null,
        height = percentage;

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);
    return SizedBox(
      width: width != null ? responsive.wp(width!) : null,
      height: height != null ? responsive.hp(height!) : null,
    );
  }
}
