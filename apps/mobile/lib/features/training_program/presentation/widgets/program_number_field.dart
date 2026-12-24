import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Number input that never rewrites the text while it is being typed.
///
/// An empty or unfinished text reports [emptyValue]. After the field loses
/// focus it shows the value the calculator really uses.
class ProgramNumberField extends StatefulWidget {
  const ProgramNumberField.decimal({
    required this.label,
    required this.value,
    required this.emptyValue,
    required this.onChanged,
    this.helperText,
    super.key,
  }) : allowsDecimals = true,
       isCalculated = false,
       onRestore = null;

  const ProgramNumberField.integer({
    required this.label,
    required this.value,
    required this.emptyValue,
    required this.onChanged,
    this.helperText,
    super.key,
  }) : allowsDecimals = false,
       isCalculated = false,
       onRestore = null;

  /// A result that the pencil lets the athlete overwrite. [onRestore] is set
  /// while it is overwritten and brings the calculated value back.
  const ProgramNumberField.calculated({
    required this.label,
    required this.value,
    required this.emptyValue,
    required this.onChanged,
    required this.onRestore,
    this.helperText,
    super.key,
  }) : allowsDecimals = false,
       isCalculated = true;

  final String label;
  final num value;
  final num emptyValue;
  final ValueChanged<num> onChanged;
  final String? helperText;
  final bool allowsDecimals;
  final bool isCalculated;
  final VoidCallback? onRestore;

  @override
  State<ProgramNumberField> createState() => _ProgramNumberFieldState();
}

class _ProgramNumberFieldState extends State<ProgramNumberField> {
  static final RegExp _decimal = RegExp(r'^\d{0,4}([.,]\d{0,2})?$');
  static final RegExp _integer = RegExp(r'^\d{0,2}$');

  /// Keeps the field above the tab bar that floats over the page.
  static const EdgeInsets _scrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 96);

  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_showUsedValue);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showUsedValue();
  }

  @override
  void didUpdateWidget(covariant ProgramNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _showUsedValue();
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _showUsedValue() {
    if (_focus.hasFocus) {
      return;
    }
    final String shown = _format(widget.value);
    if (_text.text != shown) {
      _text.text = shown;
    }
  }

  String _format(num value) {
    final String plain = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
    final bool usesPoint = Localizations.localeOf(context).languageCode == 'en';
    return usesPoint ? plain : plain.replaceAll('.', ',');
  }

  void _report(String text) {
    // "82," is still being typed and already means 82.
    final String number = text
        .replaceAll(',', '.')
        .replaceFirst(RegExp(r'\.$'), '');
    widget.onChanged(num.tryParse(number) ?? widget.emptyValue);
  }

  void _overwrite() {
    _focus.requestFocus();
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
  }

  void _restore() {
    // A focused field keeps its text, so it has to lose focus first.
    _focus.unfocus();
    widget.onRestore?.call();
  }

  Widget _calculatedAction() {
    final AppLocalizations l10n = context.l10n;
    final bool isOverwritten = widget.onRestore != null;
    return IconButton(
      tooltip: isOverwritten ? l10n.programStartRestore : l10n.programStartEdit,
      icon: Icon(isOverwritten ? Icons.undo : Icons.edit_outlined, size: 20),
      color: Theme.of(context).colorScheme.primary,
      onPressed: isOverwritten ? _restore : _overwrite,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final RegExp allowed = widget.allowsDecimals ? _decimal : _integer;
    return TextField(
      controller: _text,
      focusNode: _focus,
      onChanged: _report,
      keyboardType: TextInputType.numberWithOptions(
        decimal: widget.allowsDecimals,
      ),
      inputFormatters: <TextInputFormatter>[
        TextInputFormatter.withFunction(
          (TextEditingValue before, TextEditingValue after) =>
              allowed.hasMatch(after.text) ? after : before,
        ),
      ],
      scrollPadding: _scrollPadding,
      style: widget.isCalculated
          ? theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontVariations: const <FontVariation>[FontVariation('wght', 700)],
            )
          : null,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        helperMaxLines: 3,
        fillColor: widget.isCalculated
            ? theme.colorScheme.surfaceContainerHigh
            : null,
        suffixIcon: widget.isCalculated ? _calculatedAction() : null,
      ),
    );
  }
}
