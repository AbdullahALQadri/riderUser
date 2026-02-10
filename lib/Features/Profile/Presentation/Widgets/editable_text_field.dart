import 'package:flutter/material.dart';
import 'package:riden_user_app/Config/Themes/app_colors.dart';
import 'package:riden_user_app/Core/Widgets/custom_text_form_field.dart';

class EditableTextField extends StatelessWidget {
  final Icon icons;
  final String hint;
  final TextEditingController controller;
  final TextInputType inputType;
  final VoidCallback? onEditTap;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const EditableTextField({
    super.key,
    required this.icons,
    required this.hint,
    required this.controller,
    this.inputType = TextInputType.name,
    this.onEditTap,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    if (onEditTap == null) {
      return TextFieldAdvance(
        icons: icons,
        txt: hint,
        textEditingControllerCommon: controller,
        inputType: inputType,
        inputAlignment: TextAlign.start,
        focusNode: focusNode,
        textInputAction: textInputAction,
        onFieldSubmitted: onFieldSubmitted,
      );
    }

    return Stack(
      children: [
        TextFieldAdvance(
          icons: icons,
          txt: hint,
          readOnly: true,
          textEditingControllerCommon: controller,
          inputType: inputType,
          inputAlignment: TextAlign.start,
        ),
        Positioned(
          right: 10,
          top: 0,
          bottom: 0,
          left: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: onEditTap,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      color: themeColor.withValues(alpha: .7),
                      height: 30,
                      width: 30,
                      child: Icon(
                        Icons.mode,
                        color: blackColor,
                        size: 17,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
