import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

/// A reusable text field widget with built-in focus management and consistent styling.
///
/// Features:
/// - Automatic focus navigation to [nextFocusNode] on field submission
/// - Consistent styling matching the app theme
/// - Support for validation, icons, and input formatting
///
/// Example:
/// ```dart
/// AppTextField(
///   controller: _nameController,
///   focusNode: _nameFocusNode,
///   nextFocusNode: _emailFocusNode,
///   hint: 'Enter your name',
///   prefixIcon: Icon(Icons.person),
///   validator: (value) => value?.isEmpty == true ? 'Required' : null,
/// )
/// ```
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocusNode;
  final String hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final VoidCallback? onTap;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final String? counterText;
  final String? suffixText;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final AutovalidateMode autovalidateMode;

  const AppTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.nextFocusNode,
    required this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.counterText,
    this.suffixText,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.backgroundColor,
    this.textStyle,
    this.hintStyle,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    // Determine text input action based on whether there's a next field
    final effectiveTextInputAction = textInputAction ??
        (nextFocusNode != null ? TextInputAction.next : TextInputAction.done);

    // Determine text capitalization based on keyboard type
    final effectiveTextCapitalization =
        keyboardType == TextInputType.emailAddress
            ? TextCapitalization.none
            : textCapitalization == TextCapitalization.none
                ? TextCapitalization.words
                : textCapitalization;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: effectiveTextInputAction,
      obscureText: obscureText,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textCapitalization: effectiveTextCapitalization,
      textAlign: textAlign,
      autovalidateMode: autovalidateMode,
      validator: validator,
      cursorWidth: 1,
      cursorColor: notifier.getwhiteblackColor,
      style: textStyle ?? regular2(context),
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: (value) {
        // First call the custom onFieldSubmitted if provided
        onFieldSubmitted?.call(value);

        // Then handle focus navigation
        if (nextFocusNode != null) {
          nextFocusNode!.requestFocus();
        } else {
          focusNode.unfocus();
        }
      },
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: hintStyle ?? regular3(context),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        suffixText: suffixText,
        counterText: counterText,
        counterStyle:
            smallHeadingMedium.copyWith(color: notifier.getGrey2whiteColor),
        filled: true,
        fillColor: backgroundColor ?? notifier.getBoxColor,
        enabled: enabled,
        errorStyle: regular(context).copyWith(color: pC1),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: notifier.getBoxColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: notifier.getBoxColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: notifier.getBoxColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: notifier.getBoxColor),
        ),
      ),
    );
  }
}

/// A password text field with built-in visibility toggle.
class AppPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocusNode;
  final String hint;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final TextInputAction? textInputAction;

  const AppPasswordField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.nextFocusNode,
    required this.hint,
    this.prefixIcon,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.textInputAction,
  });

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscureText = true;

  void _toggleVisibility() {
    setState(() => _obscureText = !_obscureText);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      nextFocusNode: widget.nextFocusNode,
      hint: widget.hint,
      prefixIcon: widget.prefixIcon,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      obscureText: _obscureText,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      textCapitalization: TextCapitalization.none,
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey,
        ),
        onPressed: _toggleVisibility,
      ),
    );
  }
}

/// A multiline text field for longer text input.
class AppTextArea extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int maxLines;
  final int? minLines;
  final int? maxLength;

  const AppTextArea({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.prefixIcon,
    this.validator,
    this.onChanged,
    this.maxLines = 5,
    this.minLines = 3,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      prefixIcon: prefixIcon,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
    );
  }
}
