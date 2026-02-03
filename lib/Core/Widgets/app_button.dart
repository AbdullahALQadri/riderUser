import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ride_on/Config/Themes/app_colors.dart';
import 'package:ride_on/Config/Themes/app_theme.dart';
import 'package:ride_on/Core/Utils/translate.dart';

/// A primary button with consistent styling and optional loading state.
///
/// Features:
/// - Automatic translation of text
/// - Loading state with circular progress indicator
/// - Disabled state handling
/// - Consistent app theming
///
/// Example:
/// ```dart
/// AppButton(
///   text: 'Sign In',
///   onPressed: _handleSignIn,
///   isLoading: state is LoginLoading,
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
    this.height = 50.0,
    this.borderRadius = 8.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = backgroundColor ?? themeColor;
    final effectiveTextColor = textColor ?? blackColor;
    final effectiveDisabledColor = disabledColor ?? Colors.grey[400]!;

    final isDisabled = !isEnabled || isLoading;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: padding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          backgroundColor:
              isDisabled ? effectiveDisabledColor : effectiveBackgroundColor,
          disabledBackgroundColor: effectiveDisabledColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text.translate(context),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: largeHeadingMedium.copyWith(
                      color: isDisabled ? Colors.grey[600] : effectiveTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(
                      icon,
                      color: isDisabled ? Colors.grey[600] : effectiveTextColor,
                      size: 20,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// A secondary/outlined button variant.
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
    this.height = 50.0,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveBorderColor = borderColor ?? notifier.getGrey3whiteColor;
    final effectiveTextColor = textColor ?? notifier.getwhiteblackColor;

    final isDisabled = !isEnabled || isLoading;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(
            color: isDisabled ? Colors.grey[400]! : effectiveBorderColor,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text.translate(context),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: heading3Grey1(context).copyWith(
                      color: isDisabled ? Colors.grey[400] : effectiveTextColor,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(
                      icon,
                      color: isDisabled ? Colors.grey[400] : effectiveTextColor,
                      size: 20,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// A text button for less prominent actions.
class AppTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color? textColor;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  const AppTextButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isEnabled = true,
    this.textColor,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? themeColor;

    return TextButton(
      onPressed: isEnabled ? onPressed : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(
              leadingIcon,
              color: isEnabled ? effectiveTextColor : Colors.grey[400],
              size: 18,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            text.translate(context),
            style: heading3Grey1(context).copyWith(
              color: isEnabled ? effectiveTextColor : Colors.grey[400],
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 4),
            Icon(
              trailingIcon,
              color: isEnabled ? effectiveTextColor : Colors.grey[400],
              size: 18,
            ),
          ],
        ],
      ),
    );
  }
}

/// An icon button with consistent styling.
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final double borderRadius;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isEnabled = true,
    this.backgroundColor,
    this.iconColor,
    this.size = 40.0,
    this.iconSize = 20.0,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);
    final effectiveBackgroundColor =
        backgroundColor ?? notifier.getblackwhiteColor;
    final effectiveIconColor = iconColor ?? notifier.getGrey3whiteColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(
            icon,
            color: isEnabled ? effectiveIconColor : Colors.grey[400],
            size: iconSize,
          ),
        ),
      ),
    );
  }
}
