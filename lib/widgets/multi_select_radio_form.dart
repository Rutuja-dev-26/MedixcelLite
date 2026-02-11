import 'package:flutter/material.dart';

class MultiSelectRadioForm extends FormField<List<String>> {
  MultiSelectRadioForm({
    super.key,
    required String label,
    IconData? labelIcon,
    ImageProvider? labelImage,
    required List<String> options,
    List<String>? initialSelected,
    ValueChanged<List<String>>? onChanged,
    bool showAsterisk = false,
    FormFieldValidator<List<String>>? validator,
  }) : super(
    initialValue: initialSelected ?? [],
    validator: validator,
    builder: (state) {
      List<String> _selectedValues;
      if(initialSelected!=null&&initialSelected!.isNotEmpty){
        _selectedValues = initialSelected;
      }
      else {
        _selectedValues = state.value ?? [];
      }

      void _toggleSelection(String value) {
        _selectedValues = [value]; // single selection
        state.didChange(_selectedValues);
        onChanged?.call(_selectedValues);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label row
          Row(
            children: [
              if (labelIcon != null) ...[
                Icon(labelIcon, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 6),
              ] else if (labelImage != null) ...[
                Image(
                  image: labelImage,
                  width: 20,
                  height: 20,
                  color: Colors.blueGrey,
                  colorBlendMode: BlendMode.srcIn,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      if (showAsterisk)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Options
          Wrap(
            spacing: 16,
            children: options.map((option) {
              final isSelected = _selectedValues.contains(option);
              return InkWell(
                onTap: () => _toggleSelection(option),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(option),
                  ],
                ),
              );
            }).toList(),
          ),

          // Error message
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Text(
                state.errorText ?? "",
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      );
    },
  );
}
