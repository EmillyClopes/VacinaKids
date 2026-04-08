import 'package:flutter/material.dart';
import '../utils/date_utils.dart' as meu;
import '../styles/app_styles.dart';

/// Widget centralizado que carrega o DatePicker e possui formatação automática
class DatePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final VoidCallback? onChanged;

  const DatePickerField({
    super.key,
    required this.controller,
    required this.label,
    this.hint = 'DD/MM/AAAA',
    this.prefixIcon = Icons.cake_outlined,
    this.errorText,
    this.firstDate,
    this.lastDate,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () async {
        final dataStr = await meu.DateUtils.pickDate(
          context,
          initialDateStr: controller.text,
          firstDate: firstDate,
          lastDate: lastDate,
          helpText: label,
        );
        if (dataStr != null) {
          controller.text = dataStr;
          if (onChanged != null) onChanged!();
        }
      },
      decoration: AppDecorations.inputDecoration(
        label: label,
        hint: hint,
        prefixIcon: prefixIcon,
      ).copyWith(
        errorText: errorText, // Aproveitamos o nosso estilo e injetamos o texto de erro!
      ),
    );
  }
}