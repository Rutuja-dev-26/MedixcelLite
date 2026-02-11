import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LabeledNumberField extends StatelessWidget {
  final String label;
  final IconData? labelIcon;
  final ImageProvider? labelImage;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool showAsterisk;
  final int? maxLength;
  final bool isDigitsOnly;

  const LabeledNumberField({
    super.key,
    required this.label,
    this.labelIcon,
    this.labelImage,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.showAsterisk = false,
    this.maxLength,
    this.isDigitsOnly = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        if (isDigitsOnly) FilteringTextInputFormatter.digitsOnly,
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (labelIcon != null) ...[
              Icon(labelIcon, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 6),
            ] else if (labelImage != null) ...[
              Image(
                image: labelImage!,
                width: 20,
                height: 20,
                color: Colors.blueGrey,
                colorBlendMode: BlendMode.srcIn,
              ),
              const SizedBox(width: 6),
            ],
            // 👇 Replaced Text with RichText
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: showAsterisk
                    ? const [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
                    : [],
              ),
            ),
          ],
        ),
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        border: InputBorder.none,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
        ),
      ),
    );
  }
}
