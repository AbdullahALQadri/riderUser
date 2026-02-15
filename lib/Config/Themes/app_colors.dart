// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:riden_user_app/injection_container.dart';
import 'package:riden_user_app/Core/Storage/storage_service.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Color Palette
// Brand Identity: Fast, Electric, Modern Mobility, Dynamic Movement
// ============================================================================

// =============================================================================
// PRIMARY BRAND COLORS
// =============================================================================

/// Primary brand color - Raiden Gold (Main accent, CTAs, highlights)
const Color raidenGold = Color(0xFFFDCB16);

/// Primary dark color - Raiden Black (Headers, key UI elements)
const Color raidenBlack = Color(0xFF1A1A1A);

/// Secondary accent - Electric Yellow (Gradients, hover states)
const Color electricYellow = Color(0xFFFFD43D);

/// Spark White - Light backgrounds, text on dark
const Color sparkWhite = Color(0xFFFFFFFF);

// =============================================================================
// SECONDARY COLORS
// =============================================================================

/// Storm Gray - Secondary surfaces, cards in dark mode
const Color stormGray = Color(0xFF2D2D2D);

/// Thunder Gray - Disabled states, secondary text
const Color thunderGray = Color(0xFF4A4A4A);

/// Midnight - Deep dark mode background
const Color midnight = Color(0xFF121212);

/// Charcoal - Elevated surface in dark mode
const Color charcoal = Color(0xFF1E1E1E);

/// Slate - Card background in dark mode
const Color slate = Color(0xFF252525);

// =============================================================================
// STATUS COLORS
// =============================================================================

/// Success - Electric Green
const Color successGreen = Color(0xFF00C853);

/// Warning - Amber Flash
const Color warningAmber = Color(0xFFFF9800);

/// Error - Danger Red
const Color errorRed = Color(0xFFF44336);

/// Info - Bolt Blue
const Color infoBlue = Color(0xFF2196F3);

// =============================================================================
// BACKGROUND COLORS
// =============================================================================

/// Light mode background
const Color backgroundLight = Color(0xFFF8F9FA);

/// Dark mode background
const Color backgroundDark = Color(0xFF121212);

/// Light mode surface
const Color surfaceLight = Color(0xFFFFFFFF);

/// Dark mode surface
const Color surfaceDark = Color(0xFF1E1E1E);

/// Light mode elevated surface
const Color elevatedSurfaceLight = Color(0xFFFFFFFF);

/// Dark mode elevated surface
const Color elevatedSurfaceDark = Color(0xFF2D2D2D);

// =============================================================================
// TEXT COLORS
// =============================================================================

/// Primary text - Light mode
const Color textPrimaryLight = Color(0xFF1A1A1A);

/// Primary text - Dark mode
const Color textPrimaryDark = Color(0xFFFFFFFF);

/// Secondary text - Light mode
const Color textSecondaryLight = Color(0xFF6B6B6B);

/// Secondary text - Dark mode
const Color textSecondaryDark = Color(0xFFB3B3B3);

/// Disabled text - Light mode
const Color textDisabledLight = Color(0xFF9E9E9E);

/// Disabled text - Dark mode
const Color textDisabledDark = Color(0xFF666666);

// =============================================================================
// GREY SCALE
// =============================================================================

const Color grey1 = Color(0xFF212121);
const Color grey2 = Color(0xFF424242);
const Color grey3 = Color(0xFF616161);
const Color grey4 = Color(0xFF757575);
const Color grey5 = Color(0xFF9E9E9E);
const Color grey6 = Color(0xFFBDBDBD);
const Color grey7 = Color(0xFFE0E0E0);
const Color grey8 = Color(0xFFEEEEEE);
const Color grey9 = Color(0xFFF5F5F5);
const Color grey10 = Color(0xFFFAFAFA);

// =============================================================================
// LEGACY COLOR ALIASES (for backward compatibility)
// =============================================================================

Color themeColor = raidenGold;
Color themeColor2 = raidenGold; // Unified to gold in dark mode too
Color whiteColor = sparkWhite;
Color blackColor = raidenBlack;
Color ginColor = const Color(0xFFE4EFE5);
Color bgcolor = backgroundLight;
Color darkblue = infoBlue;
Color yelloColor = electricYellow;
Color redColor = errorRed;
Color lightgrey = grey7;
Color darkmode = backgroundDark;
Color boxcolor = stormGray;
Color greycolor2 = grey5;
Color greycolor22 = const Color(0xFFA7AEC1);
Color perpulshadow = const Color(0xFFEDE3ED);
Color buttonColor = raidenGold;
Color blueColor = infoBlue;
Color greenColor = successGreen;
Color gradientColor = const Color(0xFF00D261);
Color brownColor = const Color(0xFF481F01);
Color orangeColor = warningAmber;
Color lightyellow = const Color(0xFFFFF4D6);
Color redgradient = const Color(0xFFFF6B6B);
Color yellowShadow = const Color(0xFFFFF1D3);
Color greentext = successGreen;
Color bordercolor = grey8;
Color blackColor2 = raidenBlack;
Color greyColor2 = grey6;
Color greyColor22 = const Color(0xFFA7AEC1);
Color darkblue2 = infoBlue;
Color yelloColor2 = electricYellow;
Color redColor2 = errorRed;
Color lightgrey2 = grey7;
Color lightBlack = const Color(0x73000000);
Color lightBlack2 = const Color(0xFF636777);
Color onoffColor = grey8;
Color onoffColor2 = grey8;
Color fevAndSearchColor = grey10;
Color lightblue = const Color(0xFFCCDBFD);
Color greenColor2 = const Color(0xFF2A9D8F);
Color lightGrey = grey6;
Color pinnetsColor = const Color(0xFFFFF8EC);
Color darkgrey = grey9;
Color darkbox = const Color(0xFF2EC4B6);
Color vehiclethemeColor = raidenGold;
Color bookablethemeColor = successGreen;
Color boatthemeColor = const Color(0xFF48CAE4);
Color spacethemeColor = const Color(0xFFF7A072);
Color parkingthemeColor = const Color(0xFF9D4EDD);
Color doctorthemeColor = infoBlue;
Color lightBackColor = const Color(0xFFFFF8E7);
Color baseColor = grey7;
Color highlight = grey9;
Color bgBlue = const Color(0xFFF6FAFD);
Color fillColor = stormGray;
Color boatThemColor = const Color(0xFF41ADE9);
Color parkingThemColor = const Color(0xFF8863D8);
Color bookableThemColor = raidenGold;
Color spaceThemColor = const Color(0xFF005DB2);
Color bgRed = const Color(0xFFFFF5F5);
Color bgYellow = const Color(0xFFFFFEE0);
Color bgPurple = const Color(0xFFFCF4FF);
Color acentColor = successGreen;
Color appyellow = raidenGold;
Color appgreen = successGreen;
Color pC1 = errorRed;
Color greenback = const Color(0xFF85D487);
Color pC2 = errorRed.withOpacity(.8);
Color sliderbg = const Color(0xFF636402);
Color sliderbg2 = stormGray;
Color lightYellow = const Color(0xFFFFF4D6);
Color lightBlue = const Color(0xFFCAE3F1);
Color circleBg = const Color(0xFFD9D0B2);
Color footerBorderColor = grey7;
Color footergreycolor2 = grey4;
Color justmixedwhiteColor = grey5;
Color greywhite = grey1;
Color blackshade = raidenBlack;

// =============================================================================
// RAIDEN SPECIFIC UI COLORS
// =============================================================================

/// Gold tint for card backgrounds
const Color goldTint = Color(0x1AFFB800);

/// Gold tint stronger for selection states
const Color goldTintStrong = Color(0x33FFB800);

/// Shimmer base color
const Color shimmerBase = Color(0xFFE0E0E0);

/// Shimmer highlight color
const Color shimmerHighlight = Color(0xFFF5F5F5);

/// Dark shimmer base
const Color shimmerBaseDark = Color(0xFF2D2D2D);

/// Dark shimmer highlight
const Color shimmerHighlightDark = Color(0xFF3D3D3D);

/// Map marker color - Pickup
const Color pickupMarker = successGreen;

/// Map marker color - Destination
const Color destinationMarker = raidenGold;

/// Route line color
const Color routeLine = raidenGold;

/// Driver marker color
const Color driverMarker = raidenBlack;

// =============================================================================
// SHADOW COLORS
// =============================================================================

/// Light mode shadow
const Color shadowLight = Color(0x1A000000);

/// Dark mode shadow
const Color shadowDark = Color(0x40000000);

/// Gold glow shadow for branded elements in dark mode
const Color goldGlow = Color(0x1AFFB800);

// =============================================================================
// GRADIENT DEFINITIONS
// =============================================================================

/// Primary gradient - Gold to Electric Yellow
const LinearGradient primaryGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [raidenGold, electricYellow],
);

/// Dark gradient - Background
const LinearGradient darkGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [raidenBlack, stormGray],
);

/// Lightning gradient - For shimmer effects
const LinearGradient lightningGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [raidenGold, sparkWhite, raidenGold],
  stops: [0.0, 0.5, 1.0],
);

/// Splash screen gradient
const LinearGradient splashGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [raidenBlack, midnight],
);

// =============================================================================
// COLOR NOTIFIERS - Theme State Management
// =============================================================================

class ColorNotifires with ChangeNotifier {
  bool isDark = sl<StorageService>().get("getDarkValue") ?? false;

  set setIsDark(value) {
    isDark = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Basic Getters
  // ---------------------------------------------------------------------------

  get getIsDark => isDark;

  // ---------------------------------------------------------------------------
  // Background Colors
  // ---------------------------------------------------------------------------

  Color get getbgcolor => isDark ? backgroundDark : backgroundLight;
  Color get getbgnextcolor => isDark ? charcoal : grey9;
  Color get getboxcolor => isDark ? stormGray : surfaceLight;
  Color get getcardcolor => isDark ? slate : surfaceLight;
  Color get getfevAndSearch => isDark ? backgroundDark : grey10;
  Color get getSurfaceColor => isDark ? surfaceDark : surfaceLight;
  Color get getElevatedSurface =>
      isDark ? elevatedSurfaceDark : elevatedSurfaceLight;

  // ---------------------------------------------------------------------------
  // Text Colors
  // ---------------------------------------------------------------------------

  Color get getwhiteblackColor => isDark ? textPrimaryDark : textPrimaryLight;
  Color get getblackwhiteColor => isDark ? textPrimaryLight : textPrimaryDark;
  Color get getwhitegreycolor2 => isDark ? sparkWhite : grey5;
  Color get getgreycolor2 => grey5;
  Color get getgreywhite => isDark ? sparkWhite : grey5;
  Color get getGrey1whiteColor => isDark ? sparkWhite : grey1;
  Color get getGrey2whiteColor => isDark ? sparkWhite : grey3;
  Color get getGrey3whiteColor => isDark ? sparkWhite : grey4;
  Color get getGrey4whiteColor => isDark ? sparkWhite : grey5;
  Color get getGrey5whiteColor => isDark ? sparkWhite : grey6;
  Color get getGrey6whiteColor => isDark ? sparkWhite : grey7;
  Color get getTextSecondary => isDark ? textSecondaryDark : textSecondaryLight;
  Color get getTextDisabled => isDark ? textDisabledDark : textDisabledLight;

  // ---------------------------------------------------------------------------
  // Theme / Brand Colors
  // ---------------------------------------------------------------------------

  Color get getthemeColor => raidenGold; // Consistent gold in both modes
  Color get getThemeColor => raidenGold;
  Color get getThemeWhiteColor => isDark ? sparkWhite : raidenGold;
  Color get getCategoryBox => isDark ? goldTint : goldTintStrong;
  Color get getAccentColor => raidenGold;

  // ---------------------------------------------------------------------------
  // UI Element Colors
  // ---------------------------------------------------------------------------

  Color get getlightblackColor => isDark ? stormGray : lightBlack;
  Color get getInVisibleBoxColor => isDark ? grey3 : grey7;
  Color get getwhitebluecolor => isDark ? sparkWhite : infoBlue;
  Color get getblackgreycolor2 => isDark ? textSecondaryDark : grey5;
  Color get getredcolor => errorRed;
  Color get getprocolor => electricYellow;
  Color get getlightblack => textSecondaryLight;
  Color get getbuttonscolor => isDark ? grey6 : grey7;
  Color get getbuttoncolor => isDark ? grey5 : grey8;
  Color get getdarkbluecolor => infoBlue;
  Color get getdarkscolor => isDark ? raidenBlack : backgroundLight;
  Color get getdarkwhiteColor => sparkWhite;
  Color get getblackblue => isDark ? infoBlue : raidenBlack;
  Color get getlightblackwhite => isDark ? raidenBlack : grey10;
  Color get getswitchcolor => isDark ? raidenGold : grey6;
  Color get getWhitePinnetsColor => isDark ? sparkWhite : pinnetsColor;
  Color get getWhiteToDarkGeryColor => isDark ? backgroundDark : grey9;
  Color get getDoctorModuleColor => isDark ? backgroundDark : infoBlue;
  Color get getBoxColor => isDark ? grey3 : grey8;

  // ---------------------------------------------------------------------------
  // Status Colors
  // ---------------------------------------------------------------------------

  Color get getSuccessColor => successGreen;
  Color get getWarningColor => warningAmber;
  Color get getErrorColor => errorRed;
  Color get getInfoColor => infoBlue;

  // ---------------------------------------------------------------------------
  // Shimmer Colors
  // ---------------------------------------------------------------------------

  Color get getBaseColor => isDark ? shimmerBaseDark : shimmerBase;
  Color get getHighlightColor =>
      isDark ? shimmerHighlightDark : shimmerHighlight;

  // ---------------------------------------------------------------------------
  // Shadow Colors
  // ---------------------------------------------------------------------------

  Color get getShadowColor => isDark ? shadowDark : shadowLight;
  Color get getGoldGlow => goldGlow;

  // ---------------------------------------------------------------------------
  // AppBar & Navigation
  // ---------------------------------------------------------------------------

  Color get getAppBarColor => isDark ? backgroundDark : surfaceLight;
  Color get getNavBarColor => isDark ? raidenBlack : surfaceLight;
  Color get getNavBarActiveColor => raidenGold;
  Color get getNavBarInactiveColor => isDark ? grey5 : grey4;

  // ---------------------------------------------------------------------------
  // Button Colors
  // ---------------------------------------------------------------------------

  Color get getPrimaryButtonColor => raidenGold;
  Color get getPrimaryButtonTextColor => raidenBlack;
  Color get getSecondaryButtonBorder => isDark ? sparkWhite : raidenBlack;
  Color get getSecondaryButtonText => isDark ? sparkWhite : raidenBlack;
  Color get getOutlinedGoldBorder => raidenGold;
  Color get getOutlinedGoldText => raidenGold;
  Color get getDisabledButtonColor => isDark ? grey3 : grey6;
  Color get getDisabledButtonTextColor => isDark ? grey5 : grey4;

  // ---------------------------------------------------------------------------
  // Input Field Colors
  // ---------------------------------------------------------------------------

  Color get getInputFillColor => isDark ? stormGray : grey9;
  Color get getInputBorderColor => isDark ? grey3 : grey7;
  Color get getInputFocusBorderColor => raidenGold;
  Color get getInputErrorBorderColor => errorRed;
  Color get getInputHintColor => isDark ? grey5 : grey4;

  // ---------------------------------------------------------------------------
  // Card & Container Colors
  // ---------------------------------------------------------------------------

  Color get getCardBackground => isDark ? slate : surfaceLight;
  Color get getCardBorder => isDark ? grey3 : grey8;
  Color get getSelectedCardBorder => raidenGold;
  Color get getSelectedCardBackground => goldTint;

  // ---------------------------------------------------------------------------
  // Divider Colors
  // ---------------------------------------------------------------------------

  Color get getDividerColor => isDark ? grey3 : grey8;

  // ---------------------------------------------------------------------------
  // Map Colors
  // ---------------------------------------------------------------------------

  Color get getPickupMarker => pickupMarker;
  Color get getDestinationMarker => destinationMarker;
  Color get getRouteColor => routeLine;
  Color get getDriverMarker => driverMarker;
}

late ColorNotifires notifires;
