// contrast-ignore-file: material-widget, material-icon-button — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';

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
            child: ContrastIcon(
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
/// Anatomy: a 56dp field with the [label] inside it, which floats onto the
/// top edge on focus or once there is a value (so it is always visible), an
/// optional "(optional)" marker,
/// 16dp side padding, optional [prefixIcon] and suffix, then [helper] or
/// [error] below.
/// States: empty (the label reads like a placeholder), filled or focused
/// (the label floats onto the top edge and stays readable), focused (2dp
/// [ContrastColors.borderSelected] ring), error (1dp
/// [ContrastColors.status] stroke + alert icon + bold message; 2dp while
/// focused), disabled (disabled label and text), read-only.
///
/// On the grey canvas the field is white; on a card, sheet or dialog it takes
/// the neutral fill. [ContrastSurfaceScope] decides, so you never pass a flag.
/// Its edge is [ContrastColors.borderStrong] on both, 3:1 or more.
///
/// Tokens: [ContrastRadius.field], [ContrastStroke.hairline] /
/// [ContrastStroke.strong], [ContrastSize.controlLg],
/// [ContrastTypography.bodyLarge], [ContrastTypography.bodySmall].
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
    this.textDirection,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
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
  final ContrastIconData? prefixIcon;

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

  /// Forces a direction for the value: left-to-right for codes, emails and
  /// phone numbers in a right-to-left app.
  final TextDirection? textDirection;

  /// How the keyboard capitalises (characters for codes).
  final TextCapitalization textCapitalization;

  /// Whether the keyboard autocorrects; off for codes and names.
  final bool autocorrect;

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
    final side = ContrastSurfaceScope.fieldSide(context);
    final label = widget.optional ? '${widget.label} (optional)' : widget.label;
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.controller == null ? widget.initialValue : null,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: _hidden,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      minLines: widget.maxLines > 1 && !widget.obscure
          ? math.min(3, widget.maxLines)
          : 1,
      maxLength: widget.maxLength,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      textDirection: widget.textDirection,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.autocorrect && !widget.obscure,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      style: t.bodyLarge.copyWith(
        color: widget.enabled ? c.textPrimary : c.textDisabled,
      ),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: widget.maxLines > 1,
        hintText: widget.hint,
        helperText: error == null ? widget.helper : null,
        error: error == null ? null : ContrastFieldError(error),
        fillColor: ContrastSurfaceScope.fieldFill(context),
        enabledBorder: _fieldBorder(side),
        disabledBorder: _fieldBorder(BorderSide(color: c.borderDisabled)),
        prefixIcon: widget.prefixIcon == null
            ? null
            : ContrastIcon(
                widget.prefixIcon!,
                size: ContrastSize.iconMd,
                color: widget.enabled ? c.textSecondary : c.textDisabled,
              ),
        suffixIcon: widget.obscure
            ? IconButton(
                icon: ContrastIcon(
                  _hidden ? ContrastIcons.visible : ContrastIcons.hidden,
                  size: ContrastSize.iconMd,
                  color: c.textSecondary,
                ),
                tooltip: _hidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : widget.suffix,
      ),
    );
  }
}

OutlineInputBorder _fieldBorder(BorderSide side) =>
    OutlineInputBorder(borderRadius: ContrastRadius.fieldAll, borderSide: side);

/// A search input: a white pill with a 1dp edge — a leading magnifier, the
/// hint, and a clear button once there is text.
///
/// Use for: filtering a list or searching a catalogue. Don't use for:
/// structured data entry (use [ContrastTextField]).
///
/// States: empty (hint), typing (clear button; clearing keeps focus and
/// the keyboard), focused (2dp ring following the pill), disabled. Results
/// update as the user types or on submit — say which in the [hint]
/// context, never both silently.
///
/// Tokens: [ContrastColors.surface], [ContrastColors.borderStrong],
/// [ContrastRadius.control], [ContrastSize.controlLg],
/// [ContrastIcons.search].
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
    this.focusNode,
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

  /// An optional focus node (to focus the field from a top-bar button).
  final FocusNode? focusNode;

  @override
  State<ContrastSearchField> createState() => _ContrastSearchFieldState();
}

class _ContrastSearchFieldState extends State<ContrastSearchField> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _ctrl =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rest = BorderSide(color: c.borderStrong);
    return Semantics(
      label: widget.semanticLabel ?? widget.hint,
      textField: true,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _ctrl,
        builder: (context, value, _) => TextField(
          controller: _ctrl,
          focusNode: _focus,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          textInputAction: TextInputAction.search,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: context.type.bodyLarge.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            fillColor: c.surface,
            border: _pill(rest),
            enabledBorder: _pill(rest),
            disabledBorder: _pill(BorderSide(color: c.borderDisabled)),
            focusedBorder: _pill(
              BorderSide(color: c.borderSelected, width: ContrastStroke.strong),
            ),
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: ContrastSpace.lg,
              vertical: ContrastSpace.lg,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ContrastSpace.lg,
                end: ContrastSpace.sm,
              ),
              child: ContrastIcon(
                ContrastIcons.search,
                size: ContrastSize.iconMd,
                color: widget.enabled ? c.textPrimary : c.textDisabled,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: ContrastSize.minTouch,
              minHeight: ContrastSize.minTouch,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: ContrastSpace.xs,
                    ),
                    child: IconButton(
                      icon: ContrastIcon(
                        ContrastIcons.close,
                        size: ContrastSize.iconMd,
                        color: c.textSecondary,
                      ),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _ctrl.clear();
                        widget.onChanged?.call('');
                        // Cleared to type again: focus and keyboard stay.
                        _focus.requestFocus();
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

OutlineInputBorder _pill(BorderSide side) => OutlineInputBorder(
  borderRadius: ContrastRadius.controlAll,
  borderSide: side,
);

/// A promo code: a field beside an Apply button, or the applied code.
///
/// Use for: one discount or gift code at checkout. Don't use for: search or
/// any other short text (use [ContrastTextField]).
///
/// States: empty (Apply is disabled), typed, refused ([error] under the
/// field), applied ([applied] with its [appliedSummary] and a remove button,
/// drawn like a choice: the pale fill and the 1.5dp outline, announced).
/// Codes read left to right in every language.
///
/// Tokens: [ContrastSize.controlLg], [ContrastRadius.field],
/// [ContrastColors.surfaceSelected], [ContrastStroke.selected].
class ContrastPromoCodeField extends StatefulWidget {
  /// A promo code field.
  const ContrastPromoCodeField({
    super.key,
    required this.onApply,
    this.applied,
    this.appliedSummary,
    this.onRemove,
    this.error,
    this.onChanged,
    this.label = 'Promo code',
    this.applyLabel = 'Apply',
    this.removeLabel = 'Remove code',
  });

  /// Called with the trimmed code.
  final ValueChanged<String> onApply;

  /// The code in force, or null to show the field.
  final String? applied;

  /// What the code gives ("15% off").
  final String? appliedSummary;

  /// Removes the applied code.
  final VoidCallback? onRemove;

  /// Why the last code was refused.
  final String? error;

  /// Called as the user types (to clear [error]).
  final ValueChanged<String>? onChanged;

  /// The field's label.
  final String label;

  /// The button's label.
  final String applyLabel;

  /// Names the remove button.
  final String removeLabel;

  @override
  State<ContrastPromoCodeField> createState() => _ContrastPromoCodeFieldState();
}

class _ContrastPromoCodeFieldState extends State<ContrastPromoCodeField> {
  final _code = TextEditingController();

  @override
  void didUpdateWidget(ContrastPromoCodeField old) {
    super.didUpdateWidget(old);
    // Applied or removed: the field starts empty again.
    if (old.applied != widget.applied) _code.clear();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final code = _code.text.trim();
    if (code.isNotEmpty) widget.onApply(code);
  }

  @override
  Widget build(BuildContext context) {
    final applied = widget.applied;
    return AnimatedSwitcher(
      duration: ContrastMotion.of(context, ContrastMotion.fast),
      child: applied == null
          ? Row(
              key: const ValueKey('field'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ContrastTextField(
                    label: widget.label,
                    controller: _code,
                    prefixIcon: ContrastIcons.discount,
                    error: widget.error,
                    // contrast-ignore: hard-coded-direction — codes are Latin.
                    textDirection: TextDirection.ltr,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    onChanged: widget.onChanged,
                    onSubmitted: (_) => _apply(),
                  ),
                ),
                ContrastSpace.gapSm,
                ValueListenableBuilder(
                  valueListenable: _code,
                  builder: (context, v, _) => ContrastButton(
                    label: widget.applyLabel,
                    variant: ContrastButtonVariant.secondary,
                    size: ContrastButtonSize.large,
                    onPressed: v.text.trim().isEmpty ? null : _apply,
                  ),
                ),
              ],
            )
          : _applied(context, applied),
    );
  }

  Widget _applied(BuildContext context, String code) {
    final c = context.colors;
    final t = context.type;
    final summary = widget.appliedSummary;
    return Semantics(
      key: ValueKey(code),
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      label: [code, ?summary].join(', '),
      child: Container(
        constraints: const BoxConstraints(minHeight: ContrastSize.controlLg),
        padding: const EdgeInsetsDirectional.only(
          start: ContrastSpace.lg,
          end: ContrastSpace.xs,
        ),
        decoration: BoxDecoration(
          color: c.surfaceSelected,
          borderRadius: ContrastRadius.fieldAll,
          border: Border.all(
            color: c.borderSelected,
            width: ContrastStroke.selected,
          ),
        ),
        child: Row(
          children: [
            ContrastIcon(ContrastIcons.discount, color: c.onSurfaceSelected),
            ContrastSpace.gapMd,
            Expanded(
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: ContrastSpace.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ContrastFormat.isolate(code),
                        style: t.titleSmall.emphasized.copyWith(
                          color: c.onSurfaceSelected,
                        ),
                      ),
                      if (summary != null)
                        Text(
                          summary,
                          style: t.bodySmall.copyWith(
                            color: c.onSurfaceSelected,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.onRemove != null)
              ContrastIconButton(
                icon: ContrastIcons.close,
                semanticLabel: widget.removeLabel,
                onPressed: widget.onRemove,
              ),
          ],
        ),
      ),
    );
  }
}
