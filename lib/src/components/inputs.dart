import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// The error line under a field: an alert icon and bold text in
/// [ContrastColors.status]. Error is never carried by colour alone.
class ContrastFieldError extends StatelessWidget {
  /// An error line reading [message].
  const ContrastFieldError(this.message, {super.key});

  /// What went wrong and how to fix it.
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      label: '${ContrastStatus.error.label}: $message',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: ContrastSpace.xxs),
            child: Icon(
              ContrastIcons.error,
              size: ContrastSize.iconXs,
              color: c.status,
            ),
          ),
          ContrastSpace.gapXs,
          Expanded(
            child: Text(
              message,
              style: context.type.bodySmall.emphasized.copyWith(
                color: c.status,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled single- or multi-line text input.
///
/// Use for: free text, numbers, email, passwords. Don't use for: picking
/// from a known list (use [ContrastRadioGroup], [ContrastChip] or a menu),
/// dates (use [ContrastDateField]) or search (use [ContrastSearchField]).
///
/// Anatomy: [label] above the field (always visible, never a placeholder
/// substitute), optional "(optional)" marker, the field with optional
/// [prefixIcon] and suffix, then [helper] or [error] below.
/// States: idle (1dp [ContrastColors.borderStrong]), focused (2dp
/// [ContrastColors.borderSelected]), error (2dp border + alert icon + bold
/// message), disabled, read-only.
///
/// Tokens: [ContrastRadius.md], [ContrastStroke.hairline] /
/// [ContrastStroke.strong], [ContrastSize.controlMd],
/// [ContrastTypography.bodyLarge], [ContrastTypography.titleSmall].
class ContrastTextField extends StatefulWidget {
  /// A text field with a visible [label].
  const ContrastTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helper,
    this.error,
    this.prefixIcon,
    this.suffix,
    this.optional = false,
    this.obscure = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
  });

  /// The visible label.
  final String label;

  /// Optional controller.
  final TextEditingController? controller;

  /// The initial text when no [controller] is given.
  final String? initialValue;

  /// An example of the expected format ("name@example.com"). Never the
  /// only instruction: it disappears as soon as the user types.
  final String? hint;

  /// Guidance shown under the field while there is no [error].
  final String? helper;

  /// The error message. Non-null puts the field in the error state.
  final String? error;

  /// An optional leading icon.
  final IconData? prefixIcon;

  /// An optional trailing widget (unit, action). Ignored when [obscure],
  /// which shows a show/hide toggle instead.
  final Widget? suffix;

  /// Marks the field "(optional)". Mark the few optional fields, not the
  /// many required ones.
  final bool optional;

  /// Hides the text (passwords) and adds a show/hide toggle.
  final bool obscure;

  /// Whether the field accepts input.
  final bool enabled;

  /// Shows the value without allowing edits (still focusable and copyable).
  final bool readOnly;

  /// Lines; more than 1 makes a multi-line field.
  final int maxLines;

  /// Optional character limit, shown as a counter.
  final int? maxLength;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard action button.
  final TextInputAction? textInputAction;

  /// Autofill hints (e.g. [AutofillHints.email]).
  final Iterable<String>? autofillHints;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called when tapped (for read-only pickers).
  final VoidCallback? onTap;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  State<ContrastTextField> createState() => _ContrastTextFieldState();
}

class _ContrastTextFieldState extends State<ContrastTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final error = widget.error;
    final labelColor = widget.enabled ? c.textPrimary : c.textDisabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: widget.label,
              children: [
                if (widget.optional)
                  TextSpan(
                    text: ' (optional)',
                    style: t.bodyMedium.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
            style: t.titleSmall.copyWith(color: labelColor),
          ),
        ),
        ContrastSpace.gapSm,
        TextFormField(
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          obscureText: _hidden,
          maxLines: widget.obscure ? 1 : widget.maxLines,
          minLines: 1,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          style: t.bodyLarge.copyWith(
            color: widget.enabled ? c.textPrimary : c.textDisabled,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: error == null ? widget.helper : null,
            error: error == null ? null : ContrastFieldError(error),
            fillColor: widget.enabled ? c.surface : c.surfaceMuted,
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, size: ContrastSize.iconSm),
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(
                      _hidden ? ContrastIcons.visible : ContrastIcons.hidden,
                      size: ContrastSize.iconSm,
                    ),
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : widget.suffix,
          ),
        ).withLabel(
          widget.optional ? '${widget.label}, optional' : widget.label,
        ),
      ],
    );
  }
}

extension on Widget {
  /// Gives the field its visible label as its accessible name.
  Widget withLabel(String label) =>
      Semantics(label: label, textField: true, child: this);
}

/// A search input: magnifier, hint, and a clear button once there is text.
///
/// Use for: filtering a list or searching a catalogue. Don't use for:
/// structured data entry (use [ContrastTextField]).
///
/// States: empty (hint), typing (clear button), focused (2dp border),
/// disabled. Results update as the user types or on submit — say which in
/// the [hint] context, never both silently.
///
/// Tokens: [ContrastColors.surfaceMuted], [ContrastRadius.md],
/// [ContrastSize.controlMd], [ContrastIcons.search].
class ContrastSearchField extends StatefulWidget {
  /// A search field.
  const ContrastSearchField({
    super.key,
    this.hint = 'Search',
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.semanticLabel,
  });

  /// The placeholder ("Search orders").
  final String hint;

  /// Optional controller.
  final TextEditingController? controller;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called when the search key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether to focus on first build (dedicated search screens only).
  final bool autofocus;

  /// Whether the field accepts input.
  final bool enabled;

  /// The accessible name (defaults to [hint]).
  final String? semanticLabel;

  @override
  State<ContrastSearchField> createState() => _ContrastSearchFieldState();
}

class _ContrastSearchFieldState extends State<ContrastSearchField> {
  TextEditingController? _own;

  TextEditingController get _ctrl =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: widget.semanticLabel ?? widget.hint,
      textField: true,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _ctrl,
        builder: (context, value, _) => TextField(
          controller: _ctrl,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          textInputAction: TextInputAction.search,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: context.type.bodyLarge.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            fillColor: c.surfaceMuted,
            prefixIcon: const Icon(
              ContrastIcons.search,
              size: ContrastSize.iconSm,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(
                      ContrastIcons.clear,
                      size: ContrastSize.iconSm,
                    ),
                    tooltip: 'Clear search',
                    onPressed: () {
                      _ctrl.clear();
                      widget.onChanged?.call('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
