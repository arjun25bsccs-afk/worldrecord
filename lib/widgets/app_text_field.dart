import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Single canonical text input for Salary Scope.
///
/// Wraps `TextFormField` so it works with [Form] validation out of the box and
/// automatically inherits [AppTheme]'s input decoration styling.
///
/// Use [AppTextField.currency] for salary amounts and [AppTextField.search] for
/// search inputs rather than defining parallel text-field widgets.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.obscureText = false,
    this.showClearButton = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.autovalidateMode,
    this.autofillHints,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
  }) : assert(
          controller == null || initialValue == null,
          'Provide either a controller or initialValue, not both.',
        );

  /// Salary/currency input: decimal numeric keyboard and currency prefix.
  const AppTextField.currency({
    super.key,
    this.controller,
    this.label = 'Amount',
    this.hint,
    this.helperText,
    this.errorText,
    String currencySymbol = '\$',
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autovalidateMode,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.textInputAction = TextInputAction.done,
  })  : initialValue = null,
        prefixIcon = null,
        prefixText = currencySymbol,
        suffixIcon = null,
        obscureText = false,
        showClearButton = false,
        keyboardType = const TextInputType.numberWithOptions(decimal: true),
        textCapitalization = TextCapitalization.none,
        onTap = null,
        autofillHints = null,
        autofocus = false,
        maxLines = 1,
        minLines = null,
        maxLength = null;

  /// Search input with search icon, keyboard search action and clear button.
  const AppTextField.search({
    super.key,
    this.controller,
    this.hint = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.search,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
  })  : initialValue = null,
        label = null,
        helperText = null,
        errorText = null,
        prefixIcon = Icons.search,
        suffixIcon = null,
        prefixText = null,
        suffixText = null,
        obscureText = false,
        showClearButton = true,
        keyboardType = TextInputType.text,
        textCapitalization = TextCapitalization.words,
        onTap = null,
        validator = null,
        autovalidateMode = null,
        autofillHints = null,
        readOnly = false,
        maxLines = 1,
        minLines = null,
        maxLength = null;

  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final bool obscureText;
  final bool showClearButton;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
    widget.controller?.addListener(_handleTextChange);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleTextChange);
      widget.controller?.addListener(_handleTextChange);
    }
    if (oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleTextChange);
    super.dispose();
  }

  void _handleTextChange() {
    if (widget.showClearButton && mounted) {
      setState(() {});
    }
  }

  void _clearText() {
    widget.controller?.clear();
    widget.onChanged?.call('');
    setState(() {});
  }

  Widget? _buildSuffixIcon() {
    if (widget.obscureText) {
      return IconButton(
        tooltip: _isObscured ? 'Show text' : 'Hide text',
        onPressed: widget.enabled
            ? () => setState(() => _isObscured = !_isObscured)
            : null,
        icon: Icon(
          _isObscured
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          size: 20,
        ),
      );
    }

    if (widget.showClearButton) {
      final TextEditingController? controller = widget.controller;
      final bool hasText = controller != null && controller.text.isNotEmpty;
      if (widget.suffixIcon != null) return widget.suffixIcon;
      return hasText
          ? IconButton(
              tooltip: 'Clear',
              onPressed: widget.enabled ? _clearText : null,
              icon: const Icon(Icons.close, size: 20),
            )
          : null;
    }

    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: _isObscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      autofillHints: widget.autofillHints,
      maxLines: _isObscured ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      cursorColor: AppColors.teal,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helperText,
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, size: 20)
            : null,
        suffixIcon: _buildSuffixIcon(),
        prefixText: widget.prefixText,
        suffixText: widget.suffixText,
      ),
    );
  }
}
