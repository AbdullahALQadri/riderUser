import 'package:flutter/material.dart';
import 'package:ride_on/core/utils/theme/project_color.dart';
import 'package:ride_on/core/widgets/custom_text_form_field.dart';

class EditableTextField extends StatelessWidget {
  final Icon icons;
  final String hint;
  final TextEditingController controller;
  final TextInputType inputType;
  final VoidCallback? onEditTap;

  const EditableTextField({
    super.key,
    required this.icons,
    required this.hint,
    required this.controller,
    this.inputType = TextInputType.name,
    this.onEditTap,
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
