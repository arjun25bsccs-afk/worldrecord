import 'package:material_ui/material_ui.dart';

/// A single selectable option for [AppDropdownField].
class AppDropdownOption<T> {
  const AppDropdownOption({
    required this.value,
    required this.label,
    this.leadingIcon,
  });

  final T value;
  final String label;
  final IconData? leadingIcon;
}

/// Canonical dropdown form input for selecting roles, locations, experience
/// ranges, currency or company size.
///
/// Shares `AppTheme`'s `inputDecorationTheme` with `AppTextField` so text inputs
/// and dropdown inputs look identical without per-screen `InputDecoration`
/// duplication. Works with [Form] validation.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.options,
    required this.onChanged,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.initialValue,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
    this.isExpanded = true,
  });

  final List<AppDropdownOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final T? initialValue;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: initialValue,
      items: <DropdownMenuItem<T>>[
        for (final AppDropdownOption<T> option in options)
          DropdownMenuItem<T>(
            value: option.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (option.leadingIcon != null) ...<Widget>[
                  Icon(option.leadingIcon, size: 20),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: enabled ? onChanged : null,
      validator: validator,
      autovalidateMode: autovalidateMode,
      isExpanded: isExpanded,
      icon: const Icon(Icons.keyboard_arrow_down),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
      ),
    );
  }
}
