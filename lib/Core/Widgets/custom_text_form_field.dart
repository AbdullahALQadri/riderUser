import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:provider/provider.dart';
import 'package:riden_user_app/Core/Utils/translate.dart';
import 'package:riden_user_app/Core/Extensions/workspace.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Config/Themes/app_theme.dart';

// ============================================================================
// RAIDEN DESIGN SYSTEM - Text Form Fields
// Modern input fields with gold accent on focus
// ============================================================================

/// Advanced text field with Raiden styling.
///
/// Features:
/// - Gold border on focus
/// - Smooth border radius (12px)
/// - Validation with error styling
/// - Success indicator
class TextFieldAdvance extends StatefulWidget {
  final String txt;
  final Icon? icons;
  final Color? backgroundColor;
  final TextInputType inputType;
  final TextEditingController textEditingControllerCommon;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int? maxlines;
  final int? minlines;
  final int? maxlength;
  final String? counterText;
  final TextAlign inputAlignment;
  final TextInputAction? textInputAction;
  final String? Function(String?)? onChange;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final bool readOnly;
  final String? suffixtext;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;
  final Color? cursorColor;
  final Widget? suffixIcon;
  final Widget? prefixIcon;

  const TextFieldAdvance({
    super.key,
    required this.txt,
    this.backgroundColor,
    this.textStyle,
    this.cursorColor,
    this.hintStyle,
    this.icons,
    required this.textEditingControllerCommon,
    required this.inputType,
    this.validator,
    this.textInputAction,
    this.onTap,
    this.focusNode,
    this.maxlines,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.maxlength,
    this.onChange,
    this.minlines,
    this.counterText,
    required this.inputAlignment,
    this.readOnly = false,
    this.suffixtext,
    this.suffixIcon,
    this.prefixIcon,
  });

  @override
  State<TextFieldAdvance> createState() => _TextFieldAdvanceState();
}

class _TextFieldAdvanceState extends State<TextFieldAdvance> {
  late final FocusNode _internalFocusNode;
  bool isValid = false;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode;

  @override
  void initState() {
    super.initState();
    _internalFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _internalFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return TextFormField(
      readOnly: widget.readOnly,
      maxLength: widget.maxlength,
      textInputAction: widget.textInputAction,
      textAlign: widget.inputAlignment,
      maxLines: widget.maxlines,
      minLines: widget.minlines,
      controller: widget.textEditingControllerCommon,
      keyboardType: widget.inputType,
      focusNode: _effectiveFocusNode,
      autofocus: false,
      enabled: true,
      textCapitalization: widget.inputType == TextInputType.emailAddress
          ? TextCapitalization.none
          : TextCapitalization.words,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator,
      cursorWidth: 1.5,
      cursorColor: widget.cursorColor ?? raidenGold,
      style: widget.textStyle ?? bodyLarge(context),
      onTap: widget.onTap,
      decoration: InputDecoration(
        suffixText: widget.suffixtext,
        filled: true,
        counterText: widget.counterText,
        counterStyle: labelMedium(context),
        suffixIcon: widget.suffixIcon ??
            (isValid
                ? const Icon(Icons.check_circle, color: successGreen, size: 20)
                : null),
        prefixIcon: widget.prefixIcon ?? widget.icons,
        errorStyle: captionText(context, color: errorRed),
        // Error border - red
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        // Focused error border - red
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        hintText: widget.txt,
        hintStyle: widget.hintStyle ??
            bodyLarge(context, color: notifier.getInputHintColor),
        fillColor: widget.backgroundColor ?? notifier.getInputFillColor,
        enabled: true,
        // Default border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: BorderSide(
            color: notifier.getInputBorderColor,
            width: 1.5,
          ),
        ),
        // Focused border - Raiden Gold
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(
            color: raidenGold,
            width: 2,
          ),
        ),
        // Disabled border
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: BorderSide(
            color: notifier.getDisabledButtonColor,
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: RaidenSpacing.lg,
          vertical: RaidenSpacing.lg,
        ),
      ),
      onChanged: widget.onChange,
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
    );
  }
}

/// International phone field with Raiden styling.
class IntelPhoneFieldRefs extends StatefulWidget {
  final TextEditingController textEditingControllerCommons;
  final String? Function(PhoneNumber?)? validator;
  final String? Function(PhoneNumber?)? onChanged;
  final void Function(Country)? oncountryChanged;
  final String? selectedcountry;
  final String? hintText;
  final String? defultcountry;
  final bool readOnly;
  final bool isenable;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final AutovalidateMode? autovalidateMode;

  const IntelPhoneFieldRefs({
    super.key,
    required this.textEditingControllerCommons,
    this.validator,
    this.onChanged,
    this.oncountryChanged,
    this.selectedcountry,
    this.onTap,
    this.defultcountry,
    this.readOnly = false,
    this.suffixIcon,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.hintText,
    this.isenable = true,
  });

  @override
  State<IntelPhoneFieldRefs> createState() => _IntelPhoneFieldRefState();
}

class _IntelPhoneFieldRefState extends State<IntelPhoneFieldRefs> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final FocusNode focusNode;
  String? phoneError;

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
  }

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);

    return IntlPhoneField(
      onTap: widget.onTap,
      autovalidateMode: widget.autovalidateMode,
      flagsButtonPadding: const EdgeInsets.only(left: RaidenSpacing.md),
      dropdownIconPosition: IconPosition.trailing,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      enabled: widget.isenable,
      readOnly: widget.readOnly,
      dropdownTextStyle: bodyMedium(context),
      pickerDialogStyle: PickerDialogStyle(
        backgroundColor: notifires.getCardBackground,
        width: 330,
        listTileDivider: Container(
          height: 1,
          width: 330,
          color: notifires.getDividerColor,
        ),
        listTilePadding:
            const EdgeInsets.symmetric(horizontal: RaidenSpacing.md),
        countryNameStyle: bodyMedium(context),
        countryCodeStyle:
            bodyMedium(context, color: notifires.getTextSecondary),
        searchFieldPadding: const EdgeInsets.all(RaidenSpacing.md),
        searchFieldInputDecoration: InputDecoration(
          hintText: "Search Country".translate(context),
          hintStyle: bodyMedium(context, color: notifires.getInputHintColor),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: RaidenSpacing.lg,
            vertical: RaidenSpacing.md,
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(RaidenRadius.md),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: raidenGold, width: 2),
            borderRadius: BorderRadius.circular(RaidenRadius.md),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(RaidenRadius.md),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(RaidenRadius.md),
          ),
          fillColor: notifires.getInputFillColor,
          filled: true,
          suffixIcon: widget.suffixIcon ?? const SizedBox(),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: notifires.getInputHintColor,
          ),
        ),
      ),
      controller: widget.textEditingControllerCommons,
      dropdownIcon: Icon(
        Icons.arrow_drop_down,
        color: notifires.getTextSecondary,
      ),
      onChanged: (phone) {
        final countryCode = phone.countryISOCode;
        String number = phone.number;
        if (countryCode == 'MY') {
          if (number.startsWith('0')) {
            number = number.substring(1);
          }
          if (number.length > 9) {
            number = number.substring(0, 9);
            widget.textEditingControllerCommons.text = number;
            widget.textEditingControllerCommons.selection =
                TextSelection.fromPosition(
              TextPosition(offset: number.length),
            );
          }
        }
        widget.onChanged?.call(
          PhoneNumber(
            countryISOCode: phone.countryISOCode,
            countryCode: phone.countryCode,
            number: number,
          ),
        );
      },
      validator: widget.validator,
      onCountryChanged: widget.oncountryChanged,
      initialValue: widget.selectedcountry,
      cursorColor: raidenGold,
      style: bodyLarge(context),
      textAlign: TextAlign.start,
      focusNode: focusNode,
      autofocus: false,
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.call,
          color: raidenGold,
        ),
        filled: true,
        fillColor: notifires.getInputFillColor,
        hintText: widget.hintText ?? "Mobile Phone".translate(context),
        hintStyle: bodyLarge(context, color: notifires.getInputHintColor),
        border: const OutlineInputBorder(),
        counterText: "",
        enabled: true,
        errorStyle: captionText(context, color: errorRed),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: RaidenSpacing.lg,
          vertical: RaidenSpacing.lg,
        ),
        // Default border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: BorderSide(
            color: notifires.getInputBorderColor,
            width: 1.5,
          ),
        ),
        // Focused border - Raiden Gold
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(
            color: raidenGold,
            width: 2,
          ),
        ),
        // Error border
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(
            color: errorRed,
            width: 1.5,
          ),
        ),
        // Focused error border
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RaidenRadius.md),
          borderSide: const BorderSide(
            color: errorRed,
            width: 2,
          ),
        ),
      ),
      initialCountryCode: widget.defultcountry ?? defaultCountry,
    );
  }
}

/// Keyboard done button with Raiden styling.
class KeyboardDoneButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool hideKeyboard;
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const KeyboardDoneButton({
    super.key,
    this.onTap,
    this.hideKeyboard = true,
    this.label = "Done",
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return InkWell(
      onTap: () {
        if (hideKeyboard) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
        if (onTap != null) onTap!();
      },
      child: Container(
        color: notifier.getbgcolor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RaidenSpacing.lg,
                vertical: RaidenSpacing.xs,
              ),
              child: Container(
                height: 40,
                width: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: backgroundColor ?? raidenGold,
                  borderRadius: BorderRadius.circular(RaidenRadius.sm),
                  boxShadow: RaidenShadows.elevation1,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: RaidenTypography.fontFamilyFallback,
                    color: textColor ?? raidenBlack,
                    fontSize: RaidenTypography.bodyLarge,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Search text field with Raiden styling - pill shape.
class RaidenSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool readOnly;
  final bool autofocus;

  const RaidenSearchField({
    super.key,
    required this.controller,
    this.hintText = 'Where to?',
    this.onTap,
    this.onChanged,
    this.onClear,
    this.readOnly = false,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = Provider.of<ColorNotifires>(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(RaidenRadius.full),
        boxShadow: RaidenShadows.elevation2,
      ),
      child: TextField(
        controller: controller,
        onTap: onTap,
        onChanged: onChanged,
        readOnly: readOnly,
        autofocus: autofocus,
        cursorColor: raidenGold,
        style: bodyLarge(context),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: bodyLarge(context, color: notifier.getInputHintColor),
          filled: true,
          fillColor: notifier.getElevatedSurface,
          prefixIcon: const Icon(
            Icons.bolt,
            color: raidenGold,
          ),
          suffixIcon: controller.text.isNotEmpty && onClear != null
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: notifier.getTextSecondary,
                    size: 20,
                  ),
                  onPressed: onClear,
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(RaidenRadius.full),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(RaidenRadius.full),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(RaidenRadius.full),
            borderSide: const BorderSide(color: raidenGold, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: RaidenSpacing.lg,
            vertical: RaidenSpacing.md,
          ),
        ),
      ),
    );
  }
}

// Phone length map for validation
final Map<String, int> phoneLengths = {
  'AF': 9,
  'AL': 9,
  'DZ': 9,
  'AS': 10,
  'AD': 6,
  'AO': 9,
  'AI': 7,
  'AG': 7,
  'AR': 10,
  'AM': 8,
  'AW': 7,
  'AU': 9,
  'AT': 10,
  'AZ': 9,
  'BS': 7,
  'BH': 8,
  'BD': 10,
  'BB': 7,
  'BY': 9,
  'BE': 9,
  'BZ': 7,
  'BJ': 8,
  'BM': 7,
  'BT': 8,
  'BO': 8,
  'BA': 8,
  'BW': 8,
  'BR': 11,
  'IO': 7,
  'VG': 7,
  'BN': 7,
  'BG': 9,
  'BF': 8,
  'BI': 8,
  'KH': 9,
  'CM': 9,
  'CA': 10,
  'CV': 7,
  'KY': 7,
  'CF': 8,
  'TD': 8,
  'CL': 9,
  'CN': 11,
  'CX': 9,
  'CC': 6,
  'CO': 10,
  'KM': 7,
  'CK': 5,
  'CR': 8,
  'HR': 9,
  'CU': 8,
  'CY': 8,
  'CZ': 9,
  'CD': 9,
  'DK': 8,
  'DJ': 6,
  'DM': 7,
  'DO': 10,
  'TL': 7,
  'EC': 9,
  'EG': 10,
  'SV': 8,
  'GQ': 9,
  'ER': 7,
  'EE': 8,
  'ET': 9,
  'FJ': 7,
  'FI': 10,
  'FR': 9,
  'GA': 7,
  'GM': 7,
  'GE': 9,
  'DE': 11,
  'GH': 9,
  'GI': 8,
  'GR': 10,
  'GL': 6,
  'GD': 7,
  'GU': 10,
  'GT': 8,
  'GN': 9,
  'GW': 7,
  'GY': 7,
  'HT': 8,
  'HN': 8,
  'HK': 8,
  'HU': 9,
  'IS': 7,
  'IN': 10,
  'ID': 10,
  'IR': 10,
  'IQ': 10,
  'IE': 9,
  'IL': 9,
  'IT': 10,
  'JM': 7,
  'JP': 10,
  'JO': 9,
  'KZ': 10,
  'KE': 9,
  'KI': 8,
  'KW': 8,
  'KG': 9,
  'LA': 10,
  'LV': 8,
  'LB': 8,
  'LS': 8,
  'LR': 7,
  'LY': 9,
  'LI': 7,
  'LT': 8,
  'LU': 9,
  'MO': 8,
  'MK': 8,
  'MG': 9,
  'MW': 9,
  'MY': 9,
  'MV': 7,
  'ML': 8,
  'MT': 8,
  'MH': 7,
  'MR': 8,
  'MU': 7,
  'YT': 9,
  'MX': 10,
  'FM': 7,
  'MD': 8,
  'MC': 9,
  'MN': 8,
  'ME': 8,
  'MS': 7,
  'MA': 9,
  'MZ': 9,
  'MM': 9,
  'NA': 9,
  'NR': 7,
  'NP': 10,
  'NL': 9,
  'AN': 9,
  'NC': 6,
  'NZ': 9,
  'NI': 8,
  'NE': 8,
  'NG': 10,
  'NU': 4,
  'NF': 6,
  'KP': 10,
  'MP': 10,
  'NO': 8,
  'OM': 8,
  'PK': 10,
  'PW': 7,
  'PA': 8,
  'PG': 8,
  'PY': 9,
  'PE': 9,
  'PH': 10,
  'PL': 9,
  'PT': 9,
  'PR': 10,
  'QA': 8,
  'CG': 9,
  'RE': 9,
  'RO': 10,
  'RU': 10,
  'RW': 9,
  'BL': 9,
  'SH': 5,
  'KN': 7,
  'LC': 7,
  'MF': 9,
  'PM': 6,
  'VC': 7,
  'WS': 7,
  'SM': 9,
  'ST': 7,
  'SA': 9,
  'SN': 9,
  'RS': 9,
  'SC': 7,
  'SL': 8,
  'SG': 8,
  'SX': 10,
  'SK': 9,
  'SI': 9,
  'SB': 7,
  'SO': 7,
  'ZA': 9,
  'KR': 10,
  'SS': 9,
  'ES': 9,
  'LK': 10,
  'SD': 9,
  'SR': 7,
  'SJ': 8,
  'SZ': 8,
  'SE': 7,
  'CH': 9,
  'SY': 9,
  'TW': 10,
  'TJ': 9,
  'TZ': 9,
  'TH': 9,
  'TG': 8,
  'TK': 4,
  'TO': 5,
  'TT': 7,
  'TN': 8,
  'TR': 10,
  'TM': 8,
  'TC': 7,
  'TV': 5,
  'UG': 9,
  'UA': 10,
  'AE': 9,
  'GB': 10,
  'US': 10,
  'UY': 9,
  'UZ': 9,
  'VU': 7,
  'VA': 9,
  'VE': 10,
  'VN': 10,
  'WF': 6,
  'YE': 9,
  'ZM': 9,
  'ZW': 9,
};
