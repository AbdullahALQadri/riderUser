import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Theme Configuration
// Typography, Spacing, Dimensions, Shadows, and Animations
// ============================================================================

// =============================================================================
// SPACING SYSTEM (8px Grid)
// =============================================================================

class RaidenSpacing {
  RaidenSpacing._();

  /// 4px - Minimal gaps, icon padding
  static const double xs = 4.0;

  /// 8px - Tight spacing, inline elements
  static const double sm = 8.0;

  /// 12px - Compact spacing
  static const double md = 12.0;

  /// 16px - Default component padding
  static const double lg = 16.0;

  /// 24px - Section spacing
  static const double xl = 24.0;

  /// 32px - Large section gaps
  static const double xxl = 32.0;

  /// 48px - Screen-level padding
  static const double xxxl = 48.0;

  /// 64px - Major layout spacing
  static const double huge = 64.0;

  /// Screen horizontal padding
  static const double screenPadding = 16.0;

  /// Screen vertical safe area
  static const double screenVerticalSafe = 16.0;
}

// =============================================================================
// CORNER RADIUS
// =============================================================================

class RaidenRadius {
  RaidenRadius._();

  /// 0px - Sharp edges
  static const double none = 0.0;

  /// 4px - Small chips, badges
  static const double xs = 4.0;

  /// 8px - Input fields, small cards
  static const double sm = 8.0;

  /// 12px - Cards, dialogs, buttons
  static const double md = 12.0;

  /// 16px - Bottom sheets, large cards
  static const double lg = 16.0;

  /// 24px - Floating action elements
  static const double xl = 24.0;

  /// 9999px - Pills, avatars, circular buttons
  static const double full = 9999.0;

  // Border radius instances
  static const BorderRadius xsBorder = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullBorder =
      BorderRadius.all(Radius.circular(full));

  // Top only radius for bottom sheets
  static const BorderRadius topLg = BorderRadius.only(
    topLeft: Radius.circular(lg),
    topRight: Radius.circular(lg),
  );
  static const BorderRadius topXl = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );
}

// =============================================================================
// ELEVATION & SHADOWS
// =============================================================================

class RaidenShadows {
  RaidenShadows._();

  /// Elevation 0 - Flat surfaces
  static const List<BoxShadow> none = [];

  /// Elevation 1 - Cards at rest
  static List<BoxShadow> get elevation1 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          offset: const Offset(0, 1),
          blurRadius: 3,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          offset: const Offset(0, 1),
          blurRadius: 2,
        ),
      ];

  /// Elevation 2 - Raised cards, buttons
  static List<BoxShadow> get elevation2 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          offset: const Offset(0, 3),
          blurRadius: 6,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
      ];

  /// Elevation 3 - Modals, bottom sheets
  static List<BoxShadow> get elevation3 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          offset: const Offset(0, 10),
          blurRadius: 20,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          offset: const Offset(0, 3),
          blurRadius: 6,
        ),
      ];

  /// Elevation 4 - Floating elements
  static List<BoxShadow> get elevation4 => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          offset: const Offset(0, 15),
          blurRadius: 25,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          offset: const Offset(0, 5),
          blurRadius: 10,
        ),
      ];

  /// Gold glow shadow for branded elements in dark mode
  static List<BoxShadow> get goldGlow => [
        BoxShadow(
          color: raidenGold.withValues(alpha: 0.3),
          offset: const Offset(0, 4),
          blurRadius: 12,
        ),
      ];

  /// Dark mode shadows with subtle gold glow
  static List<BoxShadow> get elevation2Dark => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          offset: const Offset(0, 3),
          blurRadius: 6,
        ),
        BoxShadow(
          color: raidenGold.withValues(alpha: 0.05),
          offset: const Offset(0, 0),
          blurRadius: 8,
        ),
      ];
}

// =============================================================================
// TYPOGRAPHY
// =============================================================================

class RaidenTypography {
  RaidenTypography._();

  // Font Family - Using Inter (built into Flutter via system fonts fallback)
  // For production, add Inter font files to assets/fonts/
  static const String fontFamily = 'Inter';
  static const String fontFamilyFallback = 'Poppins';

  // ---------------------------------------------------------------------------
  // Font Sizes
  // ---------------------------------------------------------------------------

  /// 32sp - Splash screen title
  static const double displayLarge = 32.0;

  /// 28sp - Screen titles
  static const double displayMedium = 28.0;

  /// 24sp - Section headers
  static const double headlineLarge = 24.0;

  /// 20sp - Card titles
  static const double headlineMedium = 20.0;

  /// 18sp - Prominent labels
  static const double titleLarge = 18.0;

  /// 16sp - Subtitles
  static const double titleMedium = 16.0;

  /// 16sp - Main body text
  static const double bodyLarge = 16.0;

  /// 14sp - Secondary body
  static const double bodyMedium = 14.0;

  /// 14sp - Button text
  static const double labelLarge = 14.0;

  /// 12sp - Chips, tags
  static const double labelMedium = 12.0;

  /// 12sp - Helper text, timestamps
  static const double caption = 12.0;

  /// 10sp - Extra small text
  static const double overline = 10.0;

  // ---------------------------------------------------------------------------
  // Line Heights
  // ---------------------------------------------------------------------------

  static const double lineHeightDisplayLarge = 40.0;
  static const double lineHeightDisplayMedium = 36.0;
  static const double lineHeightHeadlineLarge = 32.0;
  static const double lineHeightHeadlineMedium = 28.0;
  static const double lineHeightTitleLarge = 24.0;
  static const double lineHeightTitleMedium = 22.0;
  static const double lineHeightBodyLarge = 24.0;
  static const double lineHeightBodyMedium = 20.0;
  static const double lineHeightLabelLarge = 20.0;
  static const double lineHeightLabelMedium = 16.0;
  static const double lineHeightCaption = 16.0;
}

// =============================================================================
// ANIMATION CONSTANTS
// =============================================================================

class RaidenAnimations {
  RaidenAnimations._();

  /// 100ms - Micro-interactions
  static const Duration instant = Duration(milliseconds: 100);

  /// 200ms - Button feedback
  static const Duration fast = Duration(milliseconds: 200);

  /// 300ms - Page transitions
  static const Duration normal = Duration(milliseconds: 300);

  /// 500ms - Complex animations
  static const Duration slow = Duration(milliseconds: 500);

  /// 800ms - Splash animations
  static const Duration splash = Duration(milliseconds: 800);

  // Curves
  /// Standard transitions
  static const Curve swift = Curves.easeInOutCubic;

  /// Elements entering
  static const Curve lightning = Curves.easeOutCubic;

  /// Elements exiting
  static const Curve brake = Curves.easeInCubic;

  /// Bounce effect
  static const Curve bounce = Curves.elasticOut;
}

// =============================================================================
// LEGACY DIMENSIONS (for backward compatibility)
// =============================================================================

class Dimensions {
  static double fontSizeExtraSmall = RaidenTypography.overline;
  static double fontSizeSmall = RaidenTypography.caption;
  static double fontSizeDefault = RaidenTypography.bodyMedium;
  static double fontSizeLarge = RaidenTypography.headlineMedium;
  static double fontSizeExtraLarge = RaidenTypography.titleLarge;
  static double fontSizeOverLarge = RaidenTypography.headlineLarge + 1;
  static double fontSizeLargeNew = 22;
  static double fontSizeExtraLargeNew = 25;
  static double fontSizeOverLargeNew = 30;
  static const double paddingSizeExtraSmall = RaidenSpacing.xs;
  static const double paddingSizeSmall = RaidenSpacing.md;
  static const double paddingSizeDefault = RaidenSpacing.lg;
  static const double paddingSizeLarge = RaidenSpacing.lg;
  static const double paddingSizeExtraLarge = RaidenSpacing.xl + 1;
  static const double radiusSmall = RaidenRadius.xs;
  static const double radiusDefault = RaidenRadius.sm;
  static const double radiusLarge = RaidenRadius.lg + 4;
  static const double radiusExtraLarge = RaidenRadius.xl + 6;
  static const double webMaxWidth = 1170;
  static const int messageInputLength = 250;
  static double get containerWidth => 1200.0;
  static const double containerWidthAppbar = 1235.0;
}

// =============================================================================
// TEXT STYLES (Legacy + New)
// =============================================================================

// ---------------------------------------------------------------------------
// Static Text Styles (Legacy)
// ---------------------------------------------------------------------------

final appBarNormal = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.w600,
  fontSize: 16,
  color: raidenBlack,
);

const smallHeadingMedium = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.w500,
  fontSize: 16,
);

final largeHeadingMedium = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.w700,
  fontSize: 20,
  color: raidenBlack,
);

final largeHeadingBlack = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.w700,
  fontSize: 20,
  color: raidenBlack,
);

const appRegularText = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.normal,
  fontSize: 14,
);

const appRegularTextBold = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.bold,
  fontSize: 14,
);

const smallHeadingBold = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.bold,
  fontSize: 14,
);

const largeHeadingBold = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.bold,
  fontSize: 20,
);

const appSmallText = TextStyle(
  fontFamily: RaidenTypography.fontFamilyFallback,
  fontWeight: FontWeight.normal,
  fontSize: 12,
);

// ---------------------------------------------------------------------------
// Context-Aware Text Styles (Legacy - Updated)
// ---------------------------------------------------------------------------

TextStyle heading1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.headlineLarge,
    fontFamily: RaidenTypography.fontFamilyFallback,
    fontWeight: FontWeight.bold,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle heading2(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.headlineMedium,
    fontWeight: FontWeight.bold,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle heading3(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.titleMedium,
    fontWeight: FontWeight.bold,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle regular2(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle regular(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.caption,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle regularBlack(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getwhiteblackColor,
  );
}

TextStyle regular3(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyLarge,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle boldstyle(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyLarge,
    fontFamily: RaidenTypography.fontFamilyFallback,
    fontWeight: FontWeight.bold,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle heading1Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.headlineLarge,
    fontWeight: FontWeight.bold,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey1whiteColor,
  );
}

TextStyle headingBlackBold(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.titleMedium,
    fontWeight: FontWeight.w600,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getwhiteblackColor,
  );
}

TextStyle headingBlack(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 17,
    fontFamily: RaidenTypography.fontFamilyFallback,
    fontWeight: FontWeight.w500,
    color: notifires.getwhiteblackColor,
  );
}

TextStyle heading2Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 17,
    fontFamily: RaidenTypography.fontFamilyFallback,
    fontWeight: FontWeight.w500,
    color: notifires.getGrey1whiteColor,
  );
}

TextStyle heading3Grey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontFamily: RaidenTypography.fontFamilyFallback,
    fontWeight: FontWeight.w500,
    color: notifires.getGrey1whiteColor,
  );
}

// Replaced Google Fonts with system fonts
TextStyle jostMediumGrey1(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey1whiteColor,
  );
}

TextStyle jostMediumGrey2(BuildContext context) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: notifires.getGrey2whiteColor,
  );
}

TextStyle jostRegular(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: footergreycolor2,
  );
}

TextStyle justmixed(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.caption,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: justmixedwhiteColor,
  );
}

// =============================================================================
// NEW RAIDEN TEXT STYLES
// =============================================================================

/// Display Large - 32sp Bold - Splash screen title
TextStyle displayLarge(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.displayLarge,
    fontWeight: FontWeight.w700,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height:
        RaidenTypography.lineHeightDisplayLarge / RaidenTypography.displayLarge,
    color: color ?? notifires.getwhiteblackColor,
    letterSpacing: -0.5,
  );
}

/// Display Medium - 28sp Bold - Screen titles
TextStyle displayMedium(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.displayMedium,
    fontWeight: FontWeight.w700,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightDisplayMedium /
        RaidenTypography.displayMedium,
    color: color ?? notifires.getwhiteblackColor,
    letterSpacing: -0.25,
  );
}

/// Headline Large - 24sp SemiBold - Section headers
TextStyle headlineLarge(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.headlineLarge,
    fontWeight: FontWeight.w600,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightHeadlineLarge /
        RaidenTypography.headlineLarge,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Headline Medium - 20sp SemiBold - Card titles
TextStyle headlineMedium(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.headlineMedium,
    fontWeight: FontWeight.w600,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightHeadlineMedium /
        RaidenTypography.headlineMedium,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Title Large - 18sp Medium - Prominent labels
TextStyle titleLarge(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.titleLarge,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightTitleLarge / RaidenTypography.titleLarge,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Title Medium - 16sp Medium - Subtitles
TextStyle titleMedium(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.titleMedium,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height:
        RaidenTypography.lineHeightTitleMedium / RaidenTypography.titleMedium,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Body Large - 16sp Regular - Main body text
TextStyle bodyLarge(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyLarge,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightBodyLarge / RaidenTypography.bodyLarge,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Body Medium - 14sp Regular - Secondary body
TextStyle bodyMedium(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightBodyMedium / RaidenTypography.bodyMedium,
    color: color ?? notifires.getTextSecondary,
  );
}

/// Label Large - 14sp Medium - Button text
TextStyle labelLarge(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.labelLarge,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightLabelLarge / RaidenTypography.labelLarge,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// Label Medium - 12sp Medium - Chips, tags
TextStyle labelMedium(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.labelMedium,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height:
        RaidenTypography.lineHeightLabelMedium / RaidenTypography.labelMedium,
    color: color ?? notifires.getTextSecondary,
  );
}

/// Caption - 12sp Regular - Helper text, timestamps
TextStyle captionText(BuildContext context, {Color? color}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: RaidenTypography.caption,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    height: RaidenTypography.lineHeightCaption / RaidenTypography.caption,
    color: color ?? notifires.getTextSecondary,
  );
}

// =============================================================================
// SPECIAL TEXT STYLES
// =============================================================================

/// Price text - Bold, prominent
TextStyle priceText(BuildContext context, {Color? color, double? fontSize}) {
  final notifires = Provider.of<ColorNotifires>(context);
  return TextStyle(
    fontSize: fontSize ?? RaidenTypography.titleLarge,
    fontWeight: FontWeight.w700,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: color ?? notifires.getwhiteblackColor,
  );
}

/// ETA display text - Large, gold
TextStyle etaText(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.displayMedium,
    fontWeight: FontWeight.w700,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: raidenGold,
  );
}

/// Brand text - With letter spacing for "RAIDEN"
TextStyle brandText(BuildContext context, {double? fontSize}) {
  return TextStyle(
    fontSize: fontSize ?? RaidenTypography.headlineLarge,
    fontWeight: FontWeight.w700,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: raidenGold,
    letterSpacing: 8.0,
  );
}

/// Error text
TextStyle errorText(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.caption,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: errorRed,
  );
}

/// Success text
TextStyle successText(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.caption,
    fontWeight: FontWeight.w400,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: successGreen,
  );
}

/// Link text
TextStyle linkText(BuildContext context) {
  return TextStyle(
    fontSize: RaidenTypography.bodyMedium,
    fontWeight: FontWeight.w500,
    fontFamily: RaidenTypography.fontFamilyFallback,
    color: raidenGold,
    decoration: TextDecoration.underline,
    decorationColor: raidenGold,
  );
}
