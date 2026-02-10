import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Button Components
// Primary, Secondary, Outlined, Text, and Icon Buttons
// ============================================================================

/// Primary button with Raiden Gold styling and optional loading state.
///
/// Features:
/// - Raiden Gold background with black text
/// - Lightning icon support
/// - Loading state with circular progress indicator
/// - Disabled state handling
/// - Consistent 52px height, 12px border radius
///
/// Example:
/// ```dart
/// AppButton(
///   text: 'Confirm Raiden',
///   onPressed: _handleConfirm,
///   isLoading: state is BookingLoading,
///   icon: Icons.bolt,
/// )
/// ```
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? disabledColor;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool showShadow;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.backgroundColor,
    this.textColor,
    this.disabledColor,
    this.icon,
    this.width,
    this.height = 52.0,
    this.borderRadius = 12.0,
    this.padding,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveBackgroundColor =
        backgroundColor ?? notifier.getPrimaryButtonColor;
    final effectiveTextColor = textColor ?? notifier.getPrimaryButtonTextColor;
    final effectiveDisabledColor =
        disabledColor ?? notifier.getDisabledButtonColor;
    final effectiveDisabledTextColor = notifier.getDisabledButtonTextColor;

    final isDisabled = !isEnabled || isLoading;

    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow && !isDisabled ? RaidenShadows.elevation2 : null,
      ),
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: padding ??
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          backgroundColor:
              isDisabled ? effectiveDisabledColor : effectiveBackgroundColor,
          disabledBackgroundColor: effectiveDisabledColor,
          foregroundColor: effectiveTextColor,
          disabledForegroundColor: effectiveDisabledTextColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: isDisabled
                          ? effectiveDisabledTextColor
                          : effectiveTextColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text.translate(context),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: RaidenTypography.labelLarge,
                        fontWeight: FontWeight.w600,
                        color: isDisabled
                            ? effectiveDisabledTextColor
                            : effectiveTextColor,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Secondary/outlined button with Raiden Black border.
///
/// Features:
/// - Transparent background with black/white border
/// - Adapts to dark/light mode
/// - Same height and radius as primary button
class AppOutlinedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final Color? borderColor;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final double borderWidth;

  const AppOutlinedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.borderColor,
    this.textColor,
    this.icon,
    this.width,
    this.height = 52.0,
    this.borderRadius = 12.0,
    this.borderWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveBorderColor =
        borderColor ?? notifier.getSecondaryButtonBorder;
    final effectiveTextColor = textColor ?? notifier.getSecondaryButtonText;

    final isDisabled = !isEnabled || isLoading;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(
            color: isDisabled
                ? notifier.getDisabledButtonColor
                : effectiveBorderColor,
            width: borderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: isDisabled
                          ? notifier.getDisabledButtonTextColor
                          : effectiveTextColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text.translate(context),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: RaidenTypography.labelLarge,
                        fontWeight: FontWeight.w500,
                        color: isDisabled
                            ? notifier.getDisabledButtonTextColor
                            : effectiveTextColor,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Outlined button with Raiden Gold border and text.
///
/// Features:
/// - Transparent background with gold border
/// - Gold text color
/// - Premium look for highlighted secondary actions
class AppOutlinedGoldButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final double borderWidth;

  const AppOutlinedGoldButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.width,
    this.height = 52.0,
    this.borderRadius = 12.0,
    this.borderWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final isDisabled = !isEnabled || isLoading;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          backgroundColor: isDisabled ? Colors.transparent : goldTint,
          side: BorderSide(
            color: isDisabled ? notifier.getDisabledButtonColor : raidenGold,
            width: borderWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: const AlwaysStoppedAnimation<Color>(raidenGold),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: isDisabled
                          ? notifier.getDisabledButtonTextColor
                          : raidenGold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text.translate(context),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: RaidenTypography.fontFamilyFallback,
                        fontSize: RaidenTypography.labelLarge,
                        fontWeight: FontWeight.w500,
                        color: isDisabled
                            ? notifier.getDisabledButtonTextColor
                            : raidenGold,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Text button for less prominent actions.
///
/// Features:
/// - Raiden Gold text by default
/// - No background or border
/// - Supports leading and trailing icons
class AppTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color? textColor;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double? fontSize;

  const AppTextButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isEnabled = true,
    this.textColor,
    this.leadingIcon,
    this.trailingIcon,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveTextColor = textColor ?? raidenGold;
    final disabledColor = notifier.getDisabledButtonTextColor;

    return TextButton(
      onPressed: isEnabled ? onPressed : null,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(
              leadingIcon,
              color: isEnabled ? effectiveTextColor : disabledColor,
              size: 18,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text.translate(context),
            style: TextStyle(
              fontFamily: RaidenTypography.fontFamilyFallback,
              fontSize: fontSize ?? RaidenTypography.labelLarge,
              fontWeight: FontWeight.w500,
              color: isEnabled ? effectiveTextColor : disabledColor,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(
              trailingIcon,
              color: isEnabled ? effectiveTextColor : disabledColor,
              size: 18,
            ),
          ],
        ],
      ),
    );
  }
}

/// Circular icon button with consistent styling.
///
/// Features:
/// - Round shape for action buttons (call, message, share)
/// - Supports filled and outlined variants
/// - Consistent 48x48 touch target
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double size;
  final double iconSize;
  final double borderRadius;
  final bool isCircular;
  final bool showBorder;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isEnabled = true,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.size = 48.0,
    this.iconSize = 24.0,
    this.borderRadius = 12.0,
    this.isCircular = false,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveBackgroundColor =
        backgroundColor ?? notifier.getCardBackground;
    final effectiveIconColor = iconColor ?? notifier.getwhiteblackColor;
    final effectiveBorderColor = borderColor ?? notifier.getCardBorder;
    final effectiveRadius = isCircular ? size / 2 : borderRadius;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: showBorder
                ? Border.all(
                    color: effectiveBorderColor,
                    width: 1.5,
                  )
                : null,
            boxShadow: RaidenShadows.elevation1,
          ),
          child: Icon(
            icon,
            color: isEnabled
                ? effectiveIconColor
                : notifier.getDisabledButtonTextColor,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

/// Circular icon button with gold outline - for actions like call, message.
class AppIconButtonOutlinedGold extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final double size;
  final double iconSize;

  const AppIconButtonOutlinedGold({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isEnabled = true,
    this.size = 48.0,
    this.iconSize = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: isEnabled ? raidenGold : notifier.getDisabledButtonColor,
              width: 2.0,
            ),
          ),
          child: Icon(
            icon,
            color: isEnabled ? raidenGold : notifier.getDisabledButtonTextColor,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

/// Floating Action Button with Raiden styling.
///
/// Features:
/// - Gold background with black icon
/// - Consistent 56px size
/// - Shadow for floating effect
class RaidenFAB extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final double size;
  final double iconSize;
  final String? tooltip;

  const RaidenFAB({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isEnabled = true,
    this.size = 56.0,
    this.iconSize = 28.0,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: RaidenShadows.elevation3,
      ),
      child: Material(
        color: isEnabled ? raidenGold : notifier.getDisabledButtonColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          customBorder: const CircleBorder(),
          child: Tooltip(
            message: tooltip ?? '',
            child: Center(
              child: Icon(
                icon,
                color: isEnabled
                    ? raidenBlack
                    : notifier.getDisabledButtonTextColor,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small chip-style button for quick actions.
///
/// Features:
/// - Compact size for inline use
/// - Pill shape (full radius)
/// - Light background with text
class AppChipButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isSelected;
  final IconData? icon;

  const AppChipButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isSelected = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(RaidenRadius.full),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RaidenSpacing.lg,
            vertical: RaidenSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? goldTintStrong : notifier.getCardBackground,
            borderRadius: BorderRadius.circular(RaidenRadius.full),
            border: Border.all(
              color: isSelected ? raidenGold : notifier.getCardBorder,
              width: isSelected ? 2.0 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? raidenGold : notifier.getTextSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                text.translate(context),
                style: TextStyle(
                  fontFamily: RaidenTypography.fontFamilyFallback,
                  fontSize: RaidenTypography.labelMedium,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? raidenGold : notifier.getwhiteblackColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
